extends BaseEnemy
class_name StalactiteBug

enum State { GUARD, RETREAT, SWEEP }
var state: State = State.GUARD
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.GUARD:
            velocity.x = 0.0
            if state_clock > 1.3:
                state = State.RETREAT
                state_clock = 0.0
        State.RETREAT:
            velocity.x = -direction * move_speed * 0.9
            if state_clock > 0.8:
                state = State.SWEEP
                state_clock = 0.0
        State.SWEEP:
            velocity.x = direction * move_speed * 2.2
            if state_clock > 1.0:
                state = State.GUARD
                state_clock = 0.0
