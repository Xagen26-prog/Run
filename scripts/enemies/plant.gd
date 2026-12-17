extends BaseEnemy
class_name MeadowPlant

enum State { HIDDEN, AIM, FIRE, COOLDOWN }
signal seed_fired(origin: Vector2, target: Vector2)
var state: State = State.HIDDEN
var timer: float = 0.0

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    timer += delta
    match state:
        State.HIDDEN:
            if timer > 0.8:
                state = State.AIM
                timer = 0.0
        State.AIM:
            if timer > 0.65:
                state = State.FIRE
                timer = 0.0
        State.FIRE:
            seed_fired.emit(global_position, global_position + Vector2(-260.0, -100.0))
            state = State.COOLDOWN
            timer = 0.0
        State.COOLDOWN:
            if timer > 1.6:
                state = State.HIDDEN
                timer = 0.0
