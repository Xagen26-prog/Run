extends BaseEnemy
class_name FrostWolf

const TRACK_TIME: float = 1.15
const CROUCH_TIME: float = 0.42
const RECOVER_TIME: float = 0.7
const LEAP_SPEED: float = 520.0

enum State { TRACK, CROUCH, LEAP, RECOVER }
var state: State = State.TRACK
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.TRACK:
            velocity.x = direction * move_speed
            if state_clock >= TRACK_TIME:
                state = State.CROUCH
                state_clock = 0.0
        State.CROUCH:
            velocity.x = 0.0
            visual.scale.y = 0.72
            if state_clock >= CROUCH_TIME:
                visual.scale.y = 1.0
                state = State.LEAP
                velocity.y = -LEAP_SPEED
                velocity.x = direction * move_speed * 1.8
                state_clock = 0.0
        State.LEAP:
            velocity.x = direction * move_speed * 1.8
            if is_on_floor() and state_clock > 0.18:
                state = State.RECOVER
                state_clock = 0.0
        State.RECOVER:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 7.0 * delta)
            if state_clock >= RECOVER_TIME:
                state = State.TRACK
                state_clock = 0.0
