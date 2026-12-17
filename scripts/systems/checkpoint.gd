extends Area2D
class_name RunCheckpoint

const ACTIVE_COLOR: Color = Color(0.25, 0.95, 0.6, 1.0)
const INACTIVE_COLOR: Color = Color(0.65, 0.65, 0.65, 1.0)
@onready var visual: Polygon2D = $Visual

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    visual.color = INACTIVE_COLOR

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer:
        GameManager.set_checkpoint(GameManager.current_level, global_position + Vector2(0.0, -70.0))
        visual.color = ACTIVE_COLOR
