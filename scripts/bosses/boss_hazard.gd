extends Area2D
class_name BossArenaHazard

const DEFAULT_SPEED: float = 260.0
const DEFAULT_LIFETIME: float = 3.2
@export var speed: float = DEFAULT_SPEED
@export var damage: int = 1
@export var lifetime: float = DEFAULT_LIFETIME
@export var telegraph_time: float = 0.35
@export var hazard_kind: String = "shockwave"
var direction: Vector2 = Vector2.LEFT
var active: bool = false

@onready var visual: Polygon2D = $Visual
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    match hazard_kind:
        "ice_shard":
            visual.color = Color(0.45, 0.85, 1.0, 0.65)
        "lava_burst":
            visual.color = Color(1.0, 0.22, 0.05, 0.7)
        "lightning":
            visual.color = Color(0.95, 0.9, 0.25, 0.7)
        "glitch_pulse":
            visual.color = Color(0.8, 0.2, 1.0, 0.7)
        "meteor", "falling_rock":
            visual.color = Color(0.55, 0.52, 0.5, 0.8)
        "tentacle":
            visual.color = Color(0.1, 0.65, 0.72, 0.75)
        _:
            visual.color = Color(1.0, 0.35, 0.2, 0.55)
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
