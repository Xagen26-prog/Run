extends BaseEnemy
class_name PixelSlime

const SPLIT_TIME: float = 0.7
const BOUNCE_TIME: float = 0.52
const REJOIN_TIME: float = 0.75
const BOUNCE_SPEED: float = 490.0

enum State { SPLIT, BOUNCE, REJOIN }
var state: State = State.SPLIT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.SPLIT:
            velocity.x = -move_speed * 0.25
            visual.scale = Vector2(1.35, 0.65)
            if state_clock >= SPLIT_TIME:
                visual.scale = Vector2.ONE
                state = State.BOUNCE
                velocity.y = -BOUNCE_SPEED
                state_clock = 0.0
        State.BOUNCE:
            velocity.x = -move_speed * 1.8
            visual.scale = Vector2(0.82, 1.2)
            if is_on_floor() and state_clock >= BOUNCE_TIME:
                visual.scale = Vector2.ONE
                state = State.REJOIN
                state_clock = 0.0
        State.REJOIN:
            velocity.x = move_toward(velocity.x, -move_speed * 0.25, move_speed * 5.0 * delta)
            if state_clock >= REJOIN_TIME:
                state = State.SPLIT
                state_clock = 0.0
