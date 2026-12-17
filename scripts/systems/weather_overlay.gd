extends CanvasLayer
class_name WeatherOverlay

@export_range(0, 5) var effect_mode: int = 0
@export_range(0.0, 1.0) var intensity: float = 0.32

@onready var weather_rect: ColorRect = $ColorRect

func _ready() -> void:
    layer = -1
    var material_copy: ShaderMaterial = weather_rect.material.duplicate() as ShaderMaterial
    weather_rect.material = material_copy
    material_copy.set_shader_parameter("effect_mode", effect_mode)
    material_copy.set_shader_parameter("intensity", intensity)
