extends BaseEnemy
class_name TrapMimic

const DORMANT_TIME: float = 1.25
const TREMOR_TIME: float = 0.5
const SNAP_TIME: float = 0.32
const RESET_TIME: float = 0.95

enum State { DORMANT, TREMOR, SNAP, RESET }
var state: State = State.DORMANT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.DORMANT:
            velocity.x = 0.0
            if state_clock >= DORMANT_TIME:
                state = State.TREMOR
                state_clock = 0.0
        State.TREMOR:
            velocity.x = 0.0
            visual.position.x = sin(state_clock * 35.0) * 3.0
            if state_clock >= TREMOR_TIME:
                visual.position.x = 0.0
                state = State.SNAP
                state_clock = 0.0
        State.SNAP:
            velocity.x = direction * move_speed * 2.4
            if state_clock >= SNAP_TIME:
                state = State.RESET
                state_clock = 0.0
        State.RESET:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 9.0 * delta)
            if state_clock >= RESET_TIME:
                state = State.DORMANT
                state_clock = 0.0
