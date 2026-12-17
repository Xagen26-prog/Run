extends BaseEnemy
class_name FrostTurret

const AIM_TIME: float = 0.7
const BURST_TIME: float = 0.3
const RELOAD_TIME: float = 1.45
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

enum State { AIM, BURST, COOL }
var state: State = State.AIM
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    state_clock += delta
    match state:
        State.AIM:
            visual.rotation = sin(state_clock * 8.0) * 0.04
            if state_clock >= AIM_TIME:
                state = State.BURST
                state_clock = 0.0
        State.BURST:
            if state_clock < BURST_TIME:
                _fire_shard()
            state = State.COOL
            state_clock = 0.0
        State.COOL:
            if state_clock >= RELOAD_TIME:
                state = State.AIM
                state_clock = 0.0

func _fire_shard() -> void:
    var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = global_position
    projectile.direction = Vector2.LEFT.rotated(-0.12).normalized()
    projectile.speed *= 0.8
