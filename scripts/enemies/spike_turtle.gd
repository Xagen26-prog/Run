extends BaseEnemy
class_name SpikeTurtle

enum State { ARMORED, RETREAT, ADVANCE }
var state: State = State.ARMORED
var timer: float = 0.0

func _move_ai(delta: float) -> void:
    timer += delta
    match state:
        State.ARMORED:
            velocity.x = 0.0
            if timer > 1.8:
                state = State.RETREAT
                timer = 0.0
        State.RETREAT:
            velocity.x = -direction * move_speed * 0.7
            if timer > 0.7:
                state = State.ADVANCE
                timer = 0.0
        State.ADVANCE:
            velocity.x = direction * move_speed * 1.8
            if timer > 0.9:
                state = State.ARMORED
                timer = 0.0

func receive_stomp() -> void:
    if state != State.ARMORED:
        defeat()
