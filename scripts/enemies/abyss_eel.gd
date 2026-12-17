extends BaseEnemy
class_name AbyssEel

const SWIM_TIME: float = 1.15
const COIL_TIME: float = 0.48
const LUNGE_TIME: float = 0.62
const LUNGE_SPEED: float = 2.7

enum State { SWIM, COIL, LUNGE }
var state: State = State.SWIM
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.SWIM:
            velocity = Vector2(-move_speed * 0.8, sin(state_clock * 3.2) * 55.0)
            if state_clock >= SWIM_TIME:
                state = State.COIL
                state_clock = 0.0
        State.COIL:
            velocity = Vector2(-move_speed * 0.25, cos(state_clock * 10.0) * 22.0)
            visual.scale.x = 0.82
            if state_clock >= COIL_TIME:
                visual.scale.x = 1.0
                state = State.LUNGE
                state_clock = 0.0
        State.LUNGE:
            velocity = Vector2(-move_speed * LUNGE_SPEED, sin(state_clock * 14.0) * 18.0)
            if state_clock >= LUNGE_TIME:
                state = State.SWIM
                state_clock = 0.0
