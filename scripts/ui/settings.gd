extends Control

const SETTINGS_PATH: String = "user://run_settings.cfg"
const DESIGN_SIZE: Vector2 = Vector2(1280.0, 720.0)

var master_slider: HSlider
var ui_slider: HSlider
var fullscreen_check: CheckButton
var value_label: Label
var saved_ui_scale: float = 1.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_interface()
    _load_settings()

func _build_interface() -> void:
    var backdrop: ColorRect = ColorRect.new()
    backdrop.color = Color(0.012, 0.025, 0.055, 0.98)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(backdrop)

    var glow: ColorRect = ColorRect.new()
    glow.color = Color(0.035, 0.16, 0.23, 0.42)
    glow.position = Vector2(0, 0)
    glow.size = Vector2(1280, 250)
    glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(glow)

    var panel: PanelContainer = PanelContainer.new()
    var viewport_size: Vector2 = get_viewport_rect().size
    var compact_layout: bool = viewport_size.x < 800.0 or viewport_size.y < 600.0
    panel.anchor_left = 0.04
    panel.anchor_top = 0.06
    panel.anchor_right = 0.96
    panel.anchor_bottom = 0.94
    panel.offset_left = 0.0
    panel.offset_top = 0.0
    panel.offset_right = 0.0
    panel.offset_bottom = 0.0
    add_child(panel)
    var panel_style: StyleBoxFlat = StyleBoxFlat.new()
    panel_style.bg_color = Color(0.025, 0.055, 0.105, 0.98)
    panel_style.border_color = Color(0.25, 0.82, 1.0, 0.95)
    panel_style.set_border_width_all(3)
    panel_style.set_corner_radius_all(26)
    panel.add_theme_stylebox_override("panel", panel_style)

    var content: VBoxContainer = VBoxContainer.new()
    content.add_theme_constant_override("separation", 12 if compact_layout else 20)
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    panel.add_child(content)

    var title: Label = Label.new()
    title.text = "НАСТРОЙКИ"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30 if compact_layout else 42)
    title.add_theme_color_override("font_color", Color(0.52, 0.91, 1.0))
    content.add_child(title)

    var master_title: Label = Label.new()
    master_title.text = "Громкость"
    master_title.add_theme_font_size_override("font_size", 22 if compact_layout else 27)
    content.add_child(master_title)
    master_slider = HSlider.new()
    master_slider.min_value = 0.0
    master_slider.max_value = 1.0
    master_slider.step = 0.05
    master_slider.custom_minimum_size = Vector2(0, 38)
    master_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_child(master_slider)
    value_label = Label.new()
    value_label.add_theme_font_size_override("font_size", 18 if compact_layout else 21)
    content.add_child(value_label)
    master_slider.value_changed.connect(_on_master_changed)

    var ui_title: Label = Label.new()
    ui_title.text = "Размер интерфейса"
    ui_title.add_theme_font_size_override("font_size", 22 if compact_layout else 27)
    content.add_child(ui_title)
    ui_slider = HSlider.new()
    ui_slider.min_value = 0.85
    ui_slider.max_value = 1.35
    ui_slider.step = 0.05
    ui_slider.custom_minimum_size = Vector2(0, 38)
    ui_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_child(ui_slider)
    ui_slider.value_changed.connect(_on_ui_scale_changed)

    fullscreen_check = CheckButton.new()
    fullscreen_check.text = "Полноэкранный режим"
    fullscreen_check.add_theme_font_size_override("font_size", 20 if compact_layout else 24)
    content.add_child(fullscreen_check)
    fullscreen_check.toggled.connect(_on_fullscreen_toggled)

    var buttons: HBoxContainer = HBoxContainer.new()
    buttons.alignment = BoxContainer.ALIGNMENT_CENTER
    buttons.add_theme_constant_override("separation", 12 if compact_layout else 24)
    buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    content.add_child(buttons)
    var save_button: Button = Button.new()
    save_button.text = "СОХРАНИТЬ"
    save_button.custom_minimum_size = Vector2(190 if compact_layout else 260, 58 if compact_layout else 66)
    save_button.add_theme_font_size_override("font_size", 20 if compact_layout else 25)
    buttons.add_child(save_button)
    save_button.pressed.connect(_save_and_return)
    var back_button: Button = Button.new()
    back_button.text = "НАЗАД"
    back_button.custom_minimum_size = Vector2(145 if compact_layout else 210, 58 if compact_layout else 66)
    back_button.add_theme_font_size_override("font_size", 20 if compact_layout else 25)
    buttons.add_child(back_button)
    back_button.pressed.connect(_return_to_menu)

    for button: Button in [save_button, back_button]:
        var style: StyleBoxFlat = StyleBoxFlat.new()
        style.bg_color = Color(0.07, 0.29, 0.38, 1.0)
        style.border_color = Color(0.25, 0.85, 0.95, 1.0)
        style.set_border_width_all(2)
        style.set_corner_radius_all(14)
        button.add_theme_stylebox_override("normal", style)

func _load_settings() -> void:
    var config: ConfigFile = ConfigFile.new()
    config.load(SETTINGS_PATH)
    var volume: float = float(config.get_value("audio", "master", 0.8))
    saved_ui_scale = float(config.get_value("display", "ui_scale", 1.0))
    var fullscreen: bool = bool(config.get_value("display", "fullscreen", false))
    master_slider.set_value_no_signal(volume)
    ui_slider.set_value_no_signal(saved_ui_scale)
    fullscreen_check.set_pressed_no_signal(fullscreen)
    _apply_master_volume(volume)
    _apply_fullscreen(fullscreen)
    _on_master_changed(volume)

func _on_master_changed(value: float) -> void:
    _apply_master_volume(value)
    value_label.text = "Громкость: %d%%" % int(value * 100.0)

func _apply_master_volume(value: float) -> void:
    var bus_index: int = AudioServer.get_bus_index("Master")
    if bus_index >= 0:
        AudioServer.set_bus_mute(bus_index, value <= 0.001)
        AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(value, 0.001)))

func _on_ui_scale_changed(value: float) -> void:
    saved_ui_scale = value

func _on_fullscreen_toggled(enabled: bool) -> void:
    _apply_fullscreen(enabled)

func _apply_fullscreen(enabled: bool) -> void:
    if enabled:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _save_and_return() -> void:
    var config: ConfigFile = ConfigFile.new()
    config.set_value("audio", "master", master_slider.value)
    config.set_value("display", "ui_scale", ui_slider.value)
    config.set_value("display", "fullscreen", fullscreen_check.button_pressed)
    config.save(SETTINGS_PATH)
    _return_to_menu()

func _return_to_menu() -> void:
    var destination: String = GameManager.settings_return_scene
    GameManager.settings_return_scene = ""
    if destination.is_empty() or not ResourceLoader.exists(destination):
        destination = "res://scenes/MainMenu.tscn"
    get_tree().change_scene_to_file(destination)
