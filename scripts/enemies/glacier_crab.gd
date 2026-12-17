extends BaseEnemy
class_name GlacierCrab

const SHELL_TIME: float = 0.8
const BURST_TIME: float = 0.65
const SHELL_SPEED: float = 2.2

enum State { SCUTTLE, SHELL, BURST }
var state: State = State.SCUTTLE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    state_clock += delta
    match state:
        State.SCUTTLE:
            velocity.x = direction * move_speed * 0.65
            visual.rotation = sin(state_clock * 5.0) * 0.08
            if state_clock > 1.4:
                state = State.SHELL
                state_clock = 0.0
        State.SHELL:
            velocity.x = 0.0
            visual.scale = Vector2(0.78, 0.78)
            if state_clock >= SHELL_TIME:
                visual.scale = Vector2.ONE
                state = State.BURST
                state_clock = 0.0
        State.BURST:
            velocity.x = direction * move_speed * SHELL_SPEED
            if state_clock >= BURST_TIME:
                state = State.SCUTTLE
                state_clock = 0.0
