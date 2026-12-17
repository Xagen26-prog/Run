extends CharacterBody2D
class_name BaseBoss

signal health_changed(current: int, maximum: int)
signal attack_telegraphed(attack_name: String)
signal defeated

const GRAVITY: float = 1400.0
const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/BossDeathBurst.tscn")
@export var boss_name: String = "Босс"
@export var max_health: int = 12
@export var attack_interval: float = 2.0

@onready var visual: Node2D = $Visual

var health: int
var phase: int = 1
var vulnerable: bool = false
var attack_timer: float = 0.0
var alive: bool = true
var hit_cooldown: float = 0.0
var visual_clock: float = 0.0
var boss_aura: Polygon2D
var boss_orbiters: Array[Polygon2D] = []
var boss_rings: Array[Line2D] = []

func _ready() -> void:
    health = max_health
    add_to_group("bosses")
    health_changed.emit(health, max_health)
    _build_boss_visuals()
    _build_contact_area()

func _process(delta: float) -> void:
    if not alive or not is_instance_valid(visual):
        return
    visual_clock += delta
    visual.scale.y = 1.0 + sin(visual_clock * 2.8) * 0.025
    visual.rotation = sin(visual_clock * 1.7) * 0.018
    if is_instance_valid(boss_aura):
        boss_aura.rotation = visual_clock * 0.18
        boss_aura.scale = Vector2.ONE * (1.0 + sin(visual_clock * 2.0) * 0.035)
    for i: int in range(boss_orbiters.size()):
        var orbiter: Polygon2D = boss_orbiters[i]
        if is_instance_valid(orbiter):
            var angle: float = visual_clock * (0.72 if i % 2 == 0 else -0.58) + TAU * float(i) / 3.0
            orbiter.position = Vector2(cos(angle) * 104.0, sin(angle) * 72.0 - 8.0)
            orbiter.rotation = -angle * 1.8
    for i: int in range(boss_rings.size()):
        if is_instance_valid(boss_rings[i]):
            boss_rings[i].rotation = visual_clock * (0.12 if i == 0 else -0.16)

func _build_boss_visuals() -> void:
    boss_aura = Polygon2D.new()
    boss_aura.name = "BossAura"
    boss_aura.z_index = -1
    var aura_points: PackedVector2Array = PackedVector2Array()
    for i: int in range(40):
        var angle: float = TAU * float(i) / 40.0
        aura_points.append(Vector2(cos(angle) * 96.0, sin(angle) * 72.0))
    boss_aura.polygon = aura_points
    var aura_color: Color = Color(0.35, 0.82, 1.0, 0.18)
    if visual is Polygon2D:
        aura_color = (visual as Polygon2D).color.lightened(0.35)
        aura_color.a = 0.22
    boss_aura.color = aura_color
    add_child(boss_aura)

    for ring_index: int in range(2):
        var ring: Line2D = Line2D.new()
        ring.name = "BossEnergyRing_%d" % ring_index
        ring.width = 2.5 if ring_index == 0 else 1.7
        ring.closed = true
        ring.z_index = -1
        ring.default_color = Color(0.65, 0.94, 1.0, 0.48) if ring_index == 0 else Color(1.0, 0.68, 0.35, 0.34)
        var ring_points: PackedVector2Array = PackedVector2Array()
        for point_index: int in range(48):
            var ring_angle: float = TAU * float(point_index) / 48.0
            var ring_y: float = 58.0 if ring_index == 0 else 67.0
            ring_points.append(Vector2(cos(ring_angle) * (112.0 if ring_index == 0 else 120.0), sin(ring_angle) * ring_y))
        ring.points = ring_points
        add_child(ring)
        boss_rings.append(ring)

    for orbiter_index: int in range(3):
        var orbiter: Polygon2D = Polygon2D.new()
        orbiter.name = "BossOrbitShard_%d" % orbiter_index
        orbiter.polygon = PackedVector2Array([Vector2(0, -9), Vector2(6, 0), Vector2(0, 9), Vector2(-6, 0)])
        orbiter.color = Color(0.7, 0.96, 1.0, 0.9) if orbiter_index != 1 else Color(1.0, 0.72, 0.35, 0.9)
        add_child(orbiter)
        boss_orbiters.append(orbiter)

    var face: Node2D = Node2D.new()
    face.name = "BossFaceDetails"
    visual.add_child(face)

    var crown: Polygon2D = Polygon2D.new()
    crown.polygon = PackedVector2Array([Vector2(-48, -54), Vector2(-40, -91), Vector2(-18, -67), Vector2(0, -101), Vector2(18, -67), Vector2(40, -91), Vector2(48, -54)])
    var boss_base_color: Color = Color(0.9, 0.75, 0.35, 1.0)
    if visual is Polygon2D:
        boss_base_color = (visual as Polygon2D).color
    crown.color = boss_base_color.lightened(0.24)
    face.add_child(crown)

    var eye_glow: Polygon2D = Polygon2D.new()
    eye_glow.polygon = PackedVector2Array([Vector2(-53, -23), Vector2(-39, -38), Vector2(-17, -34), Vector2(-10, -18), Vector2(10, -18), Vector2(17, -34), Vector2(39, -38), Vector2(53, -23), Vector2(40, -8), Vector2(15, -8), Vector2(-15, -8), Vector2(-40, -8)])
    eye_glow.color = Color(0.35, 0.92, 1.0, 0.28)
    face.add_child(eye_glow)

    var eyes: Polygon2D = Polygon2D.new()
    eyes.polygon = PackedVector2Array([Vector2(-48, -24), Vector2(-39, -32), Vector2(-25, -29), Vector2(-22, -15), Vector2(-42, -13), Vector2(22, -15), Vector2(25, -29), Vector2(39, -32), Vector2(48, -24), Vector2(42, -13), Vector2(22, -13)])
    eyes.color = Color(0.95, 0.99, 1.0, 1.0)
    face.add_child(eyes)

    var pupils: Polygon2D = Polygon2D.new()
    pupils.polygon = PackedVector2Array([Vector2(-39, -27), Vector2(-31, -27), Vector2(-31, -17), Vector2(-39, -17), Vector2(31, -27), Vector2(39, -27), Vector2(39, -17), Vector2(31, -17)])
    pupils.color = Color(0.025, 0.055, 0.09, 1.0)
    face.add_child(pupils)

    var mouth: Polygon2D = Polygon2D.new()
    mouth.polygon = PackedVector2Array([Vector2(-19, 17), Vector2(0, 24), Vector2(19, 17), Vector2(12, 31), Vector2(-12, 31)])
    mouth.color = Color(0.12, 0.035, 0.055, 0.92)
    face.add_child(mouth)

    var chest_core: Polygon2D = Polygon2D.new()
    chest_core.polygon = PackedVector2Array([Vector2(0, -2), Vector2(17, 15), Vector2(0, 36), Vector2(-17, 15)])
    chest_core.color = Color(0.65, 0.94, 1.0, 0.82)
    face.add_child(chest_core)

    var shoulder_left: Polygon2D = Polygon2D.new()
    shoulder_left.name = "LeftShoulderArmor"
    shoulder_left.polygon = PackedVector2Array([Vector2(-44,-5),Vector2(-67,-19),Vector2(-78,-4),Vector2(-67,15),Vector2(-45,12)])
    shoulder_left.color = boss_base_color.darkened(0.18)
    face.add_child(shoulder_left)

    var shoulder_right: Polygon2D = Polygon2D.new()
    shoulder_right.name = "RightShoulderArmor"
    shoulder_right.polygon = PackedVector2Array([Vector2(44,-5),Vector2(67,-19),Vector2(78,-4),Vector2(67,15),Vector2(45,12)])
    shoulder_right.color = boss_base_color.darkened(0.18)
    face.add_child(shoulder_right)

    var core_ring: Polygon2D = Polygon2D.new()
    core_ring.name = "CoreRing"
    var ring_points: PackedVector2Array = PackedVector2Array()
    for ring_index: int in range(32):
        var ring_angle: float = TAU * float(ring_index) / 32.0
        ring_points.append(Vector2(cos(ring_angle) * 25.0, 17.0 + sin(ring_angle) * 25.0))
    core_ring.polygon = ring_points
    core_ring.color = Color(0.72, 0.96, 1.0, 0.35)
    face.add_child(core_ring)

    var forehead_gem: Polygon2D = Polygon2D.new()
    forehead_gem.name = "ForeheadGem"
    forehead_gem.polygon = PackedVector2Array([Vector2(0,-78),Vector2(11,-65),Vector2(0,-51),Vector2(-11,-65)])
    forehead_gem.color = Color(0.8, 0.96, 1.0, 0.95)
    face.add_child(forehead_gem)

func _physics_process(delta: float) -> void:
    hit_cooldown = maxf(hit_cooldown - delta, 0.0)
    if not alive:
        return
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    _boss_ai(delta)
    move_and_slide()
    _check_stomp_contacts()

func _build_contact_area() -> void:
    var source_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
    if source_shape == null or source_shape.shape == null:
        return
    var contact_area: Area2D = Area2D.new()
    contact_area.name = "BossContactArea"
    contact_area.collision_layer = 0
    contact_area.collision_mask = 2
    contact_area.monitoring = true
    var contact_shape: CollisionShape2D = CollisionShape2D.new()
    contact_shape.shape = source_shape.shape.duplicate()
    contact_area.add_child(contact_shape)
    add_child(contact_area)
    contact_area.body_entered.connect(_on_contact_body_entered)

func _on_contact_body_entered(body: Node2D) -> void:
    if not alive or not body is RunnerPlayer:
        return
    var runner: RunnerPlayer = body as RunnerPlayer
    var descending_from_above: bool = runner.gravity_direction > 0.0 and runner.velocity.y > 0.0 and runner.global_position.y < global_position.y - 38.0
    if not descending_from_above:
        runner.take_damage(1, global_position)

func _check_stomp_contacts() -> void:
    if not alive:
        return
    var source_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
    if source_shape == null or source_shape.shape == null:
        return
    var boss_size: Vector2 = source_shape.shape.get_rect().size
    var boss_top: float = global_position.y + source_shape.position.y - boss_size.y * 0.5
    for player_node: Node in get_tree().get_nodes_in_group("player"):
        if not player_node is RunnerPlayer:
            continue
        var runner: RunnerPlayer = player_node as RunnerPlayer
        if runner.gravity_direction < 0.0 or runner.velocity.y <= 0.0:
            continue
        var player_size: Vector2 = runner.hitbox.shape.get_rect().size
        var player_bottom: float = runner.global_position.y + runner.hitbox.position.y + player_size.y * 0.5
        var horizontal_reach: float = boss_size.x * 0.5 + player_size.x * 0.5 - 8.0
        if absf(runner.global_position.x - global_position.x) > horizontal_reach:
            continue
        if player_bottom < boss_top - 22.0 or player_bottom > boss_top + 20.0:
            continue
        if take_stomp():
            runner.stomp_bounce()
        else:
            runner.velocity.y = RunnerPlayer.JUMP_VELOCITY * 0.45

func _boss_ai(_delta: float) -> void:
    pass

func take_stomp() -> bool:
    if not alive or hit_cooldown > 0.0:
        return false
    hit_cooldown = 0.45
    health = maxi(health - 3, 0)
    health_changed.emit(health, max_health)
    visual.modulate = Color(1.0, 0.82, 0.45, 1.0)
    if health <= 0:
        alive = false
        AudioManager.play_sfx("boss")
        var burst: BossDeathBurst = DEATH_BURST_SCENE.instantiate() as BossDeathBurst
        get_tree().current_scene.add_child(burst)
        burst.global_position = global_position
        var death_tween: Tween = create_tween()
        death_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
        death_tween.tween_property(visual, "scale", Vector2(1.6, 0.15), 0.28)
        death_tween.tween_callback(queue_free)
        Engine.time_scale = 0.25
        var finale_timer: SceneTreeTimer = get_tree().create_timer(0.5, true, false, true)
        finale_timer.timeout.connect(func() -> void: Engine.time_scale = 1.0)
        var players: Array[Node] = get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            var player: Node = players[0]
            var camera: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
            if camera != null:
                camera.offset = Vector2(18.0, 0.0)
                var shake_tween: Tween = camera.create_tween()
                shake_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
                shake_tween.tween_property(camera, "offset", Vector2.ZERO, 0.35)
        defeated.emit()
    return true

func open_weakness(duration: float = 1.0) -> void:
    vulnerable = true
    visual.modulate = Color(1.0, 0.72, 0.25, 1.0)
    var timer: SceneTreeTimer = get_tree().create_timer(duration)
    timer.timeout.connect(_close_weakness)

func _close_weakness() -> void:
    vulnerable = false
    if is_instance_valid(visual):
        visual.modulate = Color.WHITE
