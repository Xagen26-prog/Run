extends CharacterBody2D
class_name RunnerPlayer

signal health_changed(value: int)
signal died

const RUN_SPEED: float = 330.0
const JUMP_VELOCITY: float = -650.0
const DOUBLE_JUMP_VELOCITY: float = -590.0
const GRAVITY: float = 1500.0
const DASH_SPEED: float = 760.0
const DASH_DURATION: float = 0.18
const SLIDE_DURATION: float = 0.48
const INVULNERABLE_TIME: float = 1.5
const SWIPE_THRESHOLD: float = 55.0
const KNOCKBACK_DURATION: float = 0.22
const KNOCKBACK_SPEED: float = 260.0
const KNOCKBACK_DURATION: float = 0.22
const KNOCKBACK_SPEED: float = 260.0

@export var max_health: int = 3
@export var can_double_jump: bool = false
@export var can_dash: bool = false
@export var gravity_multiplier: float = 1.0
@export var run_speed_multiplier: float = 1.0
@export var wind_force: float = 0.0
@export var invert_controls: bool = false
@export var ice_friction: float = 1.0

@onready var visual: Polygon2D = $Visual
@onready var hitbox: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D

var health: int = 3
var jumps_used: int = 0
var invulnerable: bool = false
var dashing: bool = false
var sliding: bool = false
var dash_timer: float = 0.0
var slide_timer: float = 0.0
var touch_start: Vector2 = Vector2.ZERO
var touch_active: bool = false
var combo: int = 0
var knockback_timer: float = 0.0
var knockback_direction: float = -1.0
var shield_active: bool = false
var flash_clock: float = 0.0
var knockback_timer: float = 0.0
var knockback_direction: float = -1.0

func _ready() -> void:
    if GameManager.has_upgrade("heart"):
        max_health += 1
    health = max_health
    shield_active = GameManager.has_upgrade("shield")
    can_double_jump = GameManager.has_upgrade("double_jump")
    can_dash = GameManager.has_upgrade("dash")
    add_to_group("player")

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * gravity_multiplier * delta
    else:
        jumps_used = 0
        combo = 0
    if knockback_timer > 0.0:
        knockback_timer = maxf(knockback_timer - delta, 0.0)
        velocity.x = knockback_direction * KNOCKBACK_SPEED
    else:
        if knockback_timer > 0.0:
        knockback_timer = maxf(knockback_timer - delta, 0.0)
        velocity.x = knockback_direction * KNOCKBACK_SPEED
    else:
        velocity.x = (-RUN_SPEED if invert_controls else RUN_SPEED) * run_speed_multiplier + wind_force
    if is_on_floor() and ice_friction < 1.0 and knockback_timer <= 0.0:
        velocity.x = lerpf(velocity.x, RUN_SPEED * run_speed_multiplier + wind_force, ice_friction)
    if dashing:
        dash_timer -= delta
        velocity.x = DASH_SPEED
        if dash_timer <= 0.0:
            dashing = false
    if invulnerable:
        flash_clock += delta
        visual.modulate.a = 0.35 if int(flash_clock * 12.0) % 2 == 0 else 1.0
    if sliding:
        slide_timer -= delta
        if slide_timer <= 0.0:
            _end_slide()
    if Input.is_action_just_pressed("jump"):
        jump()
    if Input.is_action_just_pressed("slide"):
        start_slide()
    if Input.is_action_just_pressed("dash"):
        start_dash()
    var impact_velocity_y: float = velocity.y
    move_and_slide()
    _process_contacts(impact_velocity_y)
    if global_position.y > 1100.0:
        take_damage(max_health)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event
        if touch.pressed:
            touch_start = touch.position
            touch_active = true
        else:
            if touch_active and touch.position.distance_to(touch_start) < SWIPE_THRESHOLD:
                _try_jump()
            touch_active = false
    elif event is InputEventScreenDrag and touch_active:
        var drag: InputEventScreenDrag = event
        var delta: Vector2 = drag.position - touch_start
        if delta.y > SWIPE_THRESHOLD:
            start_slide()
            touch_active = false
        elif delta.x > SWIPE_THRESHOLD and not is_on_floor():
            start_dash()
            touch_active = false

func _try_jump() -> void:
    jump()

func _process_contacts(impact_velocity_y: float) -> void:
    for index: int in range(get_slide_collision_count()):
        var collision: KinematicCollision2D = get_slide_collision(index)
        var target: Object = collision.get_collider()
        if target is BaseEnemy:
            var enemy: BaseEnemy = target as BaseEnemy
            if impact_velocity_y > 0.0 and global_position.y < enemy.global_position.y:
                enemy.receive_stomp()
                stomp_bounce()
            else:
                enemy.player_hit.emit(enemy.contact_damage)
                take_damage(enemy.contact_damage)
        elif target is BaseBoss:
            var boss: BaseBoss = target as BaseBoss
            if impact_velocity_y > 0.0 and global_position.y < boss.global_position.y:
                boss.take_stomp()
                stomp_bounce()
            else:
                take_damage(1)

func jump() -> void:
    if sliding:
        _end_slide()
    if is_on_floor():
        velocity.y = JUMP_VELOCITY * sqrt(maxf(gravity_multiplier, 0.1))
        jumps_used = 1
    elif can_double_jump and jumps_used < 2:
        velocity.y = DOUBLE_JUMP_VELOCITY
        jumps_used += 1

func start_dash() -> void:
    if not can_dash or is_on_floor() or dashing:
        return
    dashing = true
    dash_timer = DASH_DURATION

func start_slide() -> void:
    if sliding or not is_on_floor():
        return
    sliding = true
    slide_timer = SLIDE_DURATION
    visual.scale.y = 0.55
    hitbox.scale.y = 0.55
    hitbox.position.y = 15.0

func _end_slide() -> void:
    sliding = false
    visual.scale.y = 1.0
    hitbox.scale.y = 1.0
    hitbox.position.y = 0.0

func take_damage(amount: int) -> void:
    if invulnerable:
        return
    if shield_active:
        shield_active = false
        return
    health = maxi(health - amount, 0)
    if OS.has_feature("android"):
        Input.vibrate_handheld(90)
    camera.offset = Vector2(8.0, 0.0)
    var shake_tween: Tween = create_tween()
    shake_tween.tween_property(camera, "offset", Vector2.ZERO, 0.18)
    health_changed.emit(health)
    GameManager.damage_player(amount)
    knockback_direction = -1.0
    knockback_timer = KNOCKBACK_DURATION
    velocity.y = -320.0
    invulnerable = true
    var timer: SceneTreeTimer = get_tree().create_timer(INVULNERABLE_TIME)
    timer.timeout.connect(_clear_invulnerability)
    if health <= 0:
        died.emit()

func _clear_invulnerability() -> void:
    invulnerable = false
    visual.modulate = Color.WHITE
    flash_clock = 0.0

func stomp_bounce() -> void:
    velocity.y = JUMP_VELOCITY * 0.72
    combo += 1
    var combo_limit: int = 12 if GameManager.has_upgrade("combo") else 8
    GameManager.add_score(100 * mini(combo, combo_limit))
