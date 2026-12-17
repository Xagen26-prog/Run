extends BaseEnemy
class_name SandShark

enum State { HIDE, AIM, FIRE, RELOAD }
var state: State = State.HIDE
var state_clock: float = 0.0
signal projectile_requested(origin: Vector2, direction: Vector2)

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    state_clock += delta
    match state:
        State.HIDE:
            if state_clock > 0.9:
                state = State.AIM
                state_clock = 0.0
        State.AIM:
            if state_clock > 0.6:
                state = State.FIRE
                state_clock = 0.0
        State.FIRE:
            projectile_requested.emit(global_position, Vector2(-1.0, -0.35).normalized())
            state = State.RELOAD
            state_clock = 0.0
        State.RELOAD:
            if state_clock > 1.7:
                state = State.HIDE
                state_clock = 0.0
