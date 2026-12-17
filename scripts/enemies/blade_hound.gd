extends BaseEnemy
class_name BladeHound

const TRACK_TIME: float = 0.9
const WINDUP_TIME: float = 0.48
const DASH_TIME: float = 0.58
const DASH_MULTIPLIER: float = 3.2

enum State { TRACK, WINDUP, DASH, SKID }
var state: State = State.TRACK
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.TRACK:
            velocity.x = direction * move_speed * 0.55
            if state_clock >= TRACK_TIME:
                state = State.WINDUP
                state_clock = 0.0
        State.WINDUP:
            velocity.x = 0.0
            visual.scale.x = 1.18
            if state_clock >= WINDUP_TIME:
                visual.scale.x = 1.0
                state = State.DASH
                state_clock = 0.0
        State.DASH:
            velocity.x = direction * move_speed * DASH_MULTIPLIER
            if state_clock >= DASH_TIME:
                state = State.SKID
                state_clock = 0.0
        State.SKID:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
            if state_clock > 0.72:
                state = State.TRACK
                state_clock = 0.0
