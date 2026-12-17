extends CanvasLayer
class_name RunnerHUD

@onready var health_label: Label = $Panel/Health
@onready var score_label: Label = $Panel/Score
@onready var coins_label: Label = $Panel/Coins
@onready var pause_button: Button = $Panel/Pause
@onready var boss_bar: ProgressBar = $Panel/BossBar
@onready var boss_label: Label = $Panel/BossLabel
var boss_encounter_active: bool = false
@onready var pause_panel: Control = $PausePanel
@onready var resume_button: Button = $PausePanel/Panel/Content/Resume
@onready var menu_button: Button = $PausePanel/Panel/Content/Menu
@onready var settings_button: Button = $PausePanel/Panel/Content/Settings
@onready var oxygen_label: Label = $Panel/Oxygen

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("game_hud")
    _apply_saved_ui_scale()
    _apply_hud_visual_style()
    _layout_hud()
    get_viewport().size_changed.connect(_layout_hud)
    pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    pause_panel.visible = GameManager.is_paused
    resume_button.pressed.connect(_resume)
    menu_button.pressed.connect(_return_to_menu)
    settings_button.pressed.connect(_open_settings)
    GameManager.pause_changed.connect(_on_pause_changed)
    GameManager.health_changed.connect(_update_health)
    GameManager.score_changed.connect(_update_score)
    GameManager.coins_changed.connect(_update_coins)
    pause_button.pressed.connect(_toggle_pause)
    _update_health(GameManager.health)
    _update_score(GameManager.score)
    _update_coins(GameManager.coins)
    boss_bar.hide()
    boss_label.hide()
    oxygen_label.hide()
    var level_root: Node = get_tree().current_scene
    if level_root is BiomeLevelController and (level_root as BiomeLevelController).biome == BiomeLevelController.Biome.WATER:
        oxygen_label.show()
        (level_root as BiomeLevelController).oxygen_changed.connect(_update_oxygen)
        _update_oxygen((level_root as BiomeLevelController).oxygen)
    var bosses: Array[Node] = get_tree().get_nodes_in_group("bosses")
    if not bosses.is_empty() and bosses[0] is BaseBoss:
        var boss: BaseBoss = bosses[0] as BaseBoss
        boss.health_changed.connect(_update_boss_health)
        boss.attack_telegraphed.connect(_on_boss_attack)
        boss_label.text = boss.boss_name
        boss_bar.max_value = boss.max_health
        boss_bar.hide()
        boss_label.hide()

func _apply_hud_visual_style() -> void:
    var top_backing: ColorRect = ColorRect.new()
    top_backing.name = "HudGlassBacking"
    top_backing.color = Color(0.018, 0.035, 0.075, 0.94)
    top_backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    top_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
    $Panel.add_child(top_backing)
    $Panel.move_child(top_backing, 0)

    var top_edge: ColorRect = ColorRect.new()
    top_edge.name = "HudTopEdge"
    top_edge.color = Color(0.45, 0.88, 1.0, 0.98)
    top_edge.position = Vector2(0.0, 101.0)
    top_edge.size = Vector2(1280.0, 4.0)
    top_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
    $Panel.add_child(top_edge)

    for label: Label in [health_label, score_label, coins_label, boss_label, oxygen_label]:
        label.add_theme_color_override("font_color", Color(0.91, 0.97, 1.0, 1.0))
        label.add_theme_color_override("font_shadow_color", Color(0.0, 0.025, 0.06, 0.95))
        label.add_theme_constant_override("shadow_offset_x", 2)
        label.add_theme_constant_override("shadow_offset_y", 2)
        label.add_theme_color_override("font_outline_color", Color(0.015, 0.045, 0.075, 0.95))
        label.add_theme_constant_override("outline_size", 3)

    _style_button(pause_button, Color(0.08, 0.22, 0.32, 0.96), Color(0.22, 0.78, 0.96, 1.0))
    _style_button(resume_button, Color(0.08, 0.35, 0.38, 1.0), Color(0.32, 0.94, 0.82, 1.0))
    _style_button(settings_button, Color(0.08, 0.22, 0.36, 1.0), Color(0.34, 0.72, 1.0, 1.0))
    _style_button(menu_button, Color(0.28, 0.13, 0.2, 1.0), Color(0.96, 0.42, 0.38, 1.0))

    var bar_background: StyleBoxFlat = StyleBoxFlat.new()
    bar_background.bg_color = Color(0.035, 0.07, 0.12, 0.96)
    bar_background.border_color = Color(0.35, 0.75, 0.9, 0.9)
    bar_background.set_border_width_all(2)
    bar_background.set_corner_radius_all(7)
    boss_bar.add_theme_stylebox_override("background", bar_background)
    var bar_fill: StyleBoxFlat = StyleBoxFlat.new()
    bar_fill.bg_color = Color(0.96, 0.22, 0.19, 1.0)
    bar_fill.set_corner_radius_all(5)
    boss_bar.add_theme_stylebox_override("fill", bar_fill)

    var pause_backdrop: ColorRect = ColorRect.new()
    pause_backdrop.name = "PauseBackdrop"
    pause_backdrop.color = Color(0.005, 0.012, 0.03, 0.72)
    pause_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
    pause_panel.add_child(pause_backdrop)
    pause_panel.move_child(pause_backdrop, 0)

    var pause_box: StyleBoxFlat = StyleBoxFlat.new()
    pause_box.bg_color = Color(0.025, 0.055, 0.09, 0.98)
    pause_box.border_color = Color(0.22, 0.78, 0.96, 1.0)
    pause_box.set_border_width_all(3)
    pause_box.set_corner_radius_all(18)
    $PausePanel/Panel.add_theme_stylebox_override("panel", pause_box)

func _layout_hud() -> void:
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    var compact: bool = viewport_size.x < 900.0 or viewport_size.y < 560.0
    var margin: float = clampf(viewport_size.x * 0.022, 12.0, 28.0)
    var top: float = clampf(viewport_size.y * 0.025, 8.0, 20.0)
    var hud_height: float = clampf(viewport_size.y * 0.145, 76.0, 108.0)
    $Panel.offset_bottom = hud_height
    health_label.position = Vector2(margin, top)
    health_label.size = Vector2(viewport_size.x * 0.15, hud_height - top)
    score_label.position = Vector2(viewport_size.x * 0.30, top)
    score_label.size = Vector2(viewport_size.x * 0.23, hud_height - top)
    coins_label.position = Vector2(viewport_size.x * 0.58, top)
    coins_label.size = Vector2(viewport_size.x * 0.23, hud_height - top)
    pause_button.position = Vector2(viewport_size.x - margin - (112.0 if compact else 150.0), top - 3.0)
    pause_button.size = Vector2(112.0 if compact else 150.0, hud_height - top - 5.0)
    var scale_factor: float = clampf(viewport_size.x / 1280.0, 0.72, 1.0) if compact else 1.0
    health_label.add_theme_font_size_override("font_size", roundi(38.0 * scale_factor))
    score_label.add_theme_font_size_override("font_size", roundi(34.0 * scale_factor))
    coins_label.add_theme_font_size_override("font_size", roundi(34.0 * scale_factor))
    pause_button.add_theme_font_size_override("font_size", roundi(29.0 * scale_factor))
    var backing: ColorRect = $Panel/HudGlassBacking as ColorRect
    if backing != null:
        backing.size = Vector2(viewport_size.x, hud_height)
    var edge: ColorRect = $Panel/HudTopEdge as ColorRect
    if edge != null:
        edge.position = Vector2(0.0, hud_height - 3.0)
        edge.size = Vector2(viewport_size.x, 3.0)
    boss_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
    boss_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
    boss_label.position = Vector2((viewport_size.x - 300.0) * 0.5, hud_height + 8.0)
    boss_bar.position = Vector2((viewport_size.x - minf(380.0, viewport_size.x * 0.62)) * 0.5, hud_height + 42.0)
    boss_bar.size = Vector2(minf(380.0, viewport_size.x * 0.62), 22.0)
    oxygen_label.position = Vector2(viewport_size.x * 0.42, hud_height - 30.0)

func _style_button(button: Button, base_color: Color, edge_color: Color) -> void:
    var normal: StyleBoxFlat = StyleBoxFlat.new()
    normal.bg_color = base_color
    normal.border_color = edge_color
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(10)
    normal.content_margin_left = 14.0
    normal.content_margin_right = 14.0
    button.add_theme_stylebox_override("normal", normal)

    var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
    hover.bg_color = base_color.lightened(0.22)
    hover.border_color = edge_color.lightened(0.18)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_color_override("font_color", Color(0.95, 0.99, 1.0, 1.0))
    button.add_theme_color_override("font_hover_color", Color.WHITE)

func _update_health(value: int) -> void:
    health_label.text = "♥ %d" % value

func _update_score(value: int) -> void:
    score_label.text = "Очки: %d" % value

func _update_coins(value: int) -> void:
    var coins_to_life: int = 10 - (value % 10)
    coins_label.text = "Монеты %d  ♥ %d/10" % [value, 10 - coins_to_life]

func _update_oxygen(value: float) -> void:
    oxygen_label.text = "Кислород: %d%%" % int(value)

func show_boss_encounter(boss: BaseBoss) -> void:
    boss_encounter_active = true
    boss_label.text = boss.boss_name
    boss_bar.max_value = boss.max_health
    boss_label.show()
    boss_bar.show()
    _update_boss_health(boss.health, boss.max_health)

func _on_boss_attack(attack_name: String) -> void:
    if not boss_encounter_active:
        return
    boss_label.text = "БОСС — " + attack_name

func _update_boss_health(current: int, maximum: int) -> void:
    if not boss_encounter_active:
        return
    boss_label.show()
    boss_bar.show()
    boss_bar.max_value = maximum
    boss_bar.value = current

func _toggle_pause() -> void:
    GameManager.is_paused = not GameManager.is_paused
    get_tree().paused = GameManager.is_paused
    GameManager.pause_changed.emit(GameManager.is_paused)

func _on_pause_changed(paused: bool) -> void:
    pause_panel.visible = paused

func _resume() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    GameManager.pause_changed.emit(false)

func _open_settings() -> void:
    var current_scene: Node = get_tree().current_scene
    GameManager.settings_return_scene = current_scene.scene_file_path
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/Settings.tscn")

func _return_to_menu() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _apply_saved_ui_scale() -> void:
    var config: ConfigFile = ConfigFile.new()
    config.load("user://run_settings.cfg")
    var ui_scale: float = clampf(float(config.get_value("display", "ui_scale", 1.0)), 0.85, 1.35)
    health_label.add_theme_font_size_override("font_size", roundi(38.0 * ui_scale))
    score_label.add_theme_font_size_override("font_size", roundi(34.0 * ui_scale))
    coins_label.add_theme_font_size_override("font_size", roundi(34.0 * ui_scale))
    pause_button.add_theme_font_size_override("font_size", roundi(29.0 * ui_scale))
    boss_label.add_theme_font_size_override("font_size", roundi(25.0 * ui_scale))
    oxygen_label.add_theme_font_size_override("font_size", roundi(22.0 * ui_scale))
    $PausePanel/Panel/Content/Title.add_theme_font_size_override("font_size", roundi(36.0 * ui_scale))
    resume_button.add_theme_font_size_override("font_size", roundi(25.0 * ui_scale))
    settings_button.add_theme_font_size_override("font_size", roundi(25.0 * ui_scale))
    menu_button.add_theme_font_size_override("font_size", roundi(25.0 * ui_scale))
