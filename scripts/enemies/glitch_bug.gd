extends BaseEnemy
class_name GlitchBug

const FLICKER_TIME: float = 0.45
const TELEPORT_TIME: float = 0.35
const DASH_TIME: float = 0.5
const PAUSE_TIME: float = 0.55

enum State { FLICKER, TELEPORT, DASH, PAUSE }
var state: State = State.FLICKER
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.FLICKER:
            velocity.x = -move_speed * 0.3
            visual.modulate.a = 0.25 if int(state_clock * 18.0) % 2 == 0 else 1.0
            if state_clock >= FLICKER_TIME:
                state = State.TELEPORT
                state_clock = 0.0
        State.TELEPORT:
            velocity = Vector2.ZERO
            global_position.x -= 90.0
            global_position.y -= 35.0
            visual.modulate.a = 1.0
            state = State.DASH
            state_clock = 0.0
        State.DASH:
            velocity.x = -move_speed * 2.8
            if state_clock >= DASH_TIME:
                state = State.PAUSE
                state_clock = 0.0
        State.PAUSE:
            velocity.x = 0.0
            if state_clock >= PAUSE_TIME:
                state = State.FLICKER
                state_clock = 0.0
