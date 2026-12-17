extends BaseEnemy
class_name VirusDrone

const SCAN_TIME: float = 0.72
const LOCK_TIME: float = 0.45
const BURST_TIME: float = 0.62
const RELOAD_TIME: float = 0.8

enum State { SCAN, LOCK, BURST, RELOAD }
var state: State = State.SCAN
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.SCAN:
            velocity = Vector2(-move_speed * 0.35, sin(state_clock * 4.0) * 40.0)
            visual.rotation = sin(state_clock * 11.0) * 0.08
            if state_clock >= SCAN_TIME:
                state = State.LOCK
                state_clock = 0.0
        State.LOCK:
            velocity = Vector2.ZERO
            visual.modulate = Color(1.0, 0.45, 0.55, 1.0)
            if state_clock >= LOCK_TIME:
                state = State.BURST
                state_clock = 0.0
        State.BURST:
            visual.modulate = Color.WHITE
            velocity = Vector2(-move_speed * 2.3, cos(state_clock * 12.0) * 30.0)
            if state_clock >= BURST_TIME:
                state = State.RELOAD
                state_clock = 0.0
        State.RELOAD:
            velocity.x = -move_speed * 0.2
            if state_clock >= RELOAD_TIME:
                state = State.SCAN
                state_clock = 0.0
