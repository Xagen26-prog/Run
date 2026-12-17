extends Node2D
class_name BossDeathBurst

const LIFETIME: float = 1.35

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var timer: SceneTreeTimer = get_tree().create_timer(LIFETIME)
    timer.timeout.connect(queue_free)
