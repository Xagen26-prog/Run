extends Control

@onready var retry_button: Button = $Panel/Content/Retry
@onready var menu_button: Button = $Panel/Content/Menu
@onready var result_label: Label = $Panel/Content/Result
@onready var leaderboard_label: Label = $Panel/Content/Leaderboard

func _ready() -> void:
    GameManager.record_run()
    retry_button.pressed.connect(_retry)
    menu_button.pressed.connect(_menu)
    result_label.text = "Очки: %d   Рекорд: %d" % [GameManager.score, GameManager.best_score]
    var rows: Array[String] = ["Лучшие забеги:"]
    for index: int in range(GameManager.leaderboard.size()):
        var entry: Dictionary = GameManager.leaderboard[index]
        rows.append("%d. %d очков — уровень %d" % [index + 1, int(entry.get("score", 0)), int(entry.get("level", 1))])
    leaderboard_label.text = "\n".join(rows)

func _retry() -> void:
    GameManager.start_run()
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % GameManager.current_level)

func _menu() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
