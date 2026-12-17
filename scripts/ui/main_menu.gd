extends Control

@onready var start_button: Button = $Panel/Content/Start
@onready var quit_button: Button = $Panel/Content/Quit
@onready var settings_button: Button = $Panel/Content/Settings
@onready var best_score_label: Label = $Panel/Content/BestScore

func _ready() -> void:
    $Panel/Content.add_theme_constant_override("separation", 18)
    $Panel/Content/BestScore.add_theme_font_size_override("font_size", 23)
    _apply_menu_visual_style()
    start_button.pressed.connect(_start)
    quit_button.pressed.connect(_quit)
    settings_button.pressed.connect(_open_settings)
    best_score_label.text = "Рекорд: %d" % GameManager.best_score
    best_score_label.text += "   Достижения: %d" % GameManager.achievements.size()

func _apply_menu_visual_style() -> void:
    var panel_style: StyleBoxFlat = StyleBoxFlat.new()
    panel_style.bg_color = Color(0.025, 0.055, 0.105, 0.94)
    panel_style.border_color = Color(0.22, 0.78, 0.96, 0.95)
    panel_style.set_border_width_all(3)
    panel_style.set_corner_radius_all(24)
    panel_style.shadow_color = Color(0.0, 0.015, 0.04, 0.72)
    panel_style.shadow_size = 24
    $Panel.add_theme_stylebox_override("panel", panel_style)

    var title: Label = $Panel/Content/Title
    title.add_theme_color_override("font_color", Color(0.48, 0.91, 1.0, 1.0))
    title.add_theme_color_override("font_outline_color", Color(0.015, 0.07, 0.13, 1.0))
    title.add_theme_constant_override("outline_size", 5)
    title.add_theme_color_override("font_shadow_color", Color(0.1, 0.65, 1.0, 0.8))
    title.add_theme_constant_override("shadow_offset_y", 4)

    best_score_label.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0, 1.0))
    best_score_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.02, 0.05, 0.9))
    best_score_label.add_theme_constant_override("shadow_offset_y", 2)

    _style_menu_button(start_button, Color(0.06, 0.34, 0.39, 1.0), Color(0.25, 0.92, 0.86, 1.0))
    _style_menu_button(settings_button, Color(0.08, 0.22, 0.36, 1.0), Color(0.34, 0.72, 1.0, 1.0))
    _style_menu_button(quit_button, Color(0.25, 0.12, 0.2, 1.0), Color(0.94, 0.4, 0.43, 1.0))

func _style_menu_button(button: Button, base_color: Color, edge_color: Color) -> void:
    var normal: StyleBoxFlat = StyleBoxFlat.new()
    normal.bg_color = base_color
    normal.border_color = edge_color
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(12)
    normal.content_margin_top = 12.0
    normal.content_margin_bottom = 12.0
    button.add_theme_stylebox_override("normal", normal)
    var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
    hover.bg_color = base_color.lightened(0.2)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_color_override("font_color", Color(0.96, 1.0, 1.0, 1.0))

func _start() -> void:
    GameManager.start_run()
    GameManager.is_paused = false
    get_tree().paused = false
    var level: int = clampi(GameManager.current_level, 1, 10)
    get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % level)

func _quit() -> void:
    get_tree().quit()

func _open_settings() -> void:
    get_tree().change_scene_to_file("res://scenes/Settings.tscn")
