extends Area2D
class_name CoinPickup

const VALUE: int = 1
@export var coin_value: int = VALUE
@export var bob_height: float = 8.0
@export var bob_speed: float = 3.0
var base_y: float
var elapsed: float = 0.0

func _ready() -> void:
    base_y = position.y
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    elapsed += delta
    position.y = base_y + sin(elapsed * bob_speed) * bob_height

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer:
        GameManager.add_coin(coin_value)
        queue_free()
