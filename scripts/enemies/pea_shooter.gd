extends BaseEnemy
class_name PeaShooter

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")
@export var firing_range: float = 620.0
@export var fire_interval: float = 2.15
var fire_timer: float = 0.8
var aim_line: Line2D

func _ready() -> void:
    super._ready()
    aim_line = Line2D.new()
    aim_line.name = "PeaAimTelegraph"
    aim_line.width = 2.5
    aim_line.default_color = Color(0.62, 1.0, 0.56, 0.78)
    aim_line.z_index = 5
    aim_line.visible = false
    add_child(aim_line)

func _move_ai(delta: float) -> void:
    velocity.x = direction * move_speed * 0.22
    fire_timer += delta
    var target: RunnerPlayer = get_tree().get_first_node_in_group("player") as RunnerPlayer
    if target == null or not is_instance_valid(target):
        aim_line.visible = false
        return
    var origin: Vector2 = global_position + Vector2(-18.0, -4.0)
    var to_target: Vector2 = target.global_position - origin
    if to_target.length() > firing_range:
        aim_line.visible = false
        return
    if fire_timer >= fire_interval - 0.42:
        aim_line.points = PackedVector2Array([to_local(origin), to_local(target.global_position)])
        aim_line.visible = true
    if fire_timer >= fire_interval:
        fire_timer = 0.0
        aim_line.visible = false
        var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
        get_tree().current_scene.add_child(projectile)
        projectile.global_position = origin
        projectile.direction = to_target.normalized()
        var projectile_visual: Polygon2D = projectile.get_node_or_null("Visual") as Polygon2D
        if projectile_visual != null:
            projectile_visual.color = Color(0.55, 1.0, 0.42, 1.0)
