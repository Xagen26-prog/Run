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

var mechanic_clock: float = 0.0
var lava_y: float = LAVA_START_Y
var oxygen: float = 100.0

func _ready() -> void:
    super._ready()
    AudioManager.start_biome_music(biome + 1)

func _physics_process(delta: float) -> void:
    mechanic_clock += delta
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
