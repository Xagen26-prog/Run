extends Node
class_name RunLevelLoader

const LEVEL_PATH_FORMAT: String = "res://scenes/Level%d.tscn"
const MAIN_MENU_PATH: String = "res://scenes/MainMenu.tscn"

func load_level(level_number: int) -> void:
    var safe_level: int = clampi(level_number, 1, 10)
    get_tree().paused = false
    get_tree().change_scene_to_file(LEVEL_PATH_FORMAT % safe_level)

func restart_current_level() -> void:
    load_level(GameManager.current_level)

func load_menu() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file(MAIN_MENU_PATH)
