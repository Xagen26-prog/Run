extends Control

@onready var retry_button: Button = $Panel/Content/Retry
@onready var menu_button: Button = $Panel/Content/Menu

func _ready() -> void:
    GameManager.record_run()
    retry_button.pressed.connect(_retry)
    menu_button.pressed.connect(_menu)

func _retry() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % GameManager.current_level)

func _menu() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
