extends BaseEnemy
class_name MeadowPlant

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

enum State { HIDDEN, AIM, FIRE, COOLDOWN }
signal seed_fired(origin: Vector2, target: Vector2)
var state: State = State.HIDDEN
var timer: float = 0.0
var aim_line: Line2D

func _ready() -> void:
    super._ready()
    seed_fired.connect(_spawn_seed)
    aim_line = Line2D.new()
    aim_line.name = "AimTelegraph"
    aim_line.width = 3.0
    aim_line.default_color = Color(1.0, 0.78, 0.34, 0.82)
    aim_line.z_index = 5
    aim_line.visible = false
    add_child(aim_line)

func _spawn_seed(origin: Vector2, target: Vector2) -> void:
    var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = origin
    projectile.direction = (target - origin).normalized()
    var projectile_visual: Polygon2D = projectile.get_node_or_null("Visual") as Polygon2D
    if projectile_visual != null:
        projectile_visual.color = Color(1.0, 0.72, 0.28, 1.0)

func _move_ai(delta: float) -> void:
    velocity.x = 0.0
    timer += delta
    var target: RunnerPlayer = get_tree().get_first_node_in_group("player") as RunnerPlayer
    match state:
        State.HIDDEN:
            aim_line.visible = false
            if timer > 0.8:
                state = State.AIM
                timer = 0.0
        State.AIM:
            if target != null and is_instance_valid(target):
                aim_line.points = PackedVector2Array([Vector2(0.0, -12.0), to_local(target.global_position)])
                aim_line.visible = true
            else:
                aim_line.visible = false
            if timer > 0.65:
                state = State.FIRE
                timer = 0.0
        State.FIRE:
            aim_line.visible = false
            if target != null and is_instance_valid(target):
                seed_fired.emit(global_position + Vector2(0.0, -8.0), target.global_position)
            state = State.COOLDOWN
            timer = 0.0
        State.COOLDOWN:
            aim_line.visible = false
            if timer > 1.6:
                state = State.HIDDEN
                timer = 0.0
