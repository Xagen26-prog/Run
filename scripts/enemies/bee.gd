extends BaseEnemy
class_name MeadowBee

enum State { PATROL, CHARGE, RECOVER }
const FLY_HEIGHT: float = 115.0
var state: State = State.PATROL
var origin_y: float
var clock: float = 0.0

func _ready() -> void:
    super._ready()
    origin_y = global_position.y

func _move_ai(delta: float) -> void:
    clock += delta
    match state:
        State.PATROL:
            velocity = Vector2(-move_speed, sin(clock * 3.0) * 90.0)
        State.CHARGE:
            velocity = Vector2(-move_speed * 2.5, 0.0)
            if clock > 0.6:
                state = State.RECOVER
                clock = 0.0
        State.RECOVER:
            velocity = Vector2(-move_speed * 0.3, cos(clock * 4.0) * 45.0)
            if clock > 0.8:
                state = State.PATROL
                clock = 0.0
    global_position.y = origin_y + sin(clock * 2.0) * FLY_HEIGHT * 0.35
