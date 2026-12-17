extends BaseEnemy
class_name StormHawk

const CIRCLE_TIME: float = 0.95
const TELEGRAPH_TIME: float = 0.42
const SWOOP_TIME: float = 0.52
const RISE_TIME: float = 0.65

enum State { CIRCLE, TELEGRAPH, SWOOP, RISE }
var state: State = State.CIRCLE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.CIRCLE:
            velocity = Vector2(-move_speed * 0.55, sin(state_clock * 3.0) * 45.0)
            if state_clock >= CIRCLE_TIME:
                state = State.TELEGRAPH
                state_clock = 0.0
        State.TELEGRAPH:
            velocity = Vector2.ZERO
            visual.rotation = -0.22
            if state_clock >= TELEGRAPH_TIME:
                visual.rotation = 0.0
                state = State.SWOOP
                state_clock = 0.0
        State.SWOOP:
            velocity = Vector2(-move_speed * 2.6, 220.0)
            if state_clock >= SWOOP_TIME:
                state = State.RISE
                state_clock = 0.0
        State.RISE:
            velocity = Vector2(-move_speed * 0.5, -200.0)
            if state_clock >= RISE_TIME:
                state = State.CIRCLE
                state_clock = 0.0
