extends BaseEnemy
class_name BiomeEnemy

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

enum Pattern { POUNCER, FLYER, CHARGER, TURRET, ARMORED }

@export var pattern: Pattern = Pattern.POUNCER
@export var cycle_time: float = 1.2
@export var attack_speed: float = 2.0

var state_clock: float = 0.0
var state: int = 0
var home_y: float = 0.0
signal projectile_requested(origin: Vector2, direction: Vector2)

func _ready() -> void:
    super._ready()
    home_y = global_position.y
    projectile_requested.connect(_spawn_projectile)

func _uses_ground_patrol() -> bool:
    return pattern != Pattern.FLYER and pattern != Pattern.TURRET

func _move_ai(delta: float) -> void:
    state_clock += delta
    match pattern:
        Pattern.POUNCER:
            _pouncer_ai()
        Pattern.FLYER:
            _flyer_ai()
        Pattern.CHARGER:
            _charger_ai()
        Pattern.TURRET:
            _turret_ai()
        Pattern.ARMORED:
            _armored_ai(delta)

func _pouncer_ai() -> void:
    match state:
        0:
            velocity.x = direction * move_speed * 0.7
            if state_clock >= cycle_time:
                state = 1
                state_clock = 0.0
        1:
            velocity.x = 0.0
            if state_clock >= 0.45:
                velocity.y = -attack_speed * 250.0
                velocity.x = direction * move_speed * 1.7
                state = 2
                state_clock = 0.0
        2:
            if is_on_floor() and state_clock > 0.15:
                state = 3
                state_clock = 0.0
        3:
            velocity.x = 0.0
            if state_clock >= 0.55:
                state = 0
                state_clock = 0.0

func _flyer_ai() -> void:
    var horizontal_direction: float = direction
    match state:
        0:
            velocity = Vector2(horizontal_direction * move_speed * 0.65, sin(state_clock * 3.0) * 70.0)
            if state_clock > cycle_time:
                state = 1
                state_clock = 0.0
        1:
            velocity = Vector2(horizontal_direction * move_speed * attack_speed, 170.0)
            if state_clock > 0.5:
                state = 2
                state_clock = 0.0
        2:
            velocity = Vector2(horizontal_direction * move_speed * 0.4, -150.0)
            if state_clock > 0.65:
                state = 0
                state_clock = 0.0

func _charger_ai() -> void:
    match state:
        0:
            velocity.x = direction * move_speed * 0.4
            if state_clock > cycle_time:
                state = 1
                state_clock = 0.0
        1:
            velocity.x = 0.0
            if state_clock > 0.5:
                state = 2
                state_clock = 0.0
        2:
            velocity.x = direction * move_speed * attack_speed
            if state_clock > 0.75:
                state = 3
                state_clock = 0.0
        3:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 6.0 * get_physics_process_delta_time())
            if state_clock > 0.6:
                state = 0
                state_clock = 0.0

func _turret_ai() -> void:
    velocity.x = 0.0
    match state:
        0:
            if state_clock > cycle_time:
                state = 1
                state_clock = 0.0
        1:
            if state_clock > 0.5:
                var shot_direction: Vector2 = _direction_to_player()
                projectile_requested.emit(global_position, shot_direction.rotated(-0.16))
                projectile_requested.emit(global_position, shot_direction)
                projectile_requested.emit(global_position, shot_direction.rotated(0.16))
                state = 2
                state_clock = 0.0
        2:
            if state_clock > 1.5:
                state = 0
                state_clock = 0.0

func _direction_to_player() -> Vector2:
    var players: Array[Node] = get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return Vector2(direction, 0.0)
    var target: Node2D = players[0] as Node2D
    if target == null:
        return Vector2(direction, 0.0)
    var offset: Vector2 = target.global_position - global_position
    if absf(offset.x) > 4.0:
        direction = signf(offset.x)
    return offset.normalized()

func _spawn_projectile(origin: Vector2, shot_direction: Vector2) -> void:
    var projectile: EnemyProjectile = PROJECTILE_SCENE.instantiate() as EnemyProjectile
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = origin
    projectile.direction = shot_direction.normalized()

func _armored_ai(delta: float) -> void:
    match state:
        0:
            velocity.x = 0.0
            if state_clock > cycle_time:
                state = 1
                state_clock = 0.0
        1:
            velocity.x = -direction * move_speed
            if state_clock > 0.7:
                state = 2
                state_clock = 0.0
        2:
            velocity.x = direction * move_speed * attack_speed
            if state_clock > 0.8:
                state = 0
                state_clock = 0.0

func receive_stomp() -> void:
    if pattern == Pattern.ARMORED and state == 0:
        return
    defeat()
