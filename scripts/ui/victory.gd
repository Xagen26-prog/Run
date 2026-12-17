extends Control

@onready var menu_button: Button = $Panel/Menu

func _ready() -> void:
    menu_button.pressed.connect(func() -> void:
        get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
    )
