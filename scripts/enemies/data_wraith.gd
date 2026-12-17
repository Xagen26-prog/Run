extends BaseEnemy
class_name DataWraith

const PHASE_TIME: float = 0.8
const CHASE_TIME: float = 0.65
const VANISH_TIME: float = 0.48

enum State { PHASE, CHASE, VANISH }
var state: State = State.PHASE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.PHASE:
            velocity = Vector2(-move_speed * 0.25, sin(state_clock * 6.0) * 65.0)
            visual.modulate.a = 0.35 + absf(sin(state_clock * 5.0)) * 0.45
            if state_clock >= PHASE_TIME:
                state = State.CHASE
                state_clock = 0.0
        State.CHASE:
            visual.modulate.a = 1.0
            velocity = Vector2(-move_speed * 2.0, cos(state_clock * 8.0) * 28.0)
            if state_clock >= CHASE_TIME:
                state = State.VANISH
                state_clock = 0.0
        State.VANISH:
            velocity = Vector2.ZERO
            visual.modulate.a = 0.15
            if state_clock >= VANISH_TIME:
                visual.modulate.a = 1.0
                state = State.PHASE
                state_clock = 0.0
