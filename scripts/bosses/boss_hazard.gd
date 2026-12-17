extends Area2D
class_name BossArenaHazard

const DEFAULT_SPEED: float = 260.0
const DEFAULT_LIFETIME: float = 3.2
@export var speed: float = DEFAULT_SPEED
@export var damage: int = 1
@export var lifetime: float = DEFAULT_LIFETIME
@export var telegraph_time: float = 0.35
var direction: Vector2 = Vector2.LEFT
var active: bool = false

@onready var visual: Polygon2D = $Visual
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    collision.set_deferred("disabled", true)
    var timer: SceneTreeTimer = get_tree().create_timer(telegraph_time)
    timer.timeout.connect(_activate)

func _physics_process(delta: float) -> void:
    lifetime -= delta
    if active:
        global_position += direction * speed * delta
    if lifetime <= 0.0:
        queue_free()

func _activate() -> void:
    active = true
    collision.set_deferred("disabled", false)
    visual.modulate = Color(1.0, 0.35, 0.2, 1.0)

func _on_body_entered(body: Node2D) -> void:
    if active and body is RunnerPlayer:
        (body as RunnerPlayer).take_damage(damage)
        queue_free()
