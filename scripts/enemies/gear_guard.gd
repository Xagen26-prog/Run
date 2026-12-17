extends BaseEnemy
class_name GearGuard

const PATROL_TIME: float = 1.1
const BLOCK_TIME: float = 0.65
const SPIN_TIME: float = 0.8

enum State { PATROL, BLOCK, SPIN, RESET }
var state: State = State.PATROL
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.PATROL:
            velocity.x = direction * move_speed * 0.7
            if state_clock >= PATROL_TIME:
                state = State.BLOCK
                state_clock = 0.0
        State.BLOCK:
            velocity.x = 0.0
            visual.rotation = 0.0
            if state_clock >= BLOCK_TIME:
                state = State.SPIN
                state_clock = 0.0
        State.SPIN:
            velocity.x = -direction * move_speed * 1.9
            visual.rotation += delta * 14.0
            if state_clock >= SPIN_TIME:
                visual.rotation = 0.0
                state = State.RESET
                state_clock = 0.0
        State.RESET:
            velocity.x = 0.0
            if state_clock >= 0.4:
                state = State.PATROL
                state_clock = 0.0
