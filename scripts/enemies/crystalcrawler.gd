extends BaseEnemy
class_name CrystalCrawler

enum State { HOVER, DIVE, CLIMB }
var state: State = State.HOVER
var state_clock: float = 0.0
var home_y: float

func _ready() -> void:
    super._ready()
    home_y = global_position.y

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.HOVER:
            velocity = Vector2(-move_speed * 0.8, sin(state_clock * 3.2) * 55.0)
            if state_clock > 1.8:
                state = State.DIVE
                state_clock = 0.0
        State.DIVE:
            velocity = Vector2(-move_speed * 1.7, 180.0)
            if state_clock > 0.55:
                state = State.CLIMB
                state_clock = 0.0
        State.CLIMB:
            velocity = Vector2(-move_speed * 0.55, -130.0)
            if state_clock > 0.65:
                state = State.HOVER
                state_clock = 0.0
