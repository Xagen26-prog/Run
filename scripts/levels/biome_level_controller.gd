extends LevelController
class_name BiomeLevelController

enum Biome { DESERT, CAVE, ICE, VOLCANO, CASTLE, WATER, SKY, CYBER, SPACE }
@export var biome: Biome = Biome.DESERT
@export var mechanic_strength: float = 1.0

const DESERT_WIND: float = 55.0
const ICE_DRAG: float = 0.96
const WATER_GRAVITY: float = 0.58
const SPACE_GRAVITY: float = 0.62
const LAVA_START_X: float = 900.0
const LAVA_RISE_SPEED: float = 7.0

var mechanic_clock: float = 0.0
var lava_height: float = 900.0
var oxygen: float = 100.0

func _physics_process(delta: float) -> void:
    mechanic_clock += delta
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
        player.velocity.x = maxf(player.velocity.x - DESERT_WIND * mechanic_strength, 180.0)

func _cave_effect() -> void:
    if fmod(mechanic_clock, 7.0) < 0.15:
        player.modulate = Color(0.7, 0.72, 0.85, 1.0)
    else:
        player.modulate = Color.WHITE

func _ice_effect() -> void:
    if player.is_on_floor():
        player.velocity.x *= ICE_DRAG

func _volcano_effect(delta: float) -> void:
    lava_height -= LAVA_RISE_SPEED * mechanic_strength * delta
    if player.global_position.y > lava_height:
        player.take_damage(1)

func _castle_effect() -> void:
    if fmod(mechanic_clock, 4.0) < 0.08:
        player.velocity.x += 75.0 * mechanic_strength

func _water_effect(delta: float) -> void:
    oxygen -= delta * 2.5
    player.velocity.y *= WATER_GRAVITY
    if oxygen <= 0.0:
        player.take_damage(1)
        oxygen = 100.0

func _sky_effect() -> void:
    player.velocity.y += sin(mechanic_clock * 1.7) * 9.0 * mechanic_strength

func _cyber_effect() -> void:
    if fmod(mechanic_clock, 8.0) > 5.0:
        player.velocity.x = -absf(player.velocity.x)

func _space_effect() -> void:
    player.velocity.y *= SPACE_GRAVITY
    player.velocity.y += sin(mechanic_clock * 1.2) * 5.0
