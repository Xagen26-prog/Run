extends CanvasLayer
class_name RunnerHUD

@onready var health_label: Label = $Panel/Health
@onready var score_label: Label = $Panel/Score
@onready var coins_label: Label = $Panel/Coins
@onready var pause_button: Button = $Panel/Pause
@onready var boss_bar: ProgressBar = $Panel/BossBar
@onready var boss_label: Label = $Panel/BossLabel
@onready var pause_panel: Control = $PausePanel
@onready var resume_button: Button = $PausePanel/Panel/Content/Resume
@onready var menu_button: Button = $PausePanel/Panel/Content/Menu
@onready var oxygen_label: Label = $Panel/Oxygen

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    pause_panel.hide()
    resume_button.pressed.connect(_resume)
    menu_button.pressed.connect(_return_to_menu)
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
        _update_boss_health(boss.health, boss.max_health)

func _update_health(value: int) -> void:
    health_label.text = "♥ %d" % value

func _update_score(value: int) -> void:
    score_label.text = "Очки: %d" % value

func _update_coins(value: int) -> void:
    coins_label.text = "Монеты: %d" % value

func _update_oxygen(value: float) -> void:
    oxygen_label.text = "Кислород: %d%%" % int(value)

func _on_boss_attack(attack_name: String) -> void:
    boss_label.text = "БОСС — " + attack_name

func _update_boss_health(current: int, maximum: int) -> void:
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

func _return_to_menu() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
