extends BaseEnemy
class_name InkTurret

const HIDE_TIME: float = 0.75
const AIM_TIME: float = 0.62
const RELOAD_TIME: float = 1.5
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

enum State { HIDE, AIM, SPIT, RELOAD }
var state: State = State.HIDE
var state_clock: float = 0.0

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    state_clock += delta
    match state:
        State.HIDE:
            visual.modulate.a = 0.5
            if state_clock >= HIDE_TIME:
                state = State.AIM
                state_clock = 0.0
        State.AIM:
            visual.modulate.a = 1.0
            visual.rotation = sin(state_clock * 7.0) * 0.08
            if state_clock >= AIM_TIME:
                visual.rotation = 0.0
                state = State.SPIT
                state_clock = 0.0
        State.SPIT:
            _fire_ink()
            state = State.RELOAD
            state_clock = 0.0
        State.RELOAD:
            if state_clock >= RELOAD_TIME:
                state = State.HIDE
                state_clock = 0.0

func _fire_ink() -> void:
    var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = global_position
    projectile.direction = Vector2.LEFT.rotated(-0.3).normalized()
    projectile.speed *= 0.72
