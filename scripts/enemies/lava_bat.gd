extends BaseEnemy
class_name LavaBat

const ORBIT_TIME: float = 1.0
const SWOOP_TIME: float = 0.5
const ASCEND_TIME: float = 0.7
const SWOOP_MULTIPLIER: float = 2.4

enum State { ORBIT, SWOOP, ASCEND }
var state: State = State.ORBIT
var state_clock: float = 0.0
var home_y: float = 0.0

func _ready() -> void:
    super._ready()
    home_y = global_position.y

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.ORBIT:
            velocity = Vector2(-move_speed * 0.45, sin(state_clock * 4.0) * 62.0)
            if state_clock >= ORBIT_TIME:
                state = State.SWOOP
                state_clock = 0.0
        State.SWOOP:
            velocity = Vector2(-move_speed * SWOOP_MULTIPLIER, 210.0)
            if state_clock >= SWOOP_TIME:
                state = State.ASCEND
                state_clock = 0.0
        State.ASCEND:
            velocity = Vector2(-move_speed * 0.65, -190.0)
            if state_clock >= ASCEND_TIME:
                state = State.ORBIT
                state_clock = 0.0
