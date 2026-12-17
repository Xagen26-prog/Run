extends BaseEnemy
class_name WindSprite

const ORBIT_TIME: float = 0.85
const GUST_TIME: float = 0.4
const RETREAT_TIME: float = 0.7

enum State { ORBIT, GUST, RETREAT }
var state: State = State.ORBIT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.ORBIT:
            velocity = Vector2(-move_speed * 0.45, sin(state_clock * 5.0) * 85.0)
            if state_clock >= ORBIT_TIME:
                state = State.GUST
                state_clock = 0.0
        State.GUST:
            velocity = Vector2(-move_speed * 2.5, cos(state_clock * 6.0) * 25.0)
            visual.scale = Vector2(1.3, 0.75)
            if state_clock >= GUST_TIME:
                visual.scale = Vector2.ONE
                state = State.RETREAT
                state_clock = 0.0
        State.RETREAT:
            velocity = Vector2(move_speed * 0.35, -90.0)
            if state_clock >= RETREAT_TIME:
                state = State.ORBIT
                state_clock = 0.0
