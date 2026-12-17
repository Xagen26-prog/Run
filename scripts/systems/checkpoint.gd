extends Area2D
class_name RunCheckpoint

const ACTIVE_COLOR: Color = Color(0.25, 0.95, 0.6, 1.0)
const INACTIVE_COLOR: Color = Color(0.65, 0.65, 0.65, 1.0)
@onready var visual: Polygon2D = $Visual
var glow: Polygon2D
var elapsed: float = 0.0
var activated: bool = false

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    visual.color = INACTIVE_COLOR
    glow = Polygon2D.new()
    glow.name = "CheckpointGlow"
    glow.z_index = -1
    var points: PackedVector2Array = PackedVector2Array()
    for i: int in range(32):
        var angle: float = TAU * float(i) / 32.0
        points.append(Vector2(cos(angle) * 31.0, sin(angle) * 31.0))
    glow.polygon = points
    glow.color = Color(0.35, 0.85, 1.0, 0.2)
    add_child(glow)

func _process(delta: float) -> void:
    elapsed += delta
    if is_instance_valid(glow):
        var pulse: float = 1.0 + sin(elapsed * 3.2) * 0.1
        glow.scale = Vector2(pulse, pulse)
        glow.rotation = elapsed * 0.22

func _on_body_entered(body: Node2D) -> void:
    if not body is RunnerPlayer or activated:
        return
    activated = true
    GameManager.set_checkpoint(GameManager.current_level, global_position + Vector2(0.0, -70.0))
    visual.color = ACTIVE_COLOR
    glow.color = Color(0.25, 1.0, 0.62, 0.42)
    var label: Label = Label.new()
    label.name = "ActivatedLabel"
    label.text = "КОНТРОЛЬНАЯ ТОЧКА"
    label.position = Vector2(-112.0, -96.0)
    label.add_theme_font_size_override("font_size", 18)
    label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.76, 1.0))
    label.add_theme_color_override("font_outline_color", Color(0.02, 0.08, 0.07, 1.0))
    label.add_theme_constant_override("outline_size", 4)
    add_child(label)
    label.modulate.a = 0.0
    var notice: Tween = create_tween()
    notice.tween_property(label, "modulate:a", 1.0, 0.18)
    notice.tween_interval(1.25)
    notice.tween_property(label, "modulate:a", 0.0, 0.45)
    notice.tween_callback(label.queue_free)
