extends CharacterBody2D
class_name BaseBoss

signal health_changed(current: int, maximum: int)
signal attack_telegraphed(attack_name: String)
signal defeated

const GRAVITY: float = 1400.0
@export var boss_name: String = "Босс"
@export var max_health: int = 12
@export var attack_interval: float = 2.0

var health: int
var phase: int = 1
var vulnerable: bool = false
var attack_timer: float = 0.0
var alive: bool = true

func _ready() -> void:
    health = max_health
    add_to_group("bosses")
    health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    _boss_ai(delta)
    move_and_slide()

func _boss_ai(_delta: float) -> void:
    pass

func take_stomp() -> void:
    if vulnerable and alive:
        health -= 1
        health_changed.emit(health, max_health)
        if health <= 0:
            alive = false
            AudioManager.play_sfx("boss")
            defeated.emit()
            queue_free()

func open_weakness(duration: float = 1.0) -> void:
    vulnerable = true
    var timer: SceneTreeTimer = get_tree().create_timer(duration)
    timer.timeout.connect(func() -> void: vulnerable = false)
