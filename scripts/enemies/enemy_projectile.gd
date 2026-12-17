extends Area2D
class_name EnemyProjectile

const DEFAULT_SPEED: float = 360.0
const DEFAULT_LIFETIME: float = 3.0
@export var speed: float = DEFAULT_SPEED
@export var damage: int = 1
@export var lifetime: float = DEFAULT_LIFETIME
var direction: Vector2 = Vector2.LEFT

func _ready() -> void:
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    lifetime -= delta
    if lifetime <= 0.0:
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer:
        (body as RunnerPlayer).take_damage(damage)
        queue_free()
