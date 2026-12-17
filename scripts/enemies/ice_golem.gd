extends BaseEnemy
class_name IceGolem

const GUARD_TIME: float = 0.9
const SLAM_TIME: float = 0.38
const STAGGER_TIME: float = 0.72
const SLAM_SPEED: float = 590.0

enum State { GUARD, CHARGE, SLAM, STAGGER }
var state: State = State.GUARD
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.GUARD:
            velocity.x = 0.0
            if state_clock >= GUARD_TIME:
                state = State.CHARGE
                state_clock = 0.0
        State.CHARGE:
            velocity.x = direction * move_speed * 0.55
            visual.scale.y = 0.82
            if state_clock >= SLAM_TIME:
                visual.scale.y = 1.0
                velocity.y = -SLAM_SPEED
                state = State.SLAM
                state_clock = 0.0
        State.SLAM:
            velocity.x = direction * move_speed * 1.25
            if is_on_floor() and state_clock > 0.16:
                state = State.STAGGER
                state_clock = 0.0
        State.STAGGER:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
            if state_clock >= STAGGER_TIME:
                state = State.GUARD
                state_clock = 0.0
