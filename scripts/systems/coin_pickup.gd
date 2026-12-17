extends Area2D
class_name CoinPickup

const VALUE: int = 1
const MAGNET_RANGE: float = 260.0
const MAGNET_SPEED: float = 520.0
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
    if GameManager.has_upgrade("magnet"):
        var players: Array[Node] = get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            var player: Node2D = players[0] as Node2D
            if global_position.distance_to(player.global_position) <= MAGNET_RANGE:
                global_position = global_position.move_toward(player.global_position, MAGNET_SPEED * delta)
    position.y = base_y + sin(elapsed * bob_speed) * bob_height

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer:
        GameManager.add_coin(coin_value)
        AudioManager.play_sfx("coin")
        queue_free()
