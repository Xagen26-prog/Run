extends CharacterBody2D
class_name BaseEnemy

signal died(points: int)
signal player_hit(damage: int)

const GRAVITY: float = 1300.0
const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/DeathBurst.tscn")
@export var move_speed: float = 90.0
@export var hit_points: int = 1
@export var contact_damage: int = 1
@export var points: int = 100
@export var patrol_distance: float = 100.0
@export var hit_stun_duration: float = 0.18
@export var hit_recoil_speed: float = 150.0
@export var edge_probe_distance: float = 34.0
@export var edge_probe_depth: float = 66.0
@export var wall_probe_distance: float = 24.0

@onready var visual: Node2D = $Visual

var spawn_x: float
var direction: float = -1.0
var alive: bool = true
var visual_clock: float = 0.0
var hit_stun_timer: float = 0.0
var hit_flash_timer: float = 0.0
var enemy_aura: Polygon2D
var eye_glow: Polygon2D
var ground_shadow: Polygon2D

func _ready() -> void:
    spawn_x = global_position.x
    add_to_group("enemies")
    _add_visual_polish()

func _process(delta: float) -> void:
    visual_clock += delta
    if alive and is_instance_valid(visual):
        hit_flash_timer = maxf(hit_flash_timer - delta, 0.0)
        visual.modulate = Color(1.0, 0.42, 0.34, 1.0) if hit_flash_timer > 0.0 else Color.WHITE
        visual.rotation = sin(visual_clock * 5.0 + spawn_x * 0.01) * 0.035
        if is_on_floor() and hit_stun_timer <= 0.0:
            visual.scale.y = 1.0 + absf(sin(visual_clock * 7.0)) * 0.035
        if is_instance_valid(enemy_aura):
            enemy_aura.rotation = -visual_clock * 0.22
            var aura_pulse: float = 1.0 + sin(visual_clock * 3.2) * 0.045
            enemy_aura.scale = Vector2(aura_pulse, aura_pulse)
        if is_instance_valid(eye_glow):
            eye_glow.modulate.a = 0.55 + sin(visual_clock * 5.0) * 0.25
        if is_instance_valid(ground_shadow):
            ground_shadow.scale.x = 1.0 + minf(absf(velocity.y) / 900.0, 0.18)

func _enemy_silhouette(enemy_name: String) -> PackedVector2Array:
    var key: String = enemy_name.to_lower()
    if key.contains("turret") or key.contains("drone") or key.contains("ufo"):
        return PackedVector2Array([Vector2(-28,-10),Vector2(-20,-24),Vector2(-7,-28),Vector2(7,-28),Vector2(20,-24),Vector2(28,-10),Vector2(24,12),Vector2(12,18),Vector2(-12,18),Vector2(-24,12)])
    if key.contains("bat") or key.contains("bee") or key.contains("hawk") or key.contains("owl") or key.contains("ray") or key.contains("moth") or key.contains("wisp") or key.contains("sprite"):
        return PackedVector2Array([Vector2(-34,-5),Vector2(-24,-18),Vector2(-9,-12),Vector2(0,-25),Vector2(9,-12),Vector2(24,-18),Vector2(34,-5),Vector2(20,7),Vector2(8,15),Vector2(-8,15),Vector2(-20,7)])
    if key.contains("golem") or key.contains("sentinel") or key.contains("guard") or key.contains("crab"):
        return PackedVector2Array([Vector2(-27,-22),Vector2(-13,-31),Vector2(13,-31),Vector2(27,-22),Vector2(30,10),Vector2(19,22),Vector2(-19,22),Vector2(-30,10)])
    if key.contains("eel") or key.contains("shark") or key.contains("fish") or key.contains("jelly"):
        return PackedVector2Array([Vector2(-34,-5),Vector2(-22,-17),Vector2(4,-20),Vector2(25,-12),Vector2(34,0),Vector2(22,14),Vector2(-3,19),Vector2(-24,12),Vector2(-30,20),Vector2(-29,0)])
    if key.contains("phantom") or key.contains("wraith") or key.contains("ghost") or key.contains("ash"):
        return PackedVector2Array([Vector2(-22,-26),Vector2(-9,-34),Vector2(9,-34),Vector2(22,-26),Vector2(19,4),Vector2(28,17),Vector2(12,13),Vector2(0,22),Vector2(-12,13),Vector2(-28,17),Vector2(-19,4)])
    if key.contains("slime") or key.contains("mimic") or key.contains("orb"):
        return PackedVector2Array([Vector2(-27,13),Vector2(-25,-4),Vector2(-17,-18),Vector2(-5,-25),Vector2(8,-25),Vector2(21,-16),Vector2(28,0),Vector2(24,15),Vector2(12,21),Vector2(-14,21)])
    if key.contains("scorpion") or key.contains("bug") or key.contains("crawler") or key.contains("hound") or key.contains("wolf") or key.contains("beetle"):
        return PackedVector2Array([Vector2(-29,-8),Vector2(-19,-24),Vector2(-5,-20),Vector2(9,-24),Vector2(25,-14),Vector2(29,5),Vector2(18,17),Vector2(-18,17),Vector2(-29,5)])
    return PackedVector2Array([Vector2(-24,-18),Vector2(-12,-30),Vector2(12,-30),Vector2(24,-18),Vector2(22,18),Vector2(-22,18)])

func _add_visual_polish() -> void:
    if visual == null:
        return
    if visual is Polygon2D:
        var source_shape: Polygon2D = visual as Polygon2D
        source_shape.polygon = _enemy_silhouette(name)
        var outline: Polygon2D = Polygon2D.new()
        outline.name = "SilhouetteOutline"
        outline.polygon = source_shape.polygon
        outline.color = Color(0.025, 0.045, 0.075, 0.92)
        outline.scale = Vector2(1.13, 1.13)
        outline.z_index = -1
        visual.add_child(outline)
        var body_color: Color = source_shape.color
        var accent_color: Color = Color.from_hsv(fposmod(body_color.h + 0.12, 1.0), minf(body_color.s + 0.18, 0.95), minf(body_color.v + 0.28, 1.0), 0.96)
        var armor_color: Color = body_color.darkened(0.24)
        var crest: Polygon2D = Polygon2D.new()
        crest.name = "SignatureCrest"
        crest.polygon = PackedVector2Array([Vector2(-13,-25),Vector2(-7,-36),Vector2(0,-29),Vector2(7,-36),Vector2(13,-25),Vector2(8,-20),Vector2(-8,-20)])
        crest.color = accent_color
        visual.add_child(crest)
        var armor: Polygon2D = Polygon2D.new()
        armor.name = "ChestArmor"
        armor.polygon = PackedVector2Array([Vector2(-13,1),Vector2(-8,-5),Vector2(8,-5),Vector2(13,1),Vector2(9,13),Vector2(0,17),Vector2(-9,13)])
        armor.color = armor_color
        visual.add_child(armor)
        var armor_glint: Polygon2D = Polygon2D.new()
        armor_glint.name = "ChestGlint"
        armor_glint.polygon = PackedVector2Array([Vector2(-8,1),Vector2(-4,-2),Vector2(0,0),Vector2(-3,4),Vector2(-6,9)])
        armor_glint.color = accent_color.lightened(0.2)
        visual.add_child(armor_glint)
        var left_mark: Polygon2D = Polygon2D.new()
        left_mark.name = "LeftArmorMark"
        left_mark.polygon = PackedVector2Array([Vector2(-21,-2),Vector2(-14,-7),Vector2(-12,3),Vector2(-18,8)])
        left_mark.color = accent_color.darkened(0.12)
        visual.add_child(left_mark)
        var right_mark: Polygon2D = Polygon2D.new()
        right_mark.name = "RightArmorMark"
        right_mark.polygon = PackedVector2Array([Vector2(21,-2),Vector2(14,-7),Vector2(12,3),Vector2(18,8)])
        right_mark.color = accent_color.darkened(0.12)
        visual.add_child(right_mark)
        visual.move_child(outline, 0)
        var brow: Polygon2D = Polygon2D.new()
        brow.name = "ForeheadPlate"
        brow.polygon = PackedVector2Array([Vector2(-16,-17),Vector2(-9,-24),Vector2(9,-24),Vector2(16,-17),Vector2(8,-13),Vector2(-8,-13)])
        brow.color = accent_color.lightened(0.08)
        visual.add_child(brow)
        var left_fin: Polygon2D = Polygon2D.new()
        left_fin.name = "LeftSilhouetteFin"
        left_fin.polygon = PackedVector2Array([Vector2(-20,-2),Vector2(-34,-13),Vector2(-29,4),Vector2(-19,10)])
        left_fin.color = armor_color
        visual.add_child(left_fin)
        var right_fin: Polygon2D = Polygon2D.new()
        right_fin.name = "RightSilhouetteFin"
        right_fin.polygon = PackedVector2Array([Vector2(20,-2),Vector2(34,-13),Vector2(29,4),Vector2(19,10)])
        right_fin.color = armor_color
        visual.add_child(right_fin)
        var lower_glow: Polygon2D = Polygon2D.new()
        lower_glow.name = "LowerEnergyMark"
        lower_glow.polygon = PackedVector2Array([Vector2(-8,18),Vector2(0,12),Vector2(8,18),Vector2(0,22)])
        lower_glow.color = accent_color.lightened(0.35)
        visual.add_child(lower_glow)
    ground_shadow = Polygon2D.new()
    ground_shadow.name = "GroundShadow"
    ground_shadow.polygon = PackedVector2Array([Vector2(-24, 20), Vector2(-16, 15), Vector2(16, 15), Vector2(24, 20), Vector2(16, 24), Vector2(-16, 24)])
    ground_shadow.color = Color(0.025, 0.035, 0.045, 0.34)
    ground_shadow.z_index = -2
    add_child(ground_shadow)

    enemy_aura = Polygon2D.new()
    enemy_aura.name = "EnemyAura"
    var aura_points: PackedVector2Array = PackedVector2Array()
    for aura_index: int in range(28):
        var aura_angle: float = TAU * float(aura_index) / 28.0
        aura_points.append(Vector2(cos(aura_angle) * 39.0, sin(aura_angle) * 31.0))
    enemy_aura.polygon = aura_points
    var aura_tint: Color = Color(0.3, 0.82, 1.0, 0.12)
    if visual is Polygon2D:
        aura_tint = (visual as Polygon2D).color.lightened(0.4)
        aura_tint.a = 0.16
    enemy_aura.color = aura_tint
    enemy_aura.z_index = -1
    add_child(enemy_aura)

    eye_glow = Polygon2D.new()
    eye_glow.name = "EyeGlow"
    eye_glow.polygon = PackedVector2Array([Vector2(-13, -7), Vector2(-9, -12), Vector2(-3, -11), Vector2(0, -6), Vector2(3, -11), Vector2(9, -12), Vector2(13, -7), Vector2(9, -2), Vector2(3, -2), Vector2(0, -5), Vector2(-3, -2), Vector2(-9, -2)])
    eye_glow.color = Color(0.25, 0.9, 1.0, 0.28)
    visual.add_child(eye_glow)
    var eyes: Polygon2D = Polygon2D.new()
    eyes.name = "Eyes"
    eyes.polygon = PackedVector2Array([Vector2(-12, -8), Vector2(-8, -11), Vector2(-4, -8), Vector2(-5, -3), Vector2(-10, -3), Vector2(4, -8), Vector2(8, -11), Vector2(12, -8), Vector2(10, -3), Vector2(5, -3)])
    eyes.color = Color(0.97, 0.99, 1.0, 1.0)
    visual.add_child(eyes)
    var pupils: Polygon2D = Polygon2D.new()
    pupils.name = "Pupils"
    pupils.polygon = PackedVector2Array([Vector2(-9, -8), Vector2(-6, -8), Vector2(-6, -4), Vector2(-9, -4), Vector2(6, -8), Vector2(9, -8), Vector2(9, -4), Vector2(6, -4)])
    pupils.color = Color(0.035, 0.08, 0.13, 1.0)
    visual.add_child(pupils)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    if hit_stun_timer > 0.0:
        hit_stun_timer = maxf(hit_stun_timer - delta, 0.0)
        velocity.x = move_toward(velocity.x, 0.0, hit_recoil_speed * 7.0 * delta)
    else:
        _update_patrol_direction()
        _move_ai(delta)
    move_and_slide()

func _uses_ground_patrol() -> bool:
    return true

func _update_patrol_direction() -> void:
    if absf(global_position.x - spawn_x) >= patrol_distance:
        direction = -signf(global_position.x - spawn_x)
        return
    if not is_on_floor() or not _uses_ground_patrol():
        return
    if test_move(global_transform, Vector2(direction * wall_probe_distance, 0.0)):
        direction *= -1.0
        return
    var probe_transform: Transform2D = global_transform.translated(Vector2(direction * edge_probe_distance, 0.0))
    if not test_move(probe_transform, Vector2(0.0, edge_probe_depth)):
        direction *= -1.0

func _move_ai(_delta: float) -> void:
    velocity.x = direction * move_speed

func receive_stomp() -> void:
    defeat()

func receive_hit(damage: int) -> void:
    if not alive:
        return
    hit_points -= damage
    hit_stun_timer = hit_stun_duration
    hit_flash_timer = 0.16
    direction *= -1.0
    velocity.x = direction * hit_recoil_speed
    if hit_points <= 0:
        defeat()

func defeat() -> void:
    if not alive:
        return
    alive = false
    died.emit(points)
    GameManager.add_score(points)
    AudioManager.play_sfx("stomp")
    var burst: DeathBurst = DEATH_BURST_SCENE.instantiate() as DeathBurst
    get_tree().current_scene.add_child(burst)
    burst.global_position = global_position
    var death_tween: Tween = create_tween()
    death_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    death_tween.tween_property(visual, "scale", Vector2(1.25, 0.12), 0.12)
    death_tween.tween_callback(queue_free)

func _on_body_entered(body: Node2D) -> void:
    if body is RunnerPlayer and alive:
        (body as RunnerPlayer).take_damage(contact_damage, global_position)
