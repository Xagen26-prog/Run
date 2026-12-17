extends BaseEnemy
class_name StoneSentinel

enum State { STALK, TELEGRAPH, CHARGE, BRAKE }
var state: State = State.STALK
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.STALK:
            velocity.x = direction * move_speed * 0.45
            if state_clock > 1.4:
                state = State.TELEGRAPH
                state_clock = 0.0
        State.TELEGRAPH:
            velocity.x = 0.0
            if state_clock > 0.5:
                state = State.CHARGE
                state_clock = 0.0
        State.CHARGE:
            velocity.x = direction * move_speed * 3.0
            if state_clock > 0.7:
                state = State.BRAKE
                state_clock = 0.0
        State.BRAKE:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
            if state_clock > 0.8:
                state = State.STALK
                state_clock = 0.0
