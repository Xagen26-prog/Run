extends BaseEnemy
class_name IronSentinel

const SCAN_TIME: float = 0.85
const MARCH_TIME: float = 1.15
const STOMP_TIME: float = 0.4
const COOL_TIME: float = 0.8

enum State { SCAN, MARCH, STOMP, COOL }
var state: State = State.SCAN
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.SCAN:
            velocity.x = 0.0
            visual.rotation = sin(state_clock * 7.0) * 0.12
            if state_clock >= SCAN_TIME:
                visual.rotation = 0.0
                state = State.MARCH
                state_clock = 0.0
        State.MARCH:
            velocity.x = direction * move_speed * 0.95
            if state_clock >= MARCH_TIME:
                state = State.STOMP
                velocity.y = -460.0
                state_clock = 0.0
        State.STOMP:
            velocity.x = direction * move_speed * 1.25
            if is_on_floor() and state_clock > STOMP_TIME:
                state = State.COOL
                state_clock = 0.0
        State.COOL:
            velocity.x = 0.0
            if state_clock >= COOL_TIME:
                state = State.SCAN
                state_clock = 0.0
