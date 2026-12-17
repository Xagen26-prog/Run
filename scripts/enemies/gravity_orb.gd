extends BaseEnemy
class_name GravityOrb

const ORBIT_TIME: float = 0.85
const ATTRACT_TIME: float = 0.5
const REPEL_TIME: float = 0.6

enum State { ORBIT, ATTRACT, REPEL }
var state: State = State.ORBIT
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.ORBIT:
            velocity = Vector2(-move_speed * 0.3, sin(state_clock * 5.0) * 90.0)
            visual.rotation += delta * 2.0
            if state_clock >= ORBIT_TIME:
                state = State.ATTRACT
                state_clock = 0.0
        State.ATTRACT:
            velocity = Vector2(-move_speed * 0.1, -160.0)
            visual.scale = Vector2.ONE * 0.78
            if state_clock >= ATTRACT_TIME:
                state = State.REPEL
                state_clock = 0.0
        State.REPEL:
            velocity = Vector2(-move_speed * 1.8, 190.0)
            visual.scale = Vector2.ONE * 1.2
            if state_clock >= REPEL_TIME:
                visual.scale = Vector2.ONE
                state = State.ORBIT
                state_clock = 0.0
