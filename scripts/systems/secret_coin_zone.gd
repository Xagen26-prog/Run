extends Area2D
class_name SecretCoinZone

const COIN_SCENE: PackedScene = preload("res://scenes/Coin.tscn")
const BONUS_COIN_COUNT: int = 5
const COIN_SPREAD: float = 42.0

func _ready() -> void:
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if not body is RunnerPlayer:
        return
    for index: int in range(BONUS_COIN_COUNT):
        var coin: CoinPickup = COIN_SCENE.instantiate() as CoinPickup
        get_tree().current_scene.add_child(coin)
        coin.global_position = global_position + Vector2(float(index - 2) * COIN_SPREAD, -45.0)
    GameManager.add_score(250)
    queue_free()
