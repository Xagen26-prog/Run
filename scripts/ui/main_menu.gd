extends Control

@onready var start_button: Button = $Panel/Content/Start
@onready var quit_button: Button = $Panel/Content/Quit
@onready var best_score_label: Label = $Panel/Content/BestScore

func _ready() -> void:
    start_button.pressed.connect(_start)
    quit_button.pressed.connect(_quit)
    best_score_label.text = "Рекорд: %d" % GameManager.best_score
    best_score_label.text += "   Достижения: %d" % GameManager.achievements.size()

func _start() -> void:
    GameManager.start_run()
    GameManager.is_paused = false
    get_tree().paused = false
    var level: int = clampi(GameManager.current_level, 1, 10)
    get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % level)

func _quit() -> void:
    get_tree().quit()
