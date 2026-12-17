extends BaseEnemy
class_name SandScorpion

enum State { PATROL, WINDUP, POUNCE, RECOVER }
var state: State = State.PATROL
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.PATROL:
            velocity.x = direction * move_speed * 0.7
            if state_clock > 1.1:
                state = State.WINDUP
                state_clock = 0.0
        State.WINDUP:
            velocity.x = 0.0
            if state_clock > 0.45:
                state = State.POUNCE
                velocity.y = -500.0
                velocity.x = direction * move_speed * 1.8
                state_clock = 0.0
        State.POUNCE:
            velocity.x = direction * move_speed * 1.8
            if is_on_floor() and state_clock > 0.2:
                state = State.RECOVER
                state_clock = 0.0
        State.RECOVER:
            velocity.x = 0.0
            if state_clock > 0.65:
                state = State.PATROL
                state_clock = 0.0
