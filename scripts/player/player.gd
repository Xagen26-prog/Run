extends CharacterBody2D
class_name RunnerPlayer

signal health_changed(value: int)
signal died

const RUN_SPEED: float = 330.0
const JUMP_VELOCITY: float = -700.0
const DOUBLE_JUMP_VELOCITY: float = -590.0
const GRAVITY: float = 1500.0
const DASH_SPEED: float = 760.0
const DASH_DURATION: float = 0.18
const SLIDE_DURATION: float = 0.48
const INVULNERABLE_TIME: float = 1.5
const SWIPE_THRESHOLD: float = 55.0
const KNOCKBACK_DURATION: float = 0.22
const KNOCKBACK_SPEED: float = 260.0
const SLOW_MOTION_DURATION: float = 3.0
const SLOW_MOTION_SCALE: float = 0.45
const GRAPPLE_SPEED: float = 620.0
const JUMP_BUFFER_TIME: float = 0.18
const COYOTE_TIME: float = 0.14
const TOUCH_GESTURE_GRACE: float = 0.10

@export var max_health: int = 3
@export var can_double_jump: bool = false
@export var can_dash: bool = false
@export var can_wall_jump: bool = false
@export var can_grapple: bool = false
@export var can_gravity_flip: bool = false
@export var can_slow_motion: bool = false
@export var can_mega_jump: bool = false
@export var gravity_multiplier: float = 1.0
@export var run_speed_multiplier: float = 1.0
@export var wind_force: float = 0.0
@export var invert_controls: bool = false
@export var arena_mode: bool = false
@export var ice_friction: float = 1.0
@export var arena_left_limit: float = 19050.0
@export var arena_right_limit: float = 21750.0

@onready var visual: Sprite2D = $Visual
@onready var hitbox: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D

var health: int = 3
var jumps_used: int = 0
var invulnerable: bool = false
var dashing: bool = false
var sliding: bool = false
var dash_timer: float = 0.0
var dash_charges: int = 1
var slide_timer: float = 0.0
var touch_start: Vector2 = Vector2.ZERO
var touch_active: bool = false
var touch_gesture_consumed: bool = false
var touch_jump_delay: float = 0.0
var combo: int = 0
var knockback_timer: float = 0.0
var knockback_direction: float = -1.0
var shield_active: bool = false
var flash_clock: float = 0.0
var gravity_direction: float = 1.0
var slow_motion_active: bool = false
var slow_motion_timer: float = 0.0
var animation_clock: float = 0.0
var arena_move_timer: float = 0.0
var arena_move_direction: float = 0.0
var jump_buffer_timer: float = 0.0
var coyote_timer: float = 0.0
var obstacle_hop_cooldown: float = 0.0
var run_dust_clock: float = 0.0
var dash_trail_clock: float = 0.0
var character_aura: Polygon2D
var landing_squash: float = 0.0
var was_on_floor: bool = false

func _ready() -> void:
    max_health += mini(int(GameManager.coins / 10), 5)
    if GameManager.has_upgrade("heart"):
        max_health += 1
    GameManager.extra_life_awarded.connect(_on_extra_life_awarded)
    health = max_health
    GameManager.health = health
    GameManager.health_changed.emit(health)
    shield_active = GameManager.has_upgrade("shield") or GameManager.has_upgrade("fire_shield")
    can_double_jump = GameManager.has_upgrade("double_jump")
    can_dash = GameManager.has_upgrade("dash") or GameManager.has_upgrade("air_dash") or GameManager.has_upgrade("double_dash")
    can_wall_jump = GameManager.has_upgrade("wall_jump")
    can_grapple = GameManager.has_upgrade("grapple")
    can_gravity_flip = GameManager.has_upgrade("gravity_flip")
    can_slow_motion = GameManager.has_upgrade("slow_motion")
    can_mega_jump = GameManager.has_upgrade("mega_jump")
    dash_charges = 2 if GameManager.has_upgrade("double_dash") else 1
    add_to_group("player")
    _build_character_aura()

func _build_character_aura() -> void:
    character_aura = Polygon2D.new()
    character_aura.name = "CharacterAura"
    character_aura.z_index = -1
    var points: PackedVector2Array = PackedVector2Array()
    for i: int in range(32):
        var angle: float = TAU * float(i) / 32.0
        points.append(Vector2(cos(angle) * 38.0, sin(angle) * 48.0))
    character_aura.polygon = points
    character_aura.color = Color(0.78, 0.42, 1.0, 0.42)
    add_child(character_aura)
    var inner_glow: Polygon2D = Polygon2D.new()
    inner_glow.name = "AuraCore"
    inner_glow.z_index = -1
    var inner_points: PackedVector2Array = PackedVector2Array()
    for i: int in range(24):
        var angle: float = TAU * float(i) / 24.0
        inner_points.append(Vector2(cos(angle) * 30.0, sin(angle) * 39.0))
    inner_glow.polygon = inner_points
    inner_glow.color = Color(1.0, 0.62, 0.86, 0.2)
    add_child(inner_glow)

func _exit_tree() -> void:
    if slow_motion_active:
        Engine.time_scale = 1.0

func _process(delta: float) -> void:
    animation_clock += delta
    var grounded: bool = is_on_floor()
    if grounded and not was_on_floor:
        landing_squash = 1.0
    was_on_floor = grounded
    landing_squash = move_toward(landing_squash, 0.0, delta * 4.8)
    if is_instance_valid(character_aura):
        var aura_pulse: float = 1.0 + sin(animation_clock * 4.2) * 0.055
        character_aura.scale = Vector2(aura_pulse, aura_pulse)
        character_aura.modulate.a = 0.46 + sin(animation_clock * 3.1) * 0.14
    if sliding:
        return
    if not grounded:
        visual.position.y = -2.0
        visual.rotation = lerpf(visual.rotation, -0.07 if velocity.x >= 0.0 else 0.07, minf(delta * 8.0, 1.0))
        visual.scale = visual.scale.lerp(Vector2(0.72, 0.76), minf(delta * 10.0, 1.0))
        return
    var run_wave: float = sin(animation_clock * 15.0)
    visual.position.y = -absf(run_wave) * 2.4 + landing_squash * 1.5
    visual.rotation = run_wave * 0.025
    var squash_x: float = landing_squash * 0.055
    var squash_y: float = landing_squash * 0.075
    visual.scale = Vector2(0.72 + run_wave * 0.014 + squash_x, 0.72 - run_wave * 0.014 - squash_y)

func _physics_process(delta: float) -> void:
    if slow_motion_active:
        slow_motion_timer -= delta
        if slow_motion_timer <= 0.0:
            _end_slow_motion()

    up_direction = Vector2.UP if gravity_direction > 0.0 else Vector2.DOWN
    jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
    if touch_jump_delay > 0.0:
        touch_jump_delay = maxf(touch_jump_delay - delta, 0.0)
        if touch_jump_delay <= 0.0 and touch_active and not touch_gesture_consumed:
            request_jump()
    obstacle_hop_cooldown = maxf(obstacle_hop_cooldown - delta, 0.0)
    run_dust_clock = maxf(run_dust_clock - delta, 0.0)
    dash_trail_clock = maxf(dash_trail_clock - delta, 0.0)
    if is_on_floor():
        coyote_timer = COYOTE_TIME
    else:
        coyote_timer = maxf(coyote_timer - delta, 0.0)
    if not is_on_floor():
        velocity.y += GRAVITY * gravity_multiplier * gravity_direction * delta
    else:
        jumps_used = 0
        dash_charges = 2 if GameManager.has_upgrade("double_dash") else 1
        combo = 0

    if knockback_timer > 0.0:
        knockback_timer = maxf(knockback_timer - delta, 0.0)
        velocity.x = knockback_direction * KNOCKBACK_SPEED
    elif arena_mode:
        if is_zero_approx(arena_move_direction):
            arena_move_direction = 1.0
        velocity.x = arena_move_direction * RUN_SPEED * 0.78
    else:
        var forward: float = -1.0 if invert_controls else 1.0
        velocity.x = RUN_SPEED * run_speed_multiplier * forward + wind_force

    if is_on_floor() and ice_friction < 1.0 and knockback_timer <= 0.0 and not arena_mode:
        velocity.x = lerpf(velocity.x, RUN_SPEED * run_speed_multiplier + wind_force, ice_friction)

    if dashing:
        dash_timer -= delta
        velocity.x = DASH_SPEED * (-1.0 if invert_controls else 1.0)
        if dash_trail_clock <= 0.0:
            _spawn_dash_afterimage()
            dash_trail_clock = 0.045
        if dash_timer <= 0.0:
            dashing = false

    if invulnerable:
        flash_clock += delta
        visual.modulate = Color(1.0, 1.0, 1.0, 0.35 if int(flash_clock * 12.0) % 2 == 0 else 1.0)

    if sliding:
        slide_timer -= delta
        if slide_timer <= 0.0:
            _end_slide()

    if Input.is_action_just_pressed("jump"):
        request_jump()
    if Input.is_action_just_released("jump"):
        _cut_jump()
    if jump_buffer_timer > 0.0:
        jump()
    if Input.is_action_just_pressed("slide"):
        start_slide()
    if Input.is_action_just_pressed("dash"):
        start_dash()
    if Input.is_action_just_pressed("ui_up") and not is_on_floor():
        _activate_air_ability(-1.0)

    var impact_velocity_y: float = velocity.y
    move_and_slide()
    if arena_mode:
        if global_position.x <= arena_left_limit:
            global_position.x = arena_left_limit
            arena_move_direction = 1.0
        elif global_position.x >= arena_right_limit:
            global_position.x = arena_right_limit
            arena_move_direction = -1.0
    _process_contacts(impact_velocity_y)
    if is_on_floor() and absf(velocity.x) > 90.0 and run_dust_clock <= 0.0 and not sliding:
        _spawn_run_dust()
        run_dust_clock = 0.14
    if is_on_wall() and not arena_mode and obstacle_hop_cooldown <= 0.0 and is_on_floor() and not sliding:
        velocity.y = JUMP_VELOCITY * 0.92 * gravity_direction
        obstacle_hop_cooldown = 0.55

    if global_position.y > 1100.0 or global_position.y < -420.0:
        take_damage(max_health)

func _unhandled_input(event: InputEvent) -> void:
    if GameManager.is_paused:
        return
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event
        if touch.pressed:
            touch_start = touch.position
            touch_active = not _is_touch_over_hud(touch.position)
            touch_gesture_consumed = false
            touch_jump_delay = TOUCH_GESTURE_GRACE if touch_active else 0.0
        elif touch_active:
            if not touch_gesture_consumed:
                if touch_jump_delay > 0.0:
                    request_jump()
                else:
                    _cut_jump()
            touch_active = false
            touch_gesture_consumed = false
            touch_jump_delay = 0.0
    elif event is InputEventScreenDrag and touch_active:
        var drag: InputEventScreenDrag = event
        var drag_delta: Vector2 = drag.position - touch_start
        if arena_mode and absf(drag_delta.x) > SWIPE_THRESHOLD and absf(drag_delta.x) > absf(drag_delta.y):
            arena_move_direction = signf(drag_delta.x)
            arena_move_timer = 0.32
            touch_gesture_consumed = true
            touch_jump_delay = 0.0
            jump_buffer_timer = 0.0
        elif drag_delta.y > SWIPE_THRESHOLD:
            start_slide()
            touch_gesture_consumed = true
            touch_jump_delay = 0.0
            jump_buffer_timer = 0.0
        elif drag_delta.x > SWIPE_THRESHOLD and not is_on_floor():
            start_dash()
            touch_gesture_consumed = true
            touch_jump_delay = 0.0
            jump_buffer_timer = 0.0
        elif drag_delta.y < -SWIPE_THRESHOLD and not is_on_floor():
            _activate_air_ability(drag_delta.x)
            touch_gesture_consumed = true
            touch_jump_delay = 0.0
            jump_buffer_timer = 0.0

func _is_touch_over_hud(screen_position: Vector2) -> bool:
    var huds: Array[Node] = get_tree().get_nodes_in_group("game_hud")
    for hud_node: Node in huds:
        var pause_control: Control = hud_node.get_node_or_null("Panel/Pause") as Control
        if pause_control != null and pause_control.get_global_rect().has_point(screen_position):
            return true
    return screen_position.y < 8.0

func _activate_air_ability(horizontal_delta: float) -> void:
    if can_gravity_flip and horizontal_delta < -SWIPE_THRESHOLD:
        gravity_direction *= -1.0
        velocity.y = 0.0
    elif can_grapple and absf(horizontal_delta) <= SWIPE_THRESHOLD:
        _use_grapple()
    elif can_slow_motion and horizontal_delta > SWIPE_THRESHOLD and not slow_motion_active:
        slow_motion_active = true
        slow_motion_timer = SLOW_MOTION_DURATION
        Engine.time_scale = SLOW_MOTION_SCALE

func _use_grapple() -> void:
    if not can_grapple:
        return
    var anchors: Array[Node] = get_tree().get_nodes_in_group("grapple_points")
    var nearest_anchor: Node2D = null
    var nearest_distance: float = 900.0
    for anchor_node: Node in anchors:
        var anchor: Node2D = anchor_node as Node2D
        var distance: float = global_position.distance_to(anchor.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_anchor = anchor
    if nearest_anchor != null:
        velocity = (nearest_anchor.global_position - global_position).normalized() * GRAPPLE_SPEED

func _end_slow_motion() -> void:
    slow_motion_active = false
    slow_motion_timer = 0.0
    Engine.time_scale = 1.0

func _process_contacts(impact_velocity_y: float) -> void:
    for index: int in range(get_slide_collision_count()):
        var collision: KinematicCollision2D = get_slide_collision(index)
        var target: Object = collision.get_collider()
        if target is BaseEnemy:
            var enemy: BaseEnemy = target as BaseEnemy
            var enemy_is_below: bool = global_position.y < enemy.global_position.y if gravity_direction > 0.0 else global_position.y > enemy.global_position.y
            if impact_velocity_y * gravity_direction > 0.0 and enemy_is_below:
                enemy.receive_stomp()
                stomp_bounce()
            else:
                enemy.player_hit.emit(enemy.contact_damage)
                take_damage(enemy.contact_damage, enemy.global_position)
        elif target is BaseBoss:
            var boss: BaseBoss = target as BaseBoss
            var boss_is_below: bool = global_position.y < boss.global_position.y if gravity_direction > 0.0 else global_position.y > boss.global_position.y
            var stomp_contact: bool = impact_velocity_y * gravity_direction > 0.0 and boss_is_below
            if stomp_contact:
                if boss.take_stomp():
                    stomp_bounce()
                else:
                    velocity.y = JUMP_VELOCITY * 0.35 * gravity_direction
            else:
                take_damage(1, boss.global_position)

func request_jump() -> void:
    jump_buffer_timer = JUMP_BUFFER_TIME

func _cut_jump() -> void:
    if velocity.y * gravity_direction < -180.0:
        velocity.y *= 0.52

func jump() -> void:
    if sliding:
        _end_slide()
    if is_on_floor() or coyote_timer > 0.0:
        _perform_jump(1.45 if can_mega_jump else 1.0)
    elif is_on_wall() and can_wall_jump:
        var wall_normal: Vector2 = get_wall_normal()
        _perform_jump(1.0)
        velocity.x = wall_normal.x * RUN_SPEED * 1.2
    elif can_double_jump and jumps_used < 2:
        _perform_jump(DOUBLE_JUMP_VELOCITY / JUMP_VELOCITY)

func _perform_jump(multiplier: float) -> void:
    jump_buffer_timer = 0.0
    coyote_timer = 0.0
    velocity.y = JUMP_VELOCITY * multiplier * gravity_direction
    jumps_used += 1
    AudioManager.play_sfx("jump")


func _spawn_dash_afterimage() -> void:
    if not is_instance_valid(visual) or visual.texture == null:
        return
    var afterimage: Sprite2D = Sprite2D.new()
    afterimage.name = "DashAfterimage"
    afterimage.texture = visual.texture
    afterimage.centered = visual.centered
    afterimage.offset = visual.offset
    afterimage.rotation = visual.global_rotation
    afterimage.scale = visual.global_scale
    afterimage.modulate = Color(0.34, 0.86, 1.0, 0.38)
    afterimage.z_index = visual.z_index - 1
    var effect_parent: Node = get_parent()
    if effect_parent == null:
        effect_parent = self
    effect_parent.add_child(afterimage)
    afterimage.global_position = visual.global_position
    var fade: Tween = create_tween()
    fade.tween_property(afterimage, "modulate:a", 0.0, 0.2)
    fade.parallel().tween_property(afterimage, "scale", afterimage.scale * 1.08, 0.2)
    fade.tween_callback(afterimage.queue_free)

func _spawn_run_dust() -> void:
    var dust: Polygon2D = Polygon2D.new()
    dust.name = "RunDust"
    dust.position = Vector2(-16.0, 32.0)
    dust.z_index = -1
    dust.polygon = PackedVector2Array([
        Vector2(-5.0, 0.0), Vector2(-2.0, -4.0),
        Vector2(5.0, -2.0), Vector2(7.0, 2.0),
        Vector2(1.0, 4.0), Vector2(-4.0, 3.0)
    ])
    dust.color = Color(0.78, 0.9, 0.96, 0.46)
    add_child(dust)
    var drift: Tween = create_tween()
    drift.tween_property(dust, "position", dust.position + Vector2(-18.0, -10.0), 0.28)
    drift.parallel().tween_property(dust, "modulate:a", 0.0, 0.28)
    drift.parallel().tween_property(dust, "scale", Vector2(1.7, 1.7), 0.28)
    drift.tween_callback(dust.queue_free)

func start_dash() -> void:
    if not can_dash or is_on_floor() or dashing or dash_charges <= 0:
        return
    dashing = true
    dash_timer = DASH_DURATION
    dash_trail_clock = 0.0
    dash_charges -= 1

func start_slide() -> void:
    if sliding or not is_on_floor():
        return
    sliding = true
    slide_timer = SLIDE_DURATION
    visual.scale.y = 0.36
    hitbox.scale.y = 0.55
    hitbox.position.y = 15.0

func _end_slide() -> void:
    sliding = false
    visual.scale = Vector2(0.72, 0.72)
    visual.position = Vector2.ZERO
    hitbox.scale.y = 1.0
    hitbox.position.y = 0.0

func take_damage(amount: int, source_position: Vector2 = Vector2.ZERO) -> void:
    if invulnerable:
        return
    if shield_active:
        shield_active = false
        invulnerable = true
        var shield_timer: SceneTreeTimer = get_tree().create_timer(INVULNERABLE_TIME)
        shield_timer.timeout.connect(_clear_invulnerability)
        return
    health = maxi(health - amount, 0)
    AudioManager.play_sfx("hit")
    AudioManager.set_intensity(1.8)
    if OS.has_feature("android"):
        Input.vibrate_handheld(90)
    camera.offset = Vector2(8.0, 0.0)
    var shake_tween: Tween = create_tween()
    shake_tween.tween_property(camera, "offset", Vector2.ZERO, 0.18)
    health_changed.emit(health)
    GameManager.damage_player(amount)
    knockback_direction = signf(global_position.x - source_position.x) if source_position != Vector2.ZERO else -1.0
    if is_zero_approx(knockback_direction):
        knockback_direction = -1.0
    knockback_timer = 0.0 if arena_mode else KNOCKBACK_DURATION
    if arena_mode:
        velocity.x = arena_move_direction * RUN_SPEED * 0.78
    velocity.y = -320.0 * gravity_direction
    invulnerable = true
    var timer: SceneTreeTimer = get_tree().create_timer(INVULNERABLE_TIME)
    timer.timeout.connect(_clear_invulnerability)
    if health <= 0:
        died.emit()

func _clear_invulnerability() -> void:
    invulnerable = false

func _on_extra_life_awarded() -> void:
    max_health += 1
    health += 1
    GameManager.health = health
    health_changed.emit(health)
    GameManager.health_changed.emit(health)
    visual.modulate = Color.WHITE
    flash_clock = 0.0

func stomp_bounce() -> void:
    AudioManager.play_sfx("stomp")
    velocity.y = JUMP_VELOCITY * 0.72 * gravity_direction
    combo += 1
    AudioManager.set_intensity(1.4 if combo >= 3 else 1.0)
    if combo >= 5:
        GameManager.unlock_achievement("combo_5")
    var combo_limit: int = 12 if GameManager.has_upgrade("combo") else 8
    GameManager.add_score(100 * mini(combo, combo_limit))
