extends CanvasLayer
class_name RunnerHUD

@onready var health_label: Label = $Panel/Health
@onready var score_label: Label = $Panel/Score
@onready var coins_label: Label = $Panel/Coins
@onready var pause_button: Button = $Panel/Pause

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    GameManager.health_changed.connect(_update_health)
    GameManager.score_changed.connect(_update_score)
    GameManager.coins_changed.connect(_update_coins)
    pause_button.pressed.connect(_toggle_pause)
    _update_health(GameManager.health)
    _update_score(GameManager.score)
    _update_coins(GameManager.coins)

func _update_health(value: int) -> void:
    health_label.text = "♥ %d" % value

func _update_score(value: int) -> void:
    score_label.text = "Очки: %d" % value

func _update_coins(value: int) -> void:
    coins_label.text = "Монеты: %d" % value

func _toggle_pause() -> void:
    GameManager.is_paused = not GameManager.is_paused
    get_tree().paused = GameManager.is_paused
