extends BaseEnemy
class_name GustTurret

const CHARGE_TIME: float = 0.9
const BLAST_TIME: float = 0.35
const COOL_TIME: float = 1.4

enum State { CHARGE, BLAST, COOL }
var state: State = State.CHARGE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    state_clock += delta
    match state:
        State.CHARGE:
            visual.scale = Vector2(1.0, 1.0 + sin(state_clock * 15.0) * 0.08)
            if state_clock >= CHARGE_TIME:
                state = State.BLAST
                state_clock = 0.0
        State.BLAST:
            visual.scale = Vector2(1.25, 0.75)
            if state_clock >= BLAST_TIME:
                visual.scale = Vector2.ONE
                state = State.COOL
                state_clock = 0.0
        State.COOL:
            if state_clock >= COOL_TIME:
                state = State.CHARGE
                state_clock = 0.0
