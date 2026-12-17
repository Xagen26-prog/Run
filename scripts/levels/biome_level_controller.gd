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

func _ready() -> void:
    super._ready()
    AudioManager.start_biome_music(biome + 1)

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
