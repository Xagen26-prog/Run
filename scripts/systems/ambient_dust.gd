extends Node2D
class_name AmbientDust

const COUNT: int = 88
const WIDTH: float = 1440.0
const HEIGHT: float = 560.0
const PALETTE: Array[Color] = [Color(0.65,0.96,1.0,0.7),Color(1.0,0.82,0.48,0.68),Color(0.82,0.68,1.0,0.66),Color(0.58,1.0,0.77,0.68),Color(1.0,0.65,0.78,0.62)]
var positions: PackedVector2Array = PackedVector2Array()
var speeds: PackedVector2Array = PackedVector2Array()
var sizes: PackedFloat32Array = PackedFloat32Array()
var phases: PackedFloat32Array = PackedFloat32Array()
var tints: Array[Color] = []
var clock: float = 0.0
@onready var follow_camera: Camera2D = get_parent().get_node("Player/Camera2D") as Camera2D

func _ready() -> void:
    z_index = 5
    for i: int in range(COUNT):
        positions.append(Vector2(randf_range(0.0, WIDTH), randf_range(20.0, HEIGHT)))
        speeds.append(Vector2(randf_range(-7.0, 9.0), randf_range(-5.0, 4.0)))
        sizes.append(randf_range(1.0, 2.8))
        phases.append(randf_range(0.0, TAU))
        tints.append(PALETTE[randi_range(0, PALETTE.size() - 1)])
    queue_redraw()

func _process(delta: float) -> void:
    clock += delta
    if is_instance_valid(follow_camera):
        global_position = Vector2(follow_camera.global_position.x - WIDTH * 0.5, 120.0)
    for i: int in range(COUNT):
        var p: Vector2 = positions[i] + speeds[i] * delta
        p.y += sin(clock * 0.7 + phases[i]) * delta * 4.0
        if p.x < -8.0: p.x = WIDTH + 8.0
        elif p.x > WIDTH + 8.0: p.x = -8.0
        if p.y < -8.0: p.y = HEIGHT + 8.0
        elif p.y > HEIGHT + 8.0: p.y = -8.0
        positions[i] = p
    queue_redraw()

func _draw() -> void:
    for i: int in range(COUNT):
        var pulse: float = 0.72 + (sin(clock * 1.8 + phases[i]) + 1.0) * 0.14
        var radius: float = sizes[i] * pulse
        var tint: Color = tints[i]
        var glow: Color = tint
        glow.a = 0.10
        draw_circle(positions[i], radius * 4.0, glow)
        var halo: Color = tint
        halo.a = 0.22
        draw_circle(positions[i], radius * 2.0, halo)
        tint.a *= pulse
        draw_circle(positions[i], radius, tint)
