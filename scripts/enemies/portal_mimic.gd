extends BaseEnemy
class_name PortalMimic

const HIDE_TIME: float = 1.0
const PORTAL_TIME: float = 0.35
const AMBUSH_TIME: float = 0.55
const RESET_TIME: float = 0.7

enum State { HIDE, PORTAL, AMBUSH, RESET }
var state: State = State.HIDE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.HIDE:
            velocity.x = 0.0
            visual.modulate.a = 0.4
            if state_clock >= HIDE_TIME:
                state = State.PORTAL
                state_clock = 0.0
        State.PORTAL:
            velocity = Vector2.ZERO
            global_position.x -= 115.0
            visual.rotation = PI
            if state_clock >= PORTAL_TIME:
                visual.rotation = 0.0
                visual.modulate.a = 1.0
                state = State.AMBUSH
                state_clock = 0.0
        State.AMBUSH:
            velocity.x = -move_speed * 2.4
            if state_clock >= AMBUSH_TIME:
                state = State.RESET
                state_clock = 0.0
        State.RESET:
            velocity.x = 0.0
            if state_clock >= RESET_TIME:
                state = State.HIDE
                state_clock = 0.0
