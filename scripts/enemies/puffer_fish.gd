extends BaseEnemy
class_name PufferFish

const DEFLATE_TIME: float = 0.7
const INFLATE_TIME: float = 0.65
const BURST_TIME: float = 0.55
const RECOVER_TIME: float = 0.8

enum State { DEFLATE, INFLATE, BURST, RECOVER }
var state: State = State.DEFLATE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.DEFLATE:
            velocity.x = -move_speed * 0.35
            visual.scale = Vector2(0.7, 0.7)
            if state_clock >= DEFLATE_TIME:
                state = State.INFLATE
                state_clock = 0.0
        State.INFLATE:
            velocity.x = 0.0
            visual.scale = Vector2.ONE * (0.7 + 0.45 * minf(state_clock / INFLATE_TIME, 1.0))
            if state_clock >= INFLATE_TIME:
                state = State.BURST
                state_clock = 0.0
        State.BURST:
            visual.scale = Vector2(1.25, 1.25)
            velocity.x = -move_speed * 2.0
            if state_clock >= BURST_TIME:
                state = State.RECOVER
                state_clock = 0.0
        State.RECOVER:
            visual.scale = Vector2.ONE
            velocity.x = move_toward(velocity.x, -move_speed * 0.35, move_speed * 5.0 * delta)
            if state_clock >= RECOVER_TIME:
                state = State.DEFLATE
                state_clock = 0.0
