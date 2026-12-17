extends BaseEnemy
class_name AshPhantom

const FADE_TIME: float = 0.55
const MANIFEST_TIME: float = 0.45
const DASH_TIME: float = 0.62
const VANISH_TIME: float = 0.5

enum State { FADE, MANIFEST, DASH, VANISH }
var state: State = State.FADE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.FADE:
            velocity.x = 0.0
            visual.modulate.a = 0.28
            if state_clock >= FADE_TIME:
                state = State.MANIFEST
                state_clock = 0.0
        State.MANIFEST:
            visual.modulate.a = 1.0
            velocity.x = direction * move_speed * 0.35
            if state_clock >= MANIFEST_TIME:
                state = State.DASH
                state_clock = 0.0
        State.DASH:
            velocity.x = direction * move_speed * 2.6
            if state_clock >= DASH_TIME:
                state = State.VANISH
                state_clock = 0.0
        State.VANISH:
            velocity.x = 0.0
            visual.modulate.a = 0.45
            if state_clock >= VANISH_TIME:
                visual.modulate.a = 1.0
                state = State.FADE
                state_clock = 0.0
