extends BaseEnemy
class_name MagmaGolem

const RUMBLE_TIME: float = 0.75
const ERUPT_TIME: float = 0.42
const REST_TIME: float = 0.9
const ERUPT_SPEED: float = 630.0

enum State { STALK, RUMBLE, ERUPT, REST }
var state: State = State.STALK
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.STALK:
            velocity.x = direction * move_speed * 0.45
            if state_clock > 1.5:
                state = State.RUMBLE
                state_clock = 0.0
        State.RUMBLE:
            velocity.x = 0.0
            visual.rotation = sin(state_clock * 28.0) * 0.035
            if state_clock >= RUMBLE_TIME:
                visual.rotation = 0.0
                state = State.ERUPT
                velocity.y = -ERUPT_SPEED
                velocity.x = direction * move_speed * 1.1
                state_clock = 0.0
        State.ERUPT:
            velocity.x = direction * move_speed * 1.1
            if is_on_floor() and state_clock > 0.2:
                state = State.REST
                state_clock = 0.0
        State.REST:
            velocity.x = 0.0
            if state_clock >= REST_TIME:
                state = State.STALK
                state_clock = 0.0
