extends BaseEnemy
class_name AsteroidCrab

const TUMBLE_TIME: float = 0.9
const BRAKE_TIME: float = 0.42
const CHARGE_TIME: float = 0.68
const RECOVER_TIME: float = 0.7

enum State { TUMBLE, BRAKE, CHARGE, RECOVER }
var state: State = State.TUMBLE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.TUMBLE:
            velocity.x = direction * move_speed * 1.15
            visual.rotation += delta * 4.5
            if state_clock >= TUMBLE_TIME:
                state = State.BRAKE
                state_clock = 0.0
        State.BRAKE:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 9.0 * delta)
            visual.rotation = move_toward(visual.rotation, 0.0, delta * 5.0)
            if state_clock >= BRAKE_TIME:
                state = State.CHARGE
                state_clock = 0.0
        State.CHARGE:
            velocity.x = direction * move_speed * 2.5
            if state_clock >= CHARGE_TIME:
                state = State.RECOVER
                state_clock = 0.0
        State.RECOVER:
            velocity.x = direction * move_speed * 0.35
            if state_clock >= RECOVER_TIME:
                state = State.TUMBLE
                state_clock = 0.0
