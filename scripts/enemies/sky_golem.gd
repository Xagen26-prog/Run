extends BaseEnemy
class_name SkyGolem

const FLOAT_TIME: float = 0.8
const RISE_TIME: float = 0.5
const SLAM_TIME: float = 0.6
const RECOVER_TIME: float = 0.75

enum State { FLOAT, RISE, SLAM, RECOVER }
var state: State = State.FLOAT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.FLOAT:
            velocity = Vector2(-move_speed * 0.25, sin(state_clock * 2.0) * 30.0)
            if state_clock >= FLOAT_TIME:
                state = State.RISE
                state_clock = 0.0
        State.RISE:
            velocity = Vector2.ZERO
            velocity.y = -220.0
            if state_clock >= RISE_TIME:
                state = State.SLAM
                state_clock = 0.0
        State.SLAM:
            velocity = Vector2(-move_speed * 0.5, 360.0)
            if is_on_floor() and state_clock > SLAM_TIME:
                state = State.RECOVER
                state_clock = 0.0
        State.RECOVER:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 6.0 * delta)
            if state_clock >= RECOVER_TIME:
                state = State.FLOAT
                state_clock = 0.0
