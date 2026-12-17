extends Node2D
class_name LevelController

const BOSS_TRIGGER_X: float = 19000.0
const LEVEL_LENGTH: float = 22000.0
const FLOOR_Y: float = 670.0
const ENEMY_SPAWN_START: float = 900.0
const ENEMY_SPAWN_STEP: float = 850.0

@onready var player: RunnerPlayer = $Player
@onready var boss: BaseBoss = $Boss
@onready var upgrade_menu: UpgradeMenu = $UpgradeMenu
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud: RunnerHUD = $HUD

var boss_started: bool = false

func _ready() -> void:
    AudioManager.start_biome_music(0)
    boss.defeated.connect(_on_boss_defeated)
    player.died.connect(_on_player_died)
    boss.visible = false
    boss.collision_layer = 0
    boss.set_physics_process(false)
    upgrade_menu.hide()
    upgrade_menu.process_mode = Node.PROCESS_MODE_ALWAYS
    upgrade_menu.continue_pressed.connect(_continue_after_upgrade)
    camera.top_level = true
    camera.position_smoothing_enabled = false
    camera.make_current()
    camera.global_position = Vector2(player.global_position.x + 360.0, 490.0)
    call_deferred("_build_stage_content")

func _build_stage_content() -> void:
    _build_level_geometry()
    _build_ambient_decorations()
    _build_atmosphere()
    _add_ambient_dust()
    _spawn_additional_enemies()

func _process(delta: float) -> void:
    if is_instance_valid(camera):
        var camera_target_x: float = player.global_position.x + 360.0
        camera.global_position.x = lerpf(camera.global_position.x, camera_target_x, clampf(8.0 * delta, 0.0, 1.0))
        camera.global_position.y = 490.0

    if not boss_started and player.global_position.x >= BOSS_TRIGGER_X:
        boss_started = true
        _build_boss_arena()
        player.arena_mode = true
        player.arena_left_limit = BOSS_TRIGGER_X + 80.0
        player.arena_right_limit = LEVEL_LENGTH - 300.0
        player.global_position.x = player.arena_left_limit + 35.0
        player.arena_move_direction = 1.0
        player.velocity.x = RunnerPlayer.RUN_SPEED * 0.78
        boss.global_position = Vector2((player.arena_left_limit + player.arena_right_limit) * 0.5, FLOOR_Y - 112.5)
        boss.visible = true
        boss.collision_layer = 0
        boss.set_physics_process(true)
        hud.show_boss_encounter(boss)

func _add_ambient_dust() -> void:
    var dust: Node2D = Node2D.new()
    dust.name = "AmbientDust"
    dust.set_script(preload("res://scripts/systems/ambient_dust.gd"))
    add_child(dust)

func _build_boss_arena() -> void:
    if get_node_or_null("BossArenaFrame") != null:
        return
    var arena: Node2D = Node2D.new()
    arena.name = "BossArenaFrame"
    arena.z_index = 3
    add_child(arena)
    var left_edge: float = BOSS_TRIGGER_X + 45.0
    var right_edge: float = LEVEL_LENGTH - 255.0
    var floor_line: Line2D = Line2D.new()
    floor_line.name = "ArenaFloorGlow"
    floor_line.width = 7.0
    floor_line.default_color = Color(0.35, 0.9, 1.0, 0.9)
    floor_line.points = PackedVector2Array([Vector2(left_edge, FLOOR_Y - 7.0), Vector2(right_edge, FLOOR_Y - 7.0)])
    arena.add_child(floor_line)
    for edge_x: float in [left_edge, right_edge]:
        var gate: Polygon2D = Polygon2D.new()
        gate.name = "ArenaGate"
        gate.position = Vector2(edge_x, FLOOR_Y - 128.0)
        gate.polygon = PackedVector2Array([Vector2(-20,-150),Vector2(-10,-172),Vector2(10,-172),Vector2(20,-150),Vector2(15,125),Vector2(-15,125)])
        gate.color = _platform_color().lightened(0.24)
        arena.add_child(gate)
        var core: Polygon2D = Polygon2D.new()
        core.position = gate.position
        core.polygon = PackedVector2Array([Vector2(-4,-140),Vector2(0,-158),Vector2(4,-140),Vector2(4,110),Vector2(-4,110)])
        core.color = Color(0.55, 0.92, 1.0, 0.78)
        arena.add_child(core)
    var upper_line: Line2D = Line2D.new()
    upper_line.name = "ArenaUpperArc"
    upper_line.width = 3.0
    upper_line.default_color = Color(0.5, 0.84, 1.0, 0.42)
    upper_line.points = PackedVector2Array([Vector2(left_edge, 355.0), Vector2(right_edge, 355.0)])
    arena.add_child(upper_line)

func _build_ambient_decorations() -> void:
    var level_index: int = clampi(GameManager.current_level, 1, 10)
    var accent: Color = _platform_color().lightened(0.18)
    var crystal_biome: bool = level_index in [3, 4, 8, 9, 10]
    for i: int in range(44):
        var x: float = 520.0 + float(i) * 425.0
        var variation: float = sin(float(i) * 12.73 + float(level_index) * 2.1)
        var height: float = 22.0 + absf(variation) * 25.0
        var cluster: Node2D = Node2D.new()
        cluster.name = "Scenery_%02d" % i
        cluster.position = Vector2(x, FLOOR_Y - 49.0)
        cluster.z_index = -1
        add_child(cluster)
        if crystal_biome:
            var crystal: Polygon2D = Polygon2D.new()
            crystal.polygon = PackedVector2Array([
                Vector2(-13.0, 0.0), Vector2(-10.0, -height * 0.72),
                Vector2(-2.0, -height), Vector2(10.0, -height * 0.62),
                Vector2(13.0, 0.0)
            ])
            crystal.color = accent
            cluster.add_child(crystal)
            var crystal_face: Polygon2D = Polygon2D.new()
            crystal_face.polygon = PackedVector2Array([
                Vector2(-2.0, -height), Vector2(10.0, -height * 0.62),
                Vector2(13.0, 0.0), Vector2(1.0, 0.0)
            ])
            crystal_face.color = accent.lightened(0.28)
            cluster.add_child(crystal_face)
            var crystal_glint: Polygon2D = Polygon2D.new()
            crystal_glint.polygon = PackedVector2Array([
                Vector2(-7.0, -height * 0.68), Vector2(-2.0, -height * 0.88),
                Vector2(-1.0, -height * 0.32), Vector2(-5.0, -height * 0.2)
            ])
            crystal_glint.color = Color(0.9, 0.98, 1.0, 0.78)
            cluster.add_child(crystal_glint)
        else:
            for blade_index: int in range(3):
                var blade: Polygon2D = Polygon2D.new()
                var side: float = float(blade_index - 1) * 10.0
                blade.polygon = PackedVector2Array([
                    Vector2(side - 5.0, 0.0),
                    Vector2(side - 1.0, -height * (0.65 + float(blade_index % 2) * 0.2)),
                    Vector2(side + 5.0, -height * (0.35 + float(blade_index % 2) * 0.25)),
                    Vector2(side + 3.0, 0.0)
                ])
                blade.color = accent.darkened(float(blade_index) * 0.12)
                cluster.add_child(blade)
            var pebble: Polygon2D = Polygon2D.new()
            pebble.polygon = PackedVector2Array([
                Vector2(-19.0, 0.0), Vector2(-14.0, -8.0),
                Vector2(2.0, -11.0), Vector2(17.0, -5.0), Vector2(20.0, 0.0)
            ])
            pebble.color = _block_color().lightened(0.12)
            cluster.add_child(pebble)

        for sparkle_index: int in range(2):
            var sparkle: Polygon2D = Polygon2D.new()
            sparkle.name = "AmbientSparkle_%d" % sparkle_index
            var sparkle_x: float = -42.0 + float(sparkle_index) * 84.0
            var sparkle_y: float = -height * (0.45 + float(sparkle_index) * 0.18)
            sparkle.position = Vector2(sparkle_x, sparkle_y)
            sparkle.polygon = PackedVector2Array([
                Vector2(0,-5),Vector2(2,-1),Vector2(5,0),
                Vector2(2,1),Vector2(0,5),Vector2(-2,1),
                Vector2(-5,0),Vector2(-2,-1)
            ])
            sparkle.color = Color(0.82, 0.96, 1.0, 0.72) if crystal_biome else Color(1.0, 0.9, 0.62, 0.66)
            cluster.add_child(sparkle)
            var sparkle_tween: Tween = create_tween()
            sparkle_tween.set_loops()
            sparkle_tween.set_trans(Tween.TRANS_SINE)
            sparkle_tween.set_ease(Tween.EASE_IN_OUT)
            sparkle_tween.tween_property(sparkle, "modulate:a", 0.18, 0.9 + float(sparkle_index) * 0.25)
            sparkle_tween.tween_property(sparkle, "modulate:a", 0.9, 0.9 + float(sparkle_index) * 0.25)


func _build_atmosphere() -> void:
    var level_index: int = clampi(GameManager.current_level, 1, 10)
    var accent: Color = _platform_color().lightened(0.24)
    var dark_accent: Color = _block_color().darkened(0.28)
    var crystal_biome: bool = level_index in [3, 4, 8, 9, 10]

    for i: int in range(18):
        var x: float = 260.0 + float(i) * 1240.0
        var width: float = 95.0 + float((i * 17) % 5) * 22.0
        var height: float = 130.0 + float((i * 29) % 6) * 34.0
        var silhouette: Polygon2D = Polygon2D.new()
        silhouette.name = "DistantLandmark_%02d" % i
        silhouette.position = Vector2(x, 500.0)
        silhouette.z_index = -3
        silhouette.polygon = PackedVector2Array([
            Vector2(-width * 0.5, 0.0), Vector2(-width * 0.42, -height * 0.55),
            Vector2(-width * 0.2, -height), Vector2(0.0, -height * 0.72),
            Vector2(width * 0.18, -height * 0.94), Vector2(width * 0.42, -height * 0.48),
            Vector2(width * 0.5, 0.0)
        ])
        var silhouette_color: Color = dark_accent
        silhouette_color.a = 0.38
        silhouette.color = silhouette_color
        add_child(silhouette)

        var lit_edge: Line2D = Line2D.new()
        lit_edge.name = "LandmarkRim"
        lit_edge.width = 3.0
        var rim_color: Color = accent
        rim_color.a = 0.36
        lit_edge.default_color = rim_color
        lit_edge.points = PackedVector2Array([
            Vector2(-width * 0.2, -height), Vector2(0.0, -height * 0.72),
            Vector2(width * 0.18, -height * 0.94), Vector2(width * 0.42, -height * 0.48)
        ])
        silhouette.add_child(lit_edge)

        if i % 2 == 0:
            var window_glow: Polygon2D = Polygon2D.new()
            window_glow.polygon = PackedVector2Array([
                Vector2(-7.0, -height * 0.48), Vector2(7.0, -height * 0.48),
                Vector2(7.0, -height * 0.3), Vector2(-7.0, -height * 0.3)
            ])
            window_glow.color = accent.lightened(0.22)
            window_glow.color.a = 0.58
            silhouette.add_child(window_glow)

    for i: int in range(28):
        var mote: Polygon2D = Polygon2D.new()
        mote.name = "AtmosphereMote_%02d" % i
        var x: float = 180.0 + float((i * 787) % 21400)
        var y: float = 230.0 + float((i * 137) % 330)
        var radius: float = 2.0 + float(i % 3)
        mote.position = Vector2(x, y)
        mote.z_index = -1
        mote.polygon = PackedVector2Array([
            Vector2(0.0, -radius * 1.8), Vector2(radius * 0.7, 0.0),
            Vector2(0.0, radius * 1.8), Vector2(-radius * 0.7, 0.0)
        ])
        var mote_color: Color = Color(0.72, 0.94, 1.0, 0.62) if crystal_biome else accent.lightened(0.25)
        mote_color.a = 0.48
        mote.color = mote_color
        add_child(mote)
        var float_tween: Tween = create_tween()
        float_tween.set_loops()
        float_tween.set_trans(Tween.TRANS_SINE)
        float_tween.set_ease(Tween.EASE_IN_OUT)
        float_tween.tween_property(mote, "position:y", y - 24.0 - float(i % 4) * 7.0, 1.8 + float(i % 5) * 0.35)
        float_tween.tween_property(mote, "position:y", y + 18.0, 1.8 + float(i % 5) * 0.35)
        float_tween.parallel().tween_property(mote, "modulate:a", 0.12, 1.8)
        float_tween.tween_property(mote, "modulate:a", 0.85, 1.8)

    for i: int in range(9):
        var x: float = 1350.0 + float(i) * 2380.0
        var shrine: Node2D = Node2D.new()
        shrine.name = "BiomeShrine_%02d" % i
        shrine.position = Vector2(x, FLOOR_Y - 10.0)
        shrine.z_index = -1
        add_child(shrine)

        var base: Polygon2D = Polygon2D.new()
        base.polygon = PackedVector2Array([
            Vector2(-54, 0), Vector2(-42, -12), Vector2(42, -12),
            Vector2(54, 0), Vector2(42, 8), Vector2(-42, 8)
        ])
        base.color = dark_accent.lightened(0.18)
        shrine.add_child(base)

        var left_pillar: Polygon2D = Polygon2D.new()
        left_pillar.polygon = PackedVector2Array([
            Vector2(-38, -10), Vector2(-31, -76), Vector2(-20, -88),
            Vector2(-12, -76), Vector2(-15, -10)
        ])
        left_pillar.color = accent.darkened(0.28)
        shrine.add_child(left_pillar)

        var right_pillar: Polygon2D = Polygon2D.new()
        right_pillar.polygon = PackedVector2Array([
            Vector2(12, -10), Vector2(15, -76), Vector2(20, -88),
            Vector2(31, -76), Vector2(38, -10)
        ])
        right_pillar.color = accent.darkened(0.28)
        shrine.add_child(right_pillar)

        var rune: Polygon2D = Polygon2D.new()
        rune.polygon = PackedVector2Array([
            Vector2(0, -82), Vector2(15, -58), Vector2(0, -34), Vector2(-15, -58)
        ])
        rune.color = accent.lightened(0.4)
        shrine.add_child(rune)

        var rune_glow: Polygon2D = Polygon2D.new()
        rune_glow.polygon = PackedVector2Array([
            Vector2(0, -96), Vector2(25, -58), Vector2(0, -22), Vector2(-25, -58)
        ])
        var rune_glow_color: Color = accent
        rune_glow_color.a = 0.12
        rune_glow.color = rune_glow_color
        rune_glow.z_index = -1
        shrine.add_child(rune_glow)

        var shrine_tween: Tween = create_tween()
        shrine_tween.set_loops()
        shrine_tween.set_trans(Tween.TRANS_SINE)
        shrine_tween.set_ease(Tween.EASE_IN_OUT)
        shrine_tween.tween_property(rune, "scale", Vector2(1.12, 1.12), 1.3)
        shrine_tween.tween_property(rune, "scale", Vector2.ONE, 1.3)
        shrine_tween.parallel().tween_property(rune_glow, "modulate:a", 0.72, 1.3)
        shrine_tween.tween_property(rune_glow, "modulate:a", 0.2, 1.3)

func _build_level_geometry() -> void:
    var old_ground: Node = get_node_or_null("Ground")
    if old_ground != null:
        var old_shape: CollisionShape2D = old_ground.get_node_or_null("CollisionShape2D") as CollisionShape2D
        if old_shape != null:
            old_shape.set_deferred("disabled", true)
        var old_visual: CanvasItem = old_ground.get_node_or_null("Visual") as CanvasItem
        if old_visual != null:
            old_visual.hide()

    var level_index: int = clampi(GameManager.current_level, 1, 10)
    var shift: float = float((level_index - 1) % 4) * 90.0
    var gaps: Array[Vector2] = [
        Vector2(3300.0 + shift, 3470.0 + shift),
        Vector2(6750.0 - shift, 6940.0 - shift),
        Vector2(10150.0 + shift, 10340.0 + shift),
        Vector2(13700.0 - shift, 13890.0 - shift),
        Vector2(17100.0 + shift, 17300.0 + shift)
    ]

    var cursor: float = 0.0
    for gap: Vector2 in gaps:
        if gap.x > cursor:
            _create_solid_box("GroundSegment", Vector2((cursor + gap.x) * 0.5, FLOOR_Y), Vector2(gap.x - cursor, 100.0), _ground_color())
        cursor = gap.y
    if cursor < LEVEL_LENGTH:
        _create_solid_box("GroundSegment", Vector2((cursor + LEVEL_LENGTH) * 0.5, FLOOR_Y), Vector2(LEVEL_LENGTH - cursor, 100.0), _ground_color())

    # Каждый участок строится как читаемая связка: подход, препятствие,
    # способ преодоления и безопасная площадка после него.
    var platform_x: Array[float] = [1180.0, 2050.0, 2680.0, 4150.0, 4900.0, 5850.0, 7480.0, 8320.0, 9700.0, 11150.0, 11950.0, 13250.0, 14650.0, 15450.0, 16650.0, 18150.0]
    for i: int in range(platform_x.size()):
        var x: float = platform_x[i] + shift * (1.0 if i % 2 == 0 else -1.0)
        var y: float = 505.0 if i % 3 == 0 else 525.0
        _create_solid_box("AirPlatform", Vector2(x, y), Vector2(190.0, 24.0), _platform_color())

    # Каменные блоки стоят на свободных участках, а не поверх ловушек/пружин.
    var block_x: Array[float] = [1750.0, 2850.0, 4550.0, 5350.0, 6100.0, 7900.0, 9350.0, 10850.0, 12600.0, 14200.0, 15600.0, 16400.0, 17700.0]
    for i: int in range(block_x.size()):
        var x: float = block_x[i] + shift * (1.0 if i % 2 == 0 else -1.0)
        var block_height: float = 72.0 if i % 2 == 0 else 104.0
        _create_solid_box("StoneBlock", Vector2(x, FLOOR_Y - 50.0 - block_height * 0.5), Vector2(58.0, block_height), _block_color())

    # Пружины размещены непосредственно перед провалами и дают импульс для перелёта.
    for spring_x: float in [3150.0, 6600.0, 10000.0, 13550.0, 16950.0]:
        _create_spring_pad(spring_x + shift * 0.5)

    # Подвижные платформы работают как мосты над разрывами, а не как декор в стороне.
    var moving_positions: Array[float] = [3385.0, 6835.0, 10235.0, 13795.0, 17205.0]
    for i: int in range(moving_positions.size()):
        _create_moving_platform(moving_positions[i] + shift * (1.0 if i % 2 == 0 else -1.0), 475.0, 66.0 + float(i % 3) * 8.0)

    # Крошащиеся платформы — необязательные короткие пути над безопасным полом.
    for crumble_x: float in [2450.0, 5900.0, 9300.0, 12800.0, 16300.0]:
        _create_crumble_platform(crumble_x + shift * 0.3, 465.0)

    # Ловушки находятся после участков обучения/прыжков, с запасом для реакции.
    for trap_x: float in [2250.0, 5050.0, 8650.0, 11900.0, 15150.0, 18150.0]:
        _create_spike_trap(trap_x + shift * 0.18)

    # Контрольная точка расположена на ровном участке после первой половины маршрута.
    var checkpoint_scene: PackedScene = preload("res://scenes/Checkpoint.tscn")
    var checkpoint: RunCheckpoint = checkpoint_scene.instantiate() as RunCheckpoint
    checkpoint.name = "MidwayCheckpoint"
    add_child(checkpoint)
    checkpoint.global_position = Vector2(11350.0, FLOOR_Y - 55.0)

    var secret_scene: PackedScene = preload("res://scenes/SecretCoinZone.tscn")
    for secret_x: float in [2500.0, 7350.0, 10950.0, 15050.0, 17850.0]:
        var secret: Area2D = secret_scene.instantiate() as Area2D
        add_child(secret)
        secret.global_position = Vector2(secret_x + shift * 0.2, 405.0)





func _create_crumble_platform(x: float, y: float) -> void:
    var platform: StaticBody2D = StaticBody2D.new()
    platform.name = "CrumblePlatform_%d" % int(x)
    platform.position = Vector2(x, y)
    platform.collision_layer = 1
    platform.collision_mask = 0
    add_child(platform)
    var collision: CollisionShape2D = CollisionShape2D.new()
    var rectangle: RectangleShape2D = RectangleShape2D.new()
    rectangle.size = Vector2(142.0, 22.0)
    collision.shape = rectangle
    collision.one_way_collision = true
    platform.add_child(collision)
    var art: Polygon2D = Polygon2D.new()
    art.polygon = PackedVector2Array([Vector2(-71,-11),Vector2(71,-11),Vector2(65,11),Vector2(-65,11)])
    art.color = Color(0.65, 0.43, 0.24, 1.0)
    platform.add_child(art)
    var cracks: Polygon2D = Polygon2D.new()
    cracks.polygon = PackedVector2Array([Vector2(-35,-8),Vector2(-25,0),Vector2(-31,8),Vector2(-27,9),Vector2(-18,0),Vector2(-24,-8),Vector2(15,-8),Vector2(8,-1),Vector2(19,8),Vector2(23,7),Vector2(14,-1),Vector2(22,-8)])
    cracks.color = Color(0.22, 0.13, 0.09, 0.85)
    platform.add_child(cracks)
    var trigger: Area2D = Area2D.new()
    trigger.position = Vector2(0, -8)
    trigger.collision_layer = 0
    trigger.collision_mask = 2
    platform.add_child(trigger)
    var trigger_shape: CollisionShape2D = CollisionShape2D.new()
    var trigger_rect: RectangleShape2D = RectangleShape2D.new()
    trigger_rect.size = Vector2(150.0, 42.0)
    trigger_shape.shape = trigger_rect
    trigger.add_child(trigger_shape)
    trigger.body_entered.connect(_on_crumble_touched.bind(platform, collision, art, cracks, trigger))

func _on_crumble_touched(body: Node2D, platform: StaticBody2D, collision: CollisionShape2D, art: Polygon2D, cracks: Polygon2D, trigger: Area2D) -> void:
    if not body is RunnerPlayer or bool(platform.get_meta("crumbling", false)):
        return
    platform.set_meta("crumbling", true)
    var shake: Tween = create_tween()
    shake.tween_property(platform, "position:x", platform.position.x + 4.0, 0.045)
    shake.tween_property(platform, "position:x", platform.position.x - 4.0, 0.045)
    shake.tween_property(platform, "position:x", platform.position.x, 0.045)
    get_tree().create_timer(0.42).timeout.connect(func() -> void:
        if not is_instance_valid(platform):
            return
        collision.set_deferred("disabled", true)
        art.hide()
        cracks.hide()
        trigger.set_deferred("monitoring", false)
        get_tree().create_timer(2.8).timeout.connect(func() -> void:
            if not is_instance_valid(platform):
                return
            art.show()
            cracks.show()
            collision.set_deferred("disabled", false)
            trigger.set_deferred("monitoring", true)
            platform.set_meta("crumbling", false)
        )
    )

func _create_spike_trap(x: float) -> void:
    var trap: Area2D = Area2D.new()
    trap.name = "SpikeTrap_%d" % int(x)
    trap.position = Vector2(x, FLOOR_Y - 46.0)
    trap.collision_layer = 0
    trap.collision_mask = 2
    add_child(trap)

    var shape_node: CollisionShape2D = CollisionShape2D.new()
    var shape: RectangleShape2D = RectangleShape2D.new()
    shape.size = Vector2(76.0, 44.0)
    shape_node.shape = shape
    shape_node.disabled = true
    trap.add_child(shape_node)

    var spikes: Polygon2D = Polygon2D.new()
    spikes.polygon = PackedVector2Array([Vector2(-38,22),Vector2(-29,-18),Vector2(-19,22),Vector2(-10,-22),Vector2(0,22),Vector2(10,-22),Vector2(19,22),Vector2(29,-18),Vector2(38,22)])
    spikes.color = Color(0.82, 0.22, 0.18, 1.0)
    trap.add_child(spikes)
    var spike_edge: Polygon2D = Polygon2D.new()
    spike_edge.name = "SpikeMetalEdge"
    spike_edge.polygon = PackedVector2Array([Vector2(-38,22),Vector2(-29,-18),Vector2(-19,22),Vector2(-10,-22),Vector2(0,22),Vector2(10,-22),Vector2(19,22),Vector2(29,-18),Vector2(38,22),Vector2(38,27),Vector2(-38,27)])
    spike_edge.color = Color(0.22, 0.28, 0.36, 1.0)
    trap.add_child(spike_edge)
    trap.move_child(spike_edge, 0)
    var trap_base: Polygon2D = Polygon2D.new()
    trap_base.name = "TrapBase"
    trap_base.polygon = PackedVector2Array([Vector2(-43,22),Vector2(43,22),Vector2(39,31),Vector2(-39,31)])
    trap_base.color = Color(0.12, 0.16, 0.22, 1.0)
    trap.add_child(trap_base)

    var warning: Polygon2D = Polygon2D.new()
    warning.name = "WarningSignal"
    warning.polygon = PackedVector2Array([Vector2(-38,-27),Vector2(38,-27),Vector2(38,-23),Vector2(-38,-23)])
    warning.color = Color(1.0, 0.75, 0.2, 0.9)
    trap.add_child(warning)

    var warning_glow: Polygon2D = Polygon2D.new()
    warning_glow.name = "GroundWarningGlow"
    warning_glow.polygon = PackedVector2Array([
        Vector2(-52, 25), Vector2(-42, 17), Vector2(42, 17),
        Vector2(52, 25), Vector2(42, 32), Vector2(-42, 32)
    ])
    warning_glow.color = Color(1.0, 0.24, 0.12, 0.0)
    trap.add_child(warning_glow)

    var left_marker: Polygon2D = Polygon2D.new()
    left_marker.name = "LeftWarningMarker"
    left_marker.polygon = PackedVector2Array([Vector2(-55, 9), Vector2(-49, 5), Vector2(-43, 9), Vector2(-49, 13)])
    left_marker.color = Color(1.0, 0.68, 0.18, 0.8)
    trap.add_child(left_marker)
    var right_marker: Polygon2D = Polygon2D.new()
    right_marker.name = "RightWarningMarker"
    right_marker.polygon = PackedVector2Array([Vector2(55, 9), Vector2(49, 5), Vector2(43, 9), Vector2(49, 13)])
    right_marker.color = Color(1.0, 0.68, 0.18, 0.8)
    trap.add_child(right_marker)

    trap.body_entered.connect(_on_spike_body_entered.bind(trap))
    _run_spike_trap_cycle(trap, shape_node, spikes, warning)

func _run_spike_trap_cycle(trap: Area2D, shape_node: CollisionShape2D, spikes: Polygon2D, warning: Polygon2D) -> void:
    var warning_glow: Polygon2D = trap.get_node("GroundWarningGlow") as Polygon2D
    var left_marker: Polygon2D = trap.get_node("LeftWarningMarker") as Polygon2D
    var right_marker: Polygon2D = trap.get_node("RightWarningMarker") as Polygon2D
    while is_instance_valid(trap):
        # Ловушка активируется только рядом с игроком, не создавая лишнюю нагрузку.
        if not is_instance_valid(player) or absf(player.global_position.x - trap.global_position.x) > 900.0:
            await get_tree().create_timer(0.25).timeout
            continue

        shape_node.set_deferred("disabled", true)
        spikes.color = Color(0.82, 0.22, 0.18, 1.0)
        spikes.position.y = 9.0
        warning.show()
        warning_glow.color = Color(1.0, 0.24, 0.12, 0.22)
        left_marker.show()
        right_marker.show()
        warning.modulate.a = 1.0

        # Сначала заметное предупреждение: мигающая полоса и маркеры по краям.
        var blink: Tween = create_tween()
        blink.set_loops(3)
        blink.tween_property(warning, "modulate:a", 0.12, 0.12)
        blink.tween_property(warning, "modulate:a", 1.0, 0.12)
        blink.parallel().tween_property(warning_glow, "color:a", 0.68, 0.36)
        blink.tween_property(warning_glow, "color:a", 0.22, 0.36)
        await get_tree().create_timer(1.08).timeout
        if not is_instance_valid(trap):
            return

        warning.hide()
        left_marker.hide()
        right_marker.hide()
        var rise: Tween = create_tween()
        rise.set_trans(Tween.TRANS_BACK)
        rise.set_ease(Tween.EASE_OUT)
        rise.tween_property(spikes, "position:y", 0.0, 0.16)
        rise.parallel().tween_property(warning_glow, "color:a", 0.82, 0.12)
        shape_node.set_deferred("disabled", false)
        # If the player stayed inside during the warning, body_entered may not fire.
        await get_tree().physics_frame
        if not is_instance_valid(trap):
            return
        if is_instance_valid(player) and trap.overlaps_body(player):
            player.take_damage(1, trap.global_position)
        await get_tree().create_timer(1.35).timeout
        if not is_instance_valid(trap):
            return

        # После атаки шипы визуально убираются, а зона становится безопасной.
        shape_node.set_deferred("disabled", true)
        var retract: Tween = create_tween()
        retract.set_trans(Tween.TRANS_BACK)
        retract.set_ease(Tween.EASE_IN)
        retract.tween_property(spikes, "position:y", 12.0, 0.2)
        retract.parallel().tween_property(warning_glow, "color:a", 0.0, 0.2)
        spikes.color = Color(0.42, 0.46, 0.52, 0.62)
        await get_tree().create_timer(1.15).timeout

func _on_spike_body_entered(body: Node2D, trap: Area2D) -> void:
    if body is RunnerPlayer:
        (body as RunnerPlayer).take_damage(1, trap.global_position)

func _create_moving_platform(x: float, y: float, travel: float) -> void:
    var platform: AnimatableBody2D = AnimatableBody2D.new()
    platform.name = "MovingPlatform_%d" % int(x)
    platform.position = Vector2(x, y)
    platform.collision_layer = 1
    platform.collision_mask = 0
    platform.sync_to_physics = true
    add_child(platform)
    var collision_shape: CollisionShape2D = CollisionShape2D.new()
    var rectangle: RectangleShape2D = RectangleShape2D.new()
    rectangle.size = Vector2(150.0, 22.0)
    collision_shape.shape = rectangle
    platform.add_child(collision_shape)
    var body_visual: Polygon2D = Polygon2D.new()
    body_visual.polygon = PackedVector2Array([Vector2(-75, -11), Vector2(75, -11), Vector2(68, 11), Vector2(-68, 11)])
    body_visual.color = _platform_color().lightened(0.12)
    platform.add_child(body_visual)
    var top_glow: Polygon2D = Polygon2D.new()
    top_glow.polygon = PackedVector2Array([Vector2(-68, -9), Vector2(68, -9), Vector2(58, -4), Vector2(-58, -4)])
    top_glow.color = Color(0.65, 0.95, 1.0, 0.85)
    platform.add_child(top_glow)
    var tween: Tween = create_tween()
    tween.set_loops()
    tween.set_trans(Tween.TRANS_SINE)
    tween.set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(platform, "position:y", y - travel, 1.65)
    tween.tween_property(platform, "position:y", y, 1.65)

func _create_spring_pad(x: float) -> void:
    var spring: Area2D = Area2D.new()
    spring.name = "SpringPad_%d" % int(x)
    spring.position = Vector2(x, FLOOR_Y - 62.0)
    spring.collision_layer = 0
    spring.collision_mask = 2
    spring.monitoring = true
    var shape_node: CollisionShape2D = CollisionShape2D.new()
    var shape: RectangleShape2D = RectangleShape2D.new()
    shape.size = Vector2(82.0, 28.0)
    shape_node.shape = shape
    spring.add_child(shape_node)
    var pad: Polygon2D = Polygon2D.new()
    pad.polygon = PackedVector2Array([Vector2(-41, 12), Vector2(-34, -9), Vector2(34, -9), Vector2(41, 12)])
    pad.color = Color(0.18, 0.82, 0.95, 1.0)
    spring.add_child(pad)
    var core: Polygon2D = Polygon2D.new()
    core.polygon = PackedVector2Array([Vector2(-22, 3), Vector2(-15, -4), Vector2(15, -4), Vector2(22, 3), Vector2(15, 8), Vector2(-15, 8)])
    core.color = Color(0.88, 0.98, 1.0, 1.0)
    spring.add_child(core)
    var spring_coil: Line2D = Line2D.new()
    spring_coil.name = "SpringCoil"
    spring_coil.width = 3.0
    spring_coil.default_color = Color(0.08, 0.3, 0.48, 0.95)
    spring_coil.points = PackedVector2Array([Vector2(-19, 9),Vector2(-13, 1),Vector2(-7, 9),Vector2(0, 1),Vector2(7, 9),Vector2(13, 1),Vector2(19, 9)])
    spring.add_child(spring_coil)
    var spring_light: Polygon2D = Polygon2D.new()
    spring_light.name = "SpringLight"
    spring_light.polygon = PackedVector2Array([Vector2(-30,-12),Vector2(-25,-20),Vector2(25,-20),Vector2(30,-12)])
    spring_light.color = Color(0.75, 0.98, 1.0, 0.5)
    spring.add_child(spring_light)
    add_child(spring)
    spring.body_entered.connect(_on_spring_body_entered.bind(spring))

func _on_spring_body_entered(body: Node2D, spring: Area2D) -> void:
    if body is RunnerPlayer and not bool(spring.get_meta("used", false)):
        spring.set_meta("used", true)
        var runner: RunnerPlayer = body as RunnerPlayer
        runner.velocity.y = RunnerPlayer.JUMP_VELOCITY * 1.65 * runner.gravity_direction
        runner.jumps_used = 1
        AudioManager.play_sfx("jump")
        var tween: Tween = create_tween()
        tween.tween_property(spring, "scale:y", 0.55, 0.08)
        tween.tween_property(spring, "scale:y", 1.0, 0.18)
        get_tree().create_timer(1.0).timeout.connect(func(): spring.set_meta("used", false))

func _create_solid_box(node_name: String, center: Vector2, dimensions: Vector2, fill_color: Color) -> void:
    var body: StaticBody2D = StaticBody2D.new()
    body.name = "%s_%d" % [node_name, get_child_count()]
    body.position = center
    body.collision_layer = 1
    body.collision_mask = 0
    add_child(body)

    var shape_node: CollisionShape2D = CollisionShape2D.new()
    var rectangle: RectangleShape2D = RectangleShape2D.new()
    rectangle.size = dimensions
    shape_node.shape = rectangle
    if node_name == "StoneBlock" or node_name == "AirPlatform":
        shape_node.one_way_collision = true
        shape_node.one_way_collision_margin = 18.0
    body.add_child(shape_node)

    var visual: Polygon2D = Polygon2D.new()
    visual.polygon = PackedVector2Array([
        Vector2(-dimensions.x * 0.5, -dimensions.y * 0.5),
        Vector2(dimensions.x * 0.5, -dimensions.y * 0.5),
        Vector2(dimensions.x * 0.5, dimensions.y * 0.5),
        Vector2(-dimensions.x * 0.5, dimensions.y * 0.5)
    ])
    visual.color = fill_color
    body.add_child(visual)

    var top_edge: Polygon2D = Polygon2D.new()
    top_edge.polygon = PackedVector2Array([
        Vector2(-dimensions.x * 0.5, -dimensions.y * 0.5),
        Vector2(dimensions.x * 0.5, -dimensions.y * 0.5),
        Vector2(dimensions.x * 0.5, -dimensions.y * 0.5 + 9.0),
        Vector2(-dimensions.x * 0.5, -dimensions.y * 0.5 + 9.0)
    ])
    top_edge.color = _platform_color()
    body.add_child(top_edge)

    var side_highlight: Polygon2D = Polygon2D.new()
    side_highlight.polygon = PackedVector2Array([
        Vector2(-dimensions.x * 0.5, -dimensions.y * 0.5 + 9.0),
        Vector2(-dimensions.x * 0.5 + 7.0, -dimensions.y * 0.5 + 15.0),
        Vector2(-dimensions.x * 0.5 + 7.0, dimensions.y * 0.5 - 5.0),
        Vector2(-dimensions.x * 0.5, dimensions.y * 0.5)
    ])
    side_highlight.color = fill_color.lightened(0.22)
    body.add_child(side_highlight)

    var lower_shadow: Polygon2D = Polygon2D.new()
    lower_shadow.polygon = PackedVector2Array([
        Vector2(-dimensions.x * 0.5 + 2.0, dimensions.y * 0.5 - 13.0),
        Vector2(dimensions.x * 0.5 - 2.0, dimensions.y * 0.5 - 13.0),
        Vector2(dimensions.x * 0.5 - 8.0, dimensions.y * 0.5 - 2.0),
        Vector2(-dimensions.x * 0.5 + 8.0, dimensions.y * 0.5 - 2.0)
    ])
    lower_shadow.color = fill_color.darkened(0.28)
    body.add_child(lower_shadow)

    var rim: Polygon2D = Polygon2D.new()
    rim.polygon = PackedVector2Array([
        Vector2(-dimensions.x * 0.5 + 5.0, -dimensions.y * 0.5 + 10.0),
        Vector2(dimensions.x * 0.5 - 5.0, -dimensions.y * 0.5 + 10.0),
        Vector2(dimensions.x * 0.5 - 12.0, -dimensions.y * 0.5 + 14.0),
        Vector2(-dimensions.x * 0.5 + 12.0, -dimensions.y * 0.5 + 14.0)
    ])
    rim.color = _platform_color().lightened(0.12)
    body.add_child(rim)

    if dimensions.x <= 260.0:
        var facet_count: int = 3 if dimensions.x > 100.0 else 2
        for facet_index: int in range(facet_count):
            var facet_x: float = -dimensions.x * 0.5 + dimensions.x * (float(facet_index) + 0.5) / float(facet_count)
            var facet: Polygon2D = Polygon2D.new()
            facet.name = "StoneFacet_%d" % facet_index
            facet.polygon = PackedVector2Array([
                Vector2(facet_x - dimensions.x * 0.11, -dimensions.y * 0.5 + 18.0),
                Vector2(facet_x + dimensions.x * 0.13, -dimensions.y * 0.5 + 15.0),
                Vector2(facet_x + dimensions.x * 0.19, dimensions.y * 0.5 - 17.0),
                Vector2(facet_x - dimensions.x * 0.05, dimensions.y * 0.5 - 20.0)
            ])
            var facet_color: Color = fill_color.lightened(0.13)
            facet_color.a = 0.48
            facet.color = facet_color
            body.add_child(facet)
        for rivet_x: float in [-dimensions.x * 0.5 + 13.0, dimensions.x * 0.5 - 13.0]:
            var rivet: Polygon2D = Polygon2D.new()
            rivet.name = "EdgeRivet"
            rivet.polygon = PackedVector2Array([
                Vector2(rivet_x, -dimensions.y * 0.5 + 17.0),
                Vector2(rivet_x + 3.5, -dimensions.y * 0.5 + 20.5),
                Vector2(rivet_x, -dimensions.y * 0.5 + 24.0),
                Vector2(rivet_x - 3.5, -dimensions.y * 0.5 + 20.5)
            ])
            rivet.color = _platform_color().lightened(0.32)
            body.add_child(rivet)

    if dimensions.x > 260.0:
        var seam_step: float = 190.0
        var seam_count: int = int(dimensions.x / seam_step)
        for seam_index: int in range(1, seam_count):
            var seam_x: float = -dimensions.x * 0.5 + float(seam_index) * seam_step
            var seam: Polygon2D = Polygon2D.new()
            seam.polygon = PackedVector2Array([
                Vector2(seam_x - 2.0, -dimensions.y * 0.5 + 19.0),
                Vector2(seam_x + 2.0, -dimensions.y * 0.5 + 19.0),
                Vector2(seam_x + 1.0, dimensions.y * 0.5 - 5.0),
                Vector2(seam_x - 2.0, dimensions.y * 0.5 - 5.0)
            ])
            seam.color = fill_color.darkened(0.22)
            body.add_child(seam)

            var facet: Polygon2D = Polygon2D.new()
            facet.polygon = PackedVector2Array([
                Vector2(seam_x + 12.0, -dimensions.y * 0.5 + 24.0),
                Vector2(seam_x + 42.0, -dimensions.y * 0.5 + 29.0),
                Vector2(seam_x + 31.0, -dimensions.y * 0.5 + 39.0),
                Vector2(seam_x + 8.0, -dimensions.y * 0.5 + 35.0)
            ])
            facet.color = fill_color.lightened(0.13)
            body.add_child(facet)
    else:
        var inset: Polygon2D = Polygon2D.new()
        inset.polygon = PackedVector2Array([
            Vector2(-dimensions.x * 0.5 + 12.0, -dimensions.y * 0.5 + 24.0),
            Vector2(dimensions.x * 0.5 - 12.0, -dimensions.y * 0.5 + 24.0),
            Vector2(dimensions.x * 0.5 - 17.0, dimensions.y * 0.5 - 17.0),
            Vector2(-dimensions.x * 0.5 + 17.0, dimensions.y * 0.5 - 17.0)
        ])
        inset.color = fill_color.lightened(0.09)
        inset.z_index = 1
        body.add_child(inset)

        var inset_line: Polygon2D = Polygon2D.new()
        inset_line.polygon = PackedVector2Array([
            Vector2(-dimensions.x * 0.5 + 18.0, -dimensions.y * 0.5 + 29.0),
            Vector2(dimensions.x * 0.5 - 18.0, -dimensions.y * 0.5 + 29.0),
            Vector2(dimensions.x * 0.5 - 23.0, -dimensions.y * 0.5 + 33.0),
            Vector2(-dimensions.x * 0.5 + 23.0, -dimensions.y * 0.5 + 33.0)
        ])
        inset_line.color = _platform_color().lightened(0.2)
        inset_line.z_index = 2
        body.add_child(inset_line)

func _ground_color() -> Color:
    var palette: Array[Color] = [
        Color(0.20, 0.38, 0.25), Color(0.48, 0.31, 0.17),
        Color(0.23, 0.22, 0.25), Color(0.55, 0.72, 0.84),
        Color(0.36, 0.17, 0.12), Color(0.34, 0.36, 0.43),
        Color(0.10, 0.36, 0.40), Color(0.30, 0.48, 0.57),
        Color(0.12, 0.23, 0.42), Color(0.20, 0.24, 0.40)
    ]
    return palette[clampi(GameManager.current_level - 1, 0, 9)]

func _platform_color() -> Color:
    return _ground_color().lightened(0.28)

func _block_color() -> Color:
    return _ground_color().darkened(0.12)

func _spawn_additional_enemies() -> void:
    # Враги уже заданы в Level1..Level10 как уникальные существа биома.
    # Не создаём поверх них ещё 22 случайных копии: переупорядочиваем готовых
    # врагов по ритму уровня и сохраняем исходную высоту летающих противников.
    var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
    var level_enemies: Array[Node2D] = []
    for enemy: Node in enemies:
        if enemy.get_parent() == self and enemy is Node2D:
            level_enemies.append(enemy as Node2D)
    level_enemies.sort_custom(func(a: Node2D, b: Node2D) -> bool:
        return a.position.x < b.position.x
    )

    var encounter_x: Array[float] = [1350.0, 3900.0, 7350.0, 11000.0, 14500.0, 15100.0, 15900.0]
    if level_enemies.size() <= 5:
        # Биомы с пятью уникальными врагами распределяют их по всей длине,
        # включая финальный участок перед ареной босса.
        encounter_x = [1350.0, 4650.0, 8200.0, 13000.0, 16200.0]
    var count: int = mini(level_enemies.size(), encounter_x.size())
    var occupied_positions: Array[Vector2] = []
    var previous_spawn_x: float = 650.0
    for i: int in range(count):
        var enemy: Node2D = level_enemies[i]
        # Высота берётся из сцены биома: наземные и воздушные типы
        # сохраняют свою исходную полосу движения.
        var spawn_y: float = clampf(enemy.position.y, 360.0, FLOOR_Y - 34.0)
        var desired_x: float = encounter_x[i]
        # Ищем ближайшее безопасное место только вперёд по маршруту.
        # Так сохраняется порядок волн и не возникает наложения врагов.
        var x: float = maxf(desired_x, previous_spawn_x + 500.0)
        var found_lane: bool = false
        while x <= BOSS_TRIGGER_X - 520.0:
            if _is_enemy_spawn_lane_clear(x, spawn_y, occupied_positions):
                found_lane = true
                break
            x += 180.0
        if not found_lane:
            # Безопасной позиции нет: не оставляем врага в исходной точке,
            # которая может пересекаться с ловушкой или препятствием.
            enemy.queue_free()
            continue
        enemy.global_position = Vector2(x, spawn_y)
        occupied_positions.append(Vector2(x, spawn_y))
        previous_spawn_x = x

func _is_enemy_spawn_lane_clear(x: float, spawn_y: float, occupied_positions: Array[Vector2]) -> bool:
    var level_index: int = clampi(GameManager.current_level, 1, 10)
    var shift: float = float((level_index - 1) % 4) * 90.0

    # Безопасная дистанция от края ямы, шипов и пружин.
    var gap_centers: Array[float] = [
        3385.0 + shift, 6845.0 - shift, 10245.0 + shift,
        13795.0 - shift, 17200.0 + shift
    ]
    for center: float in gap_centers:
        if absf(x - center) < 270.0:
            return false

    var trap_positions: Array[float] = [
        2250.0 + shift * 0.18, 5050.0 - shift * 0.18,
        8650.0 + shift * 0.18, 11900.0 - shift * 0.18,
        15150.0 + shift * 0.18, 18150.0 - shift * 0.18
    ]
    for trap_x: float in trap_positions:
        if absf(x - trap_x) < 230.0:
            return false

    var spring_positions: Array[float] = [
        3150.0 + shift * 0.5, 6600.0 + shift * 0.5,
        10000.0 + shift * 0.5, 13550.0 + shift * 0.5,
        16950.0 + shift * 0.5
    ]
    for spring_x: float in spring_positions:
        if absf(x - spring_x) < 195.0:
            return false

    # Не ставим наземных врагов вплотную к каменным блокам.
    if spawn_y >= 545.0:
        var block_positions: Array[float] = [1750.0, 2850.0, 4550.0, 5350.0, 6100.0, 7900.0, 9350.0, 10850.0, 12600.0, 14200.0, 15600.0, 16400.0, 17700.0]
        for i: int in range(block_positions.size()):
            var block_x: float = block_positions[i] + shift * (1.0 if i % 2 == 0 else -1.0)
            if absf(x - block_x) < 115.0:
                return false

    # Воздушные враги не должны появляться внутри платформ или движущихся мостов.
    if spawn_y < 570.0:
        var platform_positions: Array[float] = [1180.0, 2050.0, 2680.0, 4150.0, 4900.0, 5850.0, 7480.0, 8320.0, 9700.0, 11150.0, 11950.0, 13250.0, 14650.0, 15450.0, 16650.0, 18150.0]
        for i: int in range(platform_positions.size()):
            var platform_x: float = platform_positions[i] + shift * (1.0 if i % 2 == 0 else -1.0)
            if absf(x - platform_x) < 145.0 and absf(spawn_y - (505.0 if i % 3 == 0 else 525.0)) < 72.0:
                return false
        var moving_positions: Array[float] = [3385.0, 6835.0, 10235.0, 13795.0, 17205.0]
        for i: int in range(moving_positions.size()):
            var moving_x: float = moving_positions[i] + shift * (1.0 if i % 2 == 0 else -1.0)
            if absf(x - moving_x) < 115.0 and absf(spawn_y - 475.0) < 85.0:
                return false

    # Разделяем группы, чтобы игрок не получал несколько атак одновременно.
    for occupied: Vector2 in occupied_positions:
        if absf(x - occupied.x) < 460.0:
            return false
    return true

func _on_boss_defeated() -> void:
    GameManager.add_score(1000)
    GameManager.complete_level()
    player.can_double_jump = GameManager.has_upgrade("double_jump")
    upgrade_menu.show()
    GameManager.is_paused = true
    get_tree().paused = true

func _continue_after_upgrade() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    upgrade_menu.hide()
    if GameManager.current_level <= 10:
        LevelLoader.load_level(GameManager.current_level)
    else:
        get_tree().change_scene_to_file("res://scenes/Victory.tscn")

func _on_player_died() -> void:
    if GameManager.checkpoint_level == GameManager.current_level and GameManager.checkpoint_position != Vector2.ZERO:
        player.global_position = GameManager.checkpoint_position
        player.velocity = Vector2.ZERO
        player.health = player.max_health
        player.invulnerable = true
        GameManager.health = player.health
        GameManager.health_changed.emit(player.health)
        var respawn_timer: SceneTreeTimer = get_tree().create_timer(1.5)
        respawn_timer.timeout.connect(player._clear_invulnerability)
        return
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().call_deferred("change_scene_to_file", "res://scenes/GameOver.tscn")
