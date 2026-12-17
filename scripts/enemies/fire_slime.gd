extends BaseEnemy
class_name FireSlime

const IDLE_TIME: float = 0.6
const FLARE_TIME: float = 0.35
const HOP_SPEED: float = 440.0
const COOL_TIME: float = 0.8

enum State { IDLE, FLARE, HOP, COOL }
var state: State = State.IDLE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.IDLE:
            velocity.x = direction * move_speed * 0.3
            if state_clock >= IDLE_TIME:
                state = State.FLARE
                state_clock = 0.0
        State.FLARE:
            velocity.x = 0.0
            visual.scale = Vector2(1.25, 0.8)
            if state_clock >= FLARE_TIME:
                visual.scale = Vector2.ONE
                velocity.y = -HOP_SPEED
                velocity.x = direction * move_speed * 1.4
                state = State.HOP
                state_clock = 0.0
        State.HOP:
            velocity.x = direction * move_speed * 1.4
            if is_on_floor() and state_clock > 0.15:
                state = State.COOL
                state_clock = 0.0
        State.COOL:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 6.0 * delta)
            if state_clock >= COOL_TIME:
                state = State.IDLE
                state_clock = 0.0
