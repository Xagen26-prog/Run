extends Node2D
class_name DeathBurst

const LIFETIME: float = 0.75

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var timer: SceneTreeTimer = get_tree().create_timer(LIFETIME)
    timer.timeout.connect(queue_free)
