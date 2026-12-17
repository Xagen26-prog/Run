extends BaseEnemy
class_name LaserDrone

const AIM_TIME: float = 0.72
const SWEEP_TIME: float = 0.7
const COOL_TIME: float = 1.05

enum State { AIM, SWEEP, COOL }
var state: State = State.AIM
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.AIM:
            velocity = Vector2(-move_speed * 0.2, 0.0)
            visual.rotation = sin(state_clock * 8.0) * 0.12
            if state_clock >= AIM_TIME:
                state = State.SWEEP
                state_clock = 0.0
        State.SWEEP:
            visual.rotation = sin(state_clock * 13.0) * 0.42
            velocity = Vector2(-move_speed * 1.6, cos(state_clock * 9.0) * 22.0)
            if state_clock >= SWEEP_TIME:
                visual.rotation = 0.0
                state = State.COOL
                state_clock = 0.0
        State.COOL:
            velocity = Vector2(-move_speed * 0.35, 0.0)
            if state_clock >= COOL_TIME:
                state = State.AIM
                state_clock = 0.0
