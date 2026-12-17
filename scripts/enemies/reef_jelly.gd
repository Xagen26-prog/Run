extends BaseEnemy
class_name ReefJelly

const PULSE_TIME: float = 0.55
const DRIFT_TIME: float = 1.1
const ZAP_TIME: float = 0.38

enum State { PULSE, DRIFT, ZAP }
var state: State = State.PULSE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.PULSE:
            velocity = Vector2(-move_speed * 0.35, sin(state_clock * 5.0) * 35.0)
            visual.scale = Vector2.ONE * (1.0 + sin(state_clock * 18.0) * 0.1)
            if state_clock >= PULSE_TIME:
                state = State.DRIFT
                state_clock = 0.0
        State.DRIFT:
            visual.scale = Vector2.ONE
            velocity = Vector2(-move_speed * 0.75, cos(state_clock * 2.8) * 72.0)
            if state_clock >= DRIFT_TIME:
                state = State.ZAP
                state_clock = 0.0
        State.ZAP:
            velocity = Vector2(-move_speed * 1.5, 0.0)
            visual.modulate = Color(0.65, 1.0, 1.0, 1.0)
            if state_clock >= ZAP_TIME:
                visual.modulate = Color.WHITE
                state = State.PULSE
                state_clock = 0.0
