extends Control

var elapsed: float = 0.0
var progress_bar: ColorRect
var progress_fill: ColorRect

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var settings: ConfigFile = ConfigFile.new()
    settings.load("user://run_settings.cfg")
    var fullscreen: bool = bool(settings.get_value("display", "fullscreen", false))
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
    var background: ColorRect = ColorRect.new()
    background.color = Color(0.008, 0.018, 0.04, 1.0)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var glow: ColorRect = ColorRect.new()
    glow.color = Color(0.025, 0.18, 0.25, 0.42)
    glow.anchor_left = 0.0
    glow.anchor_top = 0.32
    glow.anchor_right = 1.0
    glow.anchor_bottom = 0.72
    add_child(glow)

    var title: Label = Label.new()
    title.text = "R U N"
    title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    title.position = Vector2(-250, -125)
    title.size = Vector2(500, 110)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 88)
    title.add_theme_color_override("font_color", Color(0.55, 0.94, 1.0))
    title.add_theme_color_override("font_shadow_color", Color(0.05, 0.65, 1.0, 0.8))
    title.add_theme_constant_override("shadow_offset_y", 7)
    add_child(title)

    var subtitle: Label = Label.new()
    subtitle.text = "ENDLESS ADVENTURE"
    subtitle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    subtitle.position = Vector2(-250, -18)
    subtitle.size = Vector2(500, 42)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 23)
    subtitle.add_theme_color_override("font_color", Color(0.65, 0.8, 0.91))
    add_child(subtitle)

    progress_bar = ColorRect.new()
    progress_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    progress_bar.position = Vector2(-190, 90)
    progress_bar.size = Vector2(380, 9)
    progress_bar.color = Color(0.08, 0.2, 0.28)
    add_child(progress_bar)
    progress_fill = ColorRect.new()
    progress_fill.size = Vector2.ZERO
    progress_fill.color = Color(0.25, 0.88, 1.0)
    progress_bar.add_child(progress_fill)

    var version: Label = Label.new()
    version.text = "A RUN GAME"
    version.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    version.position = Vector2(-150, 125)
    version.size = Vector2(300, 30)
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    version.add_theme_font_size_override("font_size", 17)
    version.add_theme_color_override("font_color", Color(0.38, 0.55, 0.68))
    add_child(version)

func _process(delta: float) -> void:
    elapsed += delta
    progress_fill.size.x = 380.0 * clampf(elapsed / 1.8, 0.0, 1.0)
    if elapsed >= 1.8:
        get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
