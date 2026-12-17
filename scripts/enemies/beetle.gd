extends BaseEnemy
class_name MeadowBeetle

enum State { WALK, SHELL }
var state: State = State.WALK
var shell_time: float = 0.0

func _move_ai(delta: float) -> void:
    match state:
        State.WALK:
            velocity.x = direction * move_speed * 1.25
        State.SHELL:
            shell_time += delta
            velocity.x = direction * move_speed * 2.0
            if shell_time > 1.4:
                state = State.WALK
                shell_time = 0.0

func receive_hit(damage: int) -> void:
    if state == State.WALK:
        state = State.SHELL
        shell_time = 0.0
    else:
        super.receive_hit(damage)
