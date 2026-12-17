extends BaseEnemy
class_name SpaceJelly

const DRIFT_TIME: float = 1.05
const PULSE_TIME: float = 0.48
const GRAVITY_TIME: float = 0.72

enum State { DRIFT, PULSE, GRAVITY }
var state: State = State.DRIFT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.DRIFT:
            velocity = Vector2(-move_speed * 0.4, sin(state_clock * 2.4) * 65.0)
            if state_clock >= DRIFT_TIME:
                state = State.PULSE
                state_clock = 0.0
        State.PULSE:
            velocity = Vector2(-move_speed * 0.6, cos(state_clock * 13.0) * 35.0)
            visual.scale = Vector2.ONE * (1.0 + sin(state_clock * 20.0) * 0.12)
            if state_clock >= PULSE_TIME:
                visual.scale = Vector2.ONE
                state = State.GRAVITY
                state_clock = 0.0
        State.GRAVITY:
            velocity = Vector2(-move_speed * 1.25, -sin(state_clock * 7.0) * 115.0)
            if state_clock >= GRAVITY_TIME:
                state = State.DRIFT
                state_clock = 0.0
