extends BaseBoss
class_name KingSlime

enum State { WAIT, TELEGRAPH, LEAP, LAND, RECOVER, SUMMON }
const LEAP_VELOCITY: float = -680.0
const SHOCKWAVE_SPEED: float = 240.0
const HAZARD_SCENE: PackedScene = preload("res://scenes/BossHazard.tscn")
const MINION_SCENE: PackedScene = preload("res://scenes/EnemySlime.tscn")
var state: State = State.WAIT
var state_time: float = 0.0
var attack_index: int = 0

signal shockwave_requested(position_x: float)
signal minions_requested(position_x: float)

func _ready() -> void:
    boss_name = "Король Слизней"
    max_health = 15
    attack_interval = 1.8
    super._ready()
    shockwave_requested.connect(_spawn_shockwave)
    minions_requested.connect(_spawn_minions)

func _boss_ai(delta: float) -> void:
    state_time += delta
    attack_timer += delta
    phase = 1 if health > max_health * 0.66 else (2 if health > max_health * 0.33 else 3)
    match state:
        State.WAIT:
            velocity.x = 0.0
            if attack_timer >= attack_interval:
                attack_timer = 0.0
                state = State.TELEGRAPH
                attack_telegraphed.emit("Король готовит атаку")
                state_time = 0.0
        State.TELEGRAPH:
            velocity.x = 0.0
            if state_time >= 0.65:
                attack_index = (attack_index + 1) % (2 if phase == 1 else 3)
                if attack_index == 0:
                    state = State.LEAP
                    velocity.y = LEAP_VELOCITY
                elif attack_index == 1:
                    shockwave_requested.emit(global_position.x)
                    state = State.RECOVER
                else:
                    minions_requested.emit(global_position.x)
                    state = State.SUMMON
                state_time = 0.0
        State.LEAP:
            if is_on_floor() and state_time > 0.2:
                shockwave_requested.emit(global_position.x)
                state = State.RECOVER
                state_time = 0.0
        State.SUMMON:
            if state_time > 0.4:
                state = State.RECOVER
                state_time = 0.0
        State.RECOVER:
            velocity.x = 0.0
            if state_time > 0.9:
                open_weakness(1.0)
                state = State.WAIT
                state_time = 0.0

func _spawn_shockwave(position_x: float) -> void:
    var hazard: BossArenaHazard = HAZARD_SCENE.instantiate() as BossArenaHazard
    hazard.global_position = Vector2(position_x - 80.0, global_position.y + 35.0)
    hazard.speed = SHOCKWAVE_SPEED
    get_tree().current_scene.add_child(hazard)

func _spawn_minions(position_x: float) -> void:
    for offset: float in [-90.0, 90.0]:
        var minion: Node2D = MINION_SCENE.instantiate() as Node2D
        get_tree().current_scene.add_child(minion)
        minion.global_position = Vector2(position_x + offset, global_position.y + 35.0)
