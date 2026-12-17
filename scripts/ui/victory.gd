extends Control

@onready var menu_button: Button = $Panel/Menu
@onready var subtitle_label: Label = $Panel/Content/Subtitle

func _ready() -> void:
    GameManager.record_run()
    subtitle_label.text = "Космический император повержен.\nОчки: %d  |  Рекорд: %d  |  Монеты: %d" % [GameManager.score, GameManager.best_score, GameManager.coins]
    menu_button.pressed.connect(func() -> void:
        get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
    )
