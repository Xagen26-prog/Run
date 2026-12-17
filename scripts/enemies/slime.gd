extends BaseEnemy
class_name MeadowSlime

enum State { IDLE, HOP, LAND }
const HOP_VELOCITY: float = -390.0
const HOP_INTERVAL: float = 1.15
var state: State = State.IDLE
var state_time: float = 0.0

func _move_ai(delta: float) -> void:
    state_time += delta
    match state:
        State.IDLE:
            velocity.x = 0.0
            if state_time >= HOP_INTERVAL:
                state = State.HOP
                state_time = 0.0
                velocity.y = HOP_VELOCITY
        State.HOP:
            velocity.x = direction * move_speed * 0.65
            if is_on_floor() and state_time > 0.12:
                state = State.LAND
                state_time = 0.0
        State.LAND:
            velocity.x = 0.0
            if state_time > 0.25:
                state = State.IDLE
                state_time = 0.0
