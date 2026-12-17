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
var bob_offset: float = 0.0
@onready var visual: Sprite2D = $Visual
var coin_glow: Polygon2D

func _ready() -> void:
    z_index = 12
    visual.z_index = 1
    visual.visible = true
    visual.modulate = Color.WHITE
    base_y = position.y
    body_entered.connect(_on_body_entered)
    _build_coin_glow()

func _process(delta: float) -> void:
    elapsed += delta
    var next_bob_offset: float = sin(elapsed * bob_speed) * bob_height
    position.y += next_bob_offset - bob_offset
    bob_offset = next_bob_offset
    if GameManager.has_upgrade("magnet"):
        var players: Array[Node] = get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            var player: Node2D = players[0] as Node2D
            var distance: float = global_position.distance_to(player.global_position)
            if distance <= MAGNET_RANGE:
                global_position = global_position.move_toward(player.global_position, MAGNET_SPEED * delta)
    visual.rotation = sin(elapsed * 2.4) * 0.08
    var coin_pulse: float = sin(elapsed * 4.0) * 0.025
    visual.scale = Vector2(0.55 + coin_pulse, 0.55 - coin_pulse * 0.5)
    if is_instance_valid(coin_glow):
        coin_glow.scale = Vector2.ONE * (1.0 + sin(elapsed * 3.2) * 0.07)

func _build_coin_glow() -> void:
    coin_glow = Polygon2D.new()
    coin_glow.name = "CoinGlow"
    coin_glow.z_index = -1
    var points: PackedVector2Array = PackedVector2Array()
    for i: int in range(28):
        var angle: float = TAU * float(i) / 28.0
        points.append(Vector2(cos(angle) * 25.0, sin(angle) * 25.0))
    coin_glow.polygon = points
    coin_glow.color = Color(1.0, 0.72, 0.16, 0.22)
    add_child(coin_glow)

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer:
        GameManager.add_coin(coin_value)
        AudioManager.play_sfx("coin")
        queue_free()
