extends Control

@onready var start_button: Button = $Panel/Content/Start
@onready var quit_button: Button = $Panel/Content/Quit

func _ready() -> void:
    start_button.pressed.connect(_start)
    quit_button.pressed.connect(_quit)

func _start() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    var level: int = clampi(GameManager.current_level, 1, 10)
    get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % level)

func _quit() -> void:
    get_tree().quit()
