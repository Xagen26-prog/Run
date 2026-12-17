extends BaseEnemy
class_name SnowOwl

const GLIDE_TIME: float = 1.2
const DIVE_TIME: float = 0.58
const CLIMB_TIME: float = 0.82
const DIVE_SPEED: float = 2.1

enum State { GLIDE, DIVE, CLIMB }
var state: State = State.GLIDE
var state_clock: float = 0.0
var home_y: float = 0.0

func _ready() -> void:
    super._ready()
    home_y = global_position.y

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.GLIDE:
            velocity = Vector2(-move_speed * 0.55, sin(state_clock * 2.4) * 48.0)
            if state_clock >= GLIDE_TIME:
                state = State.DIVE
                state_clock = 0.0
        State.DIVE:
            velocity = Vector2(-move_speed * DIVE_SPEED, 190.0)
            if state_clock >= DIVE_TIME:
                state = State.CLIMB
                state_clock = 0.0
        State.CLIMB:
            velocity = Vector2(-move_speed * 0.4, -170.0)
            if state_clock >= CLIMB_TIME:
                state = State.GLIDE
                state_clock = 0.0
