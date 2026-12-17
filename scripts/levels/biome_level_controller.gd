extends LevelController
class_name BiomeLevelController

enum Biome { DESERT, CAVE, ICE, VOLCANO, CASTLE, WATER, SKY, CYBER, SPACE }
signal oxygen_changed(value: float)
@export var biome: Biome = Biome.DESERT
@export var mechanic_strength: float = 1.0

const DESERT_WIND: float = -65.0
const ICE_FRICTION: float = 0.88
const WATER_GRAVITY: float = 0.58
const SPACE_GRAVITY: float = 0.62
const LAVA_START_Y: float = 690.0
const LAVA_RISE_SPEED: float = 8.0
const OXYGEN_DRAIN: float = 2.5
const BIOME_HAZARD_SCENE: PackedScene = preload("res://scenes/BossHazard.tscn")
const HAZARD_INTERVAL: float = 5.2

var mechanic_clock: float = 0.0
var lava_y: float = LAVA_START_Y
var oxygen: float = 100.0
var hazard_clock: float = 0.0
var active_biome_zone: int = -1

func _ready() -> void:
    super._ready()
    AudioManager.start_biome_music(biome + 1)
    call_deferred("_build_biome_zones")

func _physics_process(delta: float) -> void:
    mechanic_clock += delta
    _update_biome_hazards(delta)
    player.gravity_multiplier = 1.0
    player.run_speed_multiplier = 1.0
    player.wind_force = 0.0
    player.invert_controls = false
    player.ice_friction = 1.0
    match biome:
        Biome.DESERT:
            _desert_effect()
        Biome.CAVE:
            _cave_effect()
        Biome.ICE:
            _ice_effect()
        Biome.VOLCANO:
            _volcano_effect(delta)
        Biome.CASTLE:
            _castle_effect()
        Biome.WATER:
            _water_effect(delta)
        Biome.SKY:
            _sky_effect()
        Biome.CYBER:
            _cyber_effect()
        Biome.SPACE:
            _space_effect()
    _apply_biome_zone_effect()

func _desert_effect() -> void:
    if fmod(mechanic_clock, 9.0) < 3.0:
        player.wind_force = DESERT_WIND * mechanic_strength
        player.run_speed_multiplier = 0.86

func _cave_effect() -> void:
    var pulse: float = 0.72 + absf(sin(mechanic_clock * 0.8)) * 0.28
    player.visual.modulate = Color(pulse, pulse, 0.9, 1.0)

func _ice_effect() -> void:
    player.ice_friction = ICE_FRICTION

func _volcano_effect(delta: float) -> void:
    lava_y -= LAVA_RISE_SPEED * mechanic_strength * delta
    if player.global_position.y > lava_y:
        player.take_damage(1)

func _castle_effect() -> void:
    if fmod(mechanic_clock, 4.0) < 0.12:
        player.wind_force = 90.0 * mechanic_strength

func _water_effect(delta: float) -> void:
    oxygen -= delta * OXYGEN_DRAIN
    oxygen_changed.emit(oxygen)
    player.gravity_multiplier = WATER_GRAVITY
    if oxygen <= 0.0:
        player.take_damage(1)
        oxygen = 100.0
        oxygen_changed.emit(oxygen)

func _sky_effect() -> void:
    player.wind_force = sin(mechanic_clock * 1.7) * 55.0 * mechanic_strength

func _cyber_effect() -> void:
    if fmod(mechanic_clock, 8.0) > 5.0:
        player.invert_controls = true

func _space_effect() -> void:
    player.gravity_multiplier = SPACE_GRAVITY
    player.wind_force = sin(mechanic_clock * 1.2) * 18.0

func _update_biome_hazards(delta: float) -> void:
    if boss_started:
        return
    hazard_clock += delta
    if hazard_clock < HAZARD_INTERVAL:
        return
    hazard_clock = 0.0

    var hazard_kind: String = "shockwave"
    var spawn_offset: Vector2 = Vector2(560.0, 0.0)
    var travel_direction: Vector2 = Vector2.LEFT
    var hazard_speed: float = 300.0

    match biome:
        Biome.DESERT:
            hazard_kind = "sand_burst"
            spawn_offset = Vector2(590.0, 12.0)
        Biome.CAVE:
            hazard_kind = "falling_rock"
            spawn_offset = Vector2(360.0, -250.0)
            travel_direction = Vector2.DOWN
            hazard_speed = 360.0
        Biome.ICE:
            hazard_kind = "ice_shard"
            spawn_offset = Vector2(590.0, -12.0)
            hazard_speed = 390.0
        Biome.VOLCANO:
            hazard_kind = "lava_burst"
            spawn_offset = Vector2(560.0, 20.0)
            hazard_speed = 340.0
        Biome.CASTLE:
            hazard_kind = "falling_rock"
            spawn_offset = Vector2(410.0, -230.0)
            travel_direction = Vector2.DOWN
            hazard_speed = 320.0
        Biome.WATER:
            hazard_kind = "tentacle"
            spawn_offset = Vector2(560.0, 18.0)
            hazard_speed = 280.0
        Biome.SKY:
            hazard_kind = "lightning"
            spawn_offset = Vector2(390.0, -250.0)
            travel_direction = Vector2.DOWN
            hazard_speed = 420.0
        Biome.CYBER:
            hazard_kind = "glitch_pulse"
            spawn_offset = Vector2(560.0, 0.0)
            hazard_speed = 360.0
        Biome.SPACE:
            hazard_kind = "meteor"
            spawn_offset = Vector2(420.0, -260.0)
            travel_direction = Vector2.DOWN
            hazard_speed = 380.0

    var hazard: BossArenaHazard = BIOME_HAZARD_SCENE.instantiate() as BossArenaHazard
    hazard.hazard_kind = hazard_kind
    hazard.direction = travel_direction
    hazard.speed = hazard_speed * mechanic_strength
    hazard.telegraph_time = 0.5
    hazard.lifetime = 3.0
    hazard.position = player.position + spawn_offset
    add_child(hazard)

func _build_biome_zones() -> void:
    var zone_positions: Array[float] = [1750.0, 5600.0, 8900.0, 14500.0, 17700.0]
    for i: int in range(zone_positions.size()):
        var zone: Area2D = Area2D.new()
        zone.name = "BiomeChallengeZone_%d" % i
        zone.position = Vector2(zone_positions[i], FLOOR_Y - 48.0)
        zone.collision_layer = 0
        zone.collision_mask = 2
        add_child(zone)
        var shape_node: CollisionShape2D = CollisionShape2D.new()
        var rectangle: RectangleShape2D = RectangleShape2D.new()
        rectangle.size = Vector2(220.0, 96.0)
        shape_node.shape = rectangle
        zone.add_child(shape_node)
        var field: Polygon2D = Polygon2D.new()
        field.polygon = PackedVector2Array([Vector2(-110, 38), Vector2(-85, -38), Vector2(85, -38), Vector2(110, 38)])
        field.color = _biome_zone_color()
        field.z_index = -1
        zone.add_child(field)
        var marker: Polygon2D = Polygon2D.new()
        marker.polygon = PackedVector2Array([Vector2(-14, -20), Vector2(0, -34), Vector2(14, -20), Vector2(0, -6)])
        marker.color = Color(1.0, 0.96, 0.72, 0.9)
        zone.add_child(marker)
        zone.body_entered.connect(_on_biome_zone_entered.bind(i))
        zone.body_exited.connect(_on_biome_zone_exited.bind(i))

func _biome_zone_color() -> Color:
    match biome:
        Biome.DESERT:
            return Color(0.86, 0.62, 0.25, 0.28)
        Biome.CAVE:
            return Color(0.45, 0.43, 0.62, 0.32)
        Biome.ICE:
            return Color(0.45, 0.85, 1.0, 0.32)
        Biome.VOLCANO:
            return Color(1.0, 0.25, 0.08, 0.35)
        Biome.CASTLE:
            return Color(0.72, 0.76, 0.88, 0.3)
        Biome.WATER:
            return Color(0.08, 0.55, 0.92, 0.32)
        Biome.SKY:
            return Color(0.62, 0.92, 1.0, 0.3)
        Biome.CYBER:
            return Color(0.85, 0.15, 1.0, 0.3)
        Biome.SPACE:
            return Color(0.3, 0.45, 1.0, 0.34)
    return Color(0.4, 0.8, 0.9, 0.3)

func _on_biome_zone_entered(body: Node2D, zone_index: int) -> void:
    if body is RunnerPlayer:
        active_biome_zone = zone_index
        if biome == Biome.VOLCANO:
            (body as RunnerPlayer).take_damage(1, global_position)

func _on_biome_zone_exited(body: Node2D, zone_index: int) -> void:
    if body is RunnerPlayer and active_biome_zone == zone_index:
        active_biome_zone = -1

func _apply_biome_zone_effect() -> void:
    if active_biome_zone < 0:
        return
    match biome:
        Biome.DESERT:
            player.run_speed_multiplier = 0.58
        Biome.CAVE:
            player.gravity_multiplier = 1.35
        Biome.ICE:
            player.ice_friction = 0.62
        Biome.VOLCANO:
            player.run_speed_multiplier = 0.82
        Biome.CASTLE:
            player.wind_force += 150.0 * mechanic_strength
        Biome.WATER:
            player.gravity_multiplier = 0.34
            player.wind_force -= 95.0 * mechanic_strength
        Biome.SKY:
            player.wind_force += 135.0 * mechanic_strength
        Biome.CYBER:
            player.run_speed_multiplier = 0.62
        Biome.SPACE:
            player.gravity_multiplier = 0.28
