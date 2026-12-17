extends BaseEnemy
class_name CoralCrawler

const CRAWL_TIME: float = 1.4
const CLING_TIME: float = 0.72
const DROP_TIME: float = 0.5

enum State { CRAWL, CLING, DROP }
var state: State = State.CRAWL
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.CRAWL:
            velocity.x = direction * move_speed * 0.9
            if state_clock >= CRAWL_TIME:
                state = State.CLING
                state_clock = 0.0
        State.CLING:
            velocity = Vector2.ZERO
            visual.rotation = -0.18
            if state_clock >= CLING_TIME:
                visual.rotation = 0.0
                state = State.DROP
                velocity.y = -360.0
                state_clock = 0.0
        State.DROP:
            velocity.x = -direction * move_speed * 1.4
            if is_on_floor() and state_clock >= DROP_TIME:
                state = State.CRAWL
                state_clock = 0.0
