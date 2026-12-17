extends Node
class_name SaveManager

const SAVE_FILE: String = "user://run_profile.json"

static func write_data(data: Dictionary) -> bool:
    var file: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(data))
    file.close()
    return true

static func read_data() -> Dictionary:
    if not FileAccess.file_exists(SAVE_FILE):
        return {}
    var file: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.READ)
    if file == null:
        return {}
    var value: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    return value if value is Dictionary else {}
