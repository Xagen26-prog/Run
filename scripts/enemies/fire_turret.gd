extends BaseEnemy
class_name FireTurret

const PRIME_TIME: float = 0.85
const VENT_TIME: float = 1.3
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

enum State { PRIME, VOLLEY, VENT }
var state: State = State.PRIME
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    state_clock += delta
    match state:
        State.PRIME:
            visual.scale = Vector2.ONE * (1.0 + sin(state_clock * 12.0) * 0.06)
            if state_clock >= PRIME_TIME:
                state = State.VOLLEY
                state_clock = 0.0
        State.VOLLEY:
            visual.scale = Vector2.ONE
            _fire_orb(-0.22)
            _fire_orb(0.0)
            _fire_orb(0.22)
            state = State.VENT
            state_clock = 0.0
        State.VENT:
            if state_clock >= VENT_TIME:
                state = State.PRIME
                state_clock = 0.0

func _fire_orb(angle: float) -> void:
    var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = global_position
    projectile.direction = Vector2.LEFT.rotated(angle).normalized()
    projectile.speed *= 1.15
