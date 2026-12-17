extends BaseEnemy
class_name ClockworkBee

const HOVER_TIME: float = 1.0
const ALIGN_TIME: float = 0.42
const CHARGE_TIME: float = 0.52
const ORBIT_TIME: float = 0.75

enum State { HOVER, ALIGN, CHARGE, ORBIT }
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
            velocity = Vector2(-move_speed * 0.45, sin(state_clock * 3.8) * 42.0)
            if state_clock >= HOVER_TIME:
                state = State.ALIGN
                state_clock = 0.0
        State.ALIGN:
            velocity = Vector2(-move_speed * 0.25, move_toward(velocity.y, 0.0, 360.0 * delta))
            if state_clock >= ALIGN_TIME:
                state = State.CHARGE
                state_clock = 0.0
        State.CHARGE:
            velocity = Vector2(-move_speed * 2.8, cos(state_clock * 12.0) * 28.0)
            if state_clock >= CHARGE_TIME:
                state = State.ORBIT
                state_clock = 0.0
        State.ORBIT:
            velocity = Vector2(-move_speed * 0.7, sin(state_clock * 8.0) * 85.0)
            if state_clock >= ORBIT_TIME:
                state = State.HOVER
                state_clock = 0.0
