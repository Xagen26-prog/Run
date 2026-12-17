extends BaseBoss
class_name BiomeBoss

const HAZARD_SCENE: PackedScene = preload("res://scenes/BossHazard.tscn")
const BOSS_NAMES: Array[String] = ["Песчаный червь", "Пещерный голем", "Ледяная королева", "Титан магмы", "Заводной рыцарь", "Кракен", "Штормовой орёл", "Ядро вируса", "Космический император"]

enum Archetype { SAND, CAVE, ICE, MAGMA, CLOCKWORK, KRAKEN, STORM, VIRUS, COSMIC }
@export var archetype: Archetype = Archetype.SAND
@export var phase_attack_scale: float = 1.0

const TELEGRAPH_DURATION: float = 0.55

var state_clock: float = 0.0
var attack_number: int = 0
var telegraph_timer: float = 0.0
var attack_pending: bool = false
var pending_hazard: String = ""
signal telegraph_changed(attack_name: String)
signal arena_hazard_requested(kind: String, origin: Vector2)

func _ready() -> void:
    max_health = 18
    boss_name = BOSS_NAMES[archetype]
    attack_interval = 1.65
    super._ready()
    arena_hazard_requested.connect(_spawn_hazard)

func _boss_ai(delta: float) -> void:
    state_clock += delta
    phase = 1 if health > max_health * 0.66 else (2 if health > max_health * 0.33 else 3)
    velocity.x = 0.0

    if attack_pending:
        telegraph_timer -= delta
        if telegraph_timer <= 0.0:
            arena_hazard_requested.emit(pending_hazard, global_position)
            open_weakness(0.9 if phase == 1 else 0.75)
            attack_pending = false
            pending_hazard = ""
        return

    attack_timer += delta
    if attack_timer < attack_interval / phase_attack_scale:
        return
    attack_timer = 0.0
    attack_number = (attack_number + 1) % 4
    match archetype:
        Archetype.SAND:
            _sand_attack()
        Archetype.CAVE:
            _cave_attack()
        Archetype.ICE:
            _ice_attack()
        Archetype.MAGMA:
            _magma_attack()
        Archetype.CLOCKWORK:
            _clockwork_attack()
        Archetype.KRAKEN:
            _kraken_attack()
        Archetype.STORM:
            _storm_attack()
        Archetype.VIRUS:
            _virus_attack()
        Archetype.COSMIC:
            _cosmic_attack()

func _spawn_hazard(kind: String, origin: Vector2) -> void:
    var hazard: BossArenaHazard = HAZARD_SCENE.instantiate() as BossArenaHazard
    get_tree().current_scene.add_child(hazard)
    hazard.global_position = origin + Vector2(-85.0, -20.0)
    hazard.hazard_kind = kind
    hazard.speed += float(phase - 1) * 55.0

func _telegraph(name: String, hazard: String) -> void:
    telegraph_changed.emit(name)
    attack_telegraphed.emit(name)
    pending_hazard = hazard
    telegraph_timer = TELEGRAPH_DURATION
    attack_pending = true

func _sand_attack() -> void:
    var names: Array[String] = ["Подземный рывок", "Песчаная ловушка", "Вихрь", "Песчаный залп"]
    _telegraph(names[attack_number], "sand_burst")

func _cave_attack() -> void:
    var names: Array[String] = ["Каменный залп", "Обвал", "Удар кулаком", "Кристаллический импульс"]
    _telegraph(names[attack_number], "falling_rock")

func _ice_attack() -> void:
    var names: Array[String] = ["Ледяная волна", "Метель", "Ледяные клоны", "Заморозка платформ"]
    _telegraph(names[attack_number], "ice_shard")

func _magma_attack() -> void:
    var names: Array[String] = ["Лавовая волна", "Огненный шар", "Подъём лавы", "Магмовый взрыв"]
    _telegraph(names[attack_number], "lava_burst")

func _clockwork_attack() -> void:
    var names: Array[String] = ["Вращение лезвий", "Рывок рыцаря", "Механический залп", "Перестройка арены"]
    _telegraph(names[attack_number], "gear_blade")

func _kraken_attack() -> void:
    var names: Array[String] = ["Удар щупальцем", "Чернильное облако", "Водоворот", "Морской залп"]
    _telegraph(names[attack_number], "tentacle")

func _storm_attack() -> void:
    var names: Array[String] = ["Пикирование", "Молния", "Воздушный вихрь", "Штормовой порыв"]
    _telegraph(names[attack_number], "lightning")

func _virus_attack() -> void:
    var names: Array[String] = ["Глитч-рывок", "Вирусный залп", "Инверсия", "Телепорт"]
    _telegraph(names[attack_number], "glitch_pulse")

func _cosmic_attack() -> void:
    var names: Array[String] = ["Гравитационный колодец", "Метеоритный дождь", "Чёрная дыра", "Космический импульс"]
    _telegraph(names[attack_number], "meteor")
