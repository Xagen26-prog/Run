extends BaseEnemy
class_name UFOEnemy

const HOVER_TIME: float = 0.9
const TRACTOR_TIME: float = 0.6
const BLINK_TIME: float = 0.42

enum State { HOVER, TRACTOR, BLINK }
var state: State = State.HOVER
var state_clock: float = 0.0
var home_y: float = 0.0

func _ready() -> void:
    super._ready()
    home_y = global_position.y

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.HOVER:
            velocity = Vector2(-move_speed * 0.35, sin(state_clock * 3.0) * 35.0)
            if state_clock >= HOVER_TIME:
                state = State.TRACTOR
                state_clock = 0.0
        State.TRACTOR:
            velocity = Vector2(-move_speed * 0.15, sin(state_clock * 12.0) * 12.0)
            visual.scale.y = 1.15
            if state_clock >= TRACTOR_TIME:
                visual.scale.y = 1.0
                state = State.BLINK
                state_clock = 0.0
        State.BLINK:
            velocity = Vector2(-move_speed * 1.7, -85.0)
            if state_clock >= BLINK_TIME:
                state = State.HOVER
                state_clock = 0.0
