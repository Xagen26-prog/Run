extends BaseEnemy
class_name PeaShooter

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")
@export var firing_range: float = 620.0
@export var fire_interval: float = 2.15
var fire_timer: float = 0.8

func _move_ai(delta: float) -> void:
    velocity.x = direction * move_speed * 0.22
    fire_timer += delta
    var target: RunnerPlayer = get_tree().get_first_node_in_group("player") as RunnerPlayer
    if target == null or not is_instance_valid(target):
        return
    var to_target: Vector2 = target.global_position - global_position
    if to_target.length() <= firing_range and fire_timer >= fire_interval:
        fire_timer = 0.0
        var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
        get_tree().current_scene.add_child(projectile)
        projectile.global_position = global_position + Vector2(-18.0, -4.0)
        projectile.direction = to_target.normalized()
