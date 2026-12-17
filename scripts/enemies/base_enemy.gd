extends CharacterBody2D
class_name BaseEnemy

signal died(points: int)
signal player_hit(damage: int)

const GRAVITY: float = 1300.0
const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/DeathBurst.tscn")
@export var move_speed: float = 90.0
@export var hit_points: int = 1
@export var contact_damage: int = 1
@export var points: int = 100
@export var patrol_distance: float = 100.0

@onready var visual: Node2D = $Visual

var spawn_x: float
var direction: float = -1.0
var alive: bool = true

func _ready() -> void:
    spawn_x = global_position.x
    add_to_group("enemies")

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    _move_ai(delta)
    move_and_slide()
    if absf(global_position.x - spawn_x) >= patrol_distance:
        direction *= -1.0

func _move_ai(_delta: float) -> void:
    velocity.x = direction * move_speed

func receive_stomp() -> void:
    defeat()

func receive_hit(damage: int) -> void:
    hit_points -= damage
    if hit_points <= 0:
        defeat()

func defeat() -> void:
    if not alive:
        return
    alive = false
    died.emit(points)
    GameManager.add_score(points)
    AudioManager.play_sfx("stomp")
    var burst: DeathBurst = DEATH_BURST_SCENE.instantiate() as DeathBurst
    get_tree().current_scene.add_child(burst)
    burst.global_position = global_position
    var death_tween: Tween = create_tween()
    death_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    death_tween.tween_property(visual, "scale", Vector2(1.25, 0.12), 0.12)
    death_tween.tween_callback(queue_free)

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer and alive:
        (body as RunnerPlayer).take_damage(contact_damage, global_position)
