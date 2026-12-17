extends BaseEnemy
class_name CloudRay

const GLIDE_TIME: float = 1.25
const LOOP_TIME: float = 0.62
const DIVE_TIME: float = 0.55

enum State { GLIDE, LOOP, DIVE }
var state: State = State.GLIDE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.GLIDE:
            velocity = Vector2(-move_speed * 0.6, sin(state_clock * 2.2) * 52.0)
            if state_clock >= GLIDE_TIME:
                state = State.LOOP
                state_clock = 0.0
        State.LOOP:
            velocity = Vector2(-move_speed * 0.3, cos(state_clock * 9.0) * 130.0)
            visual.rotation = sin(state_clock * 8.0) * 0.18
            if state_clock >= LOOP_TIME:
                visual.rotation = 0.0
                state = State.DIVE
                state_clock = 0.0
        State.DIVE:
            velocity = Vector2(-move_speed * 1.9, 170.0)
            if state_clock >= DIVE_TIME:
                state = State.GLIDE
                state_clock = 0.0
