extends Node
class_name RunGameManager

signal health_changed(value: int)
signal coins_changed(value: int)
signal score_changed(value: int)
signal level_completed(level_number: int)
signal game_over

const SAVE_PATH: String = "user://save.json"
const MAX_HEALTH: int = 3
const LEVEL_UPGRADES: Array[String] = ["double_jump", "dash", "wall_jump", "air_dash", "fire_shield", "grapple", "gravity_flip", "double_dash", "slow_motion", "mega_jump"]
const LEVEL_UPGRADES: Array[String] = ["double_jump", "dash", "wall_jump", "air_dash", "fire_shield", "grapple", "gravity_flip", "double_dash", "slow_motion", "mega_jump"]

var health: int = MAX_HEALTH
var coins: int = 0
var score: int = 0
var current_level: int = 1
var unlocked_upgrades: Array[String] = []
var is_paused: bool = false
var checkpoint_level: int = 0
var checkpoint_position: Vector2 = Vector2.ZERO

func _ready() -> void:
    load_game()
    process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        is_paused = not is_paused
        get_tree().paused = is_paused
        get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED:
        is_paused = true
        get_tree().paused = true
    elif what == NOTIFICATION_APPLICATION_RESUMED:
        is_paused = false
        get_tree().paused = false

func reset_run() -> void:
    health = MAX_HEALTH
    coins = 0
    score = 0
    health_changed.emit(health)
    coins_changed.emit(coins)
    score_changed.emit(score)

func add_coin(amount: int = 1) -> void:
    coins += maxi(amount, 0)
    coins_changed.emit(coins)
    save_game()

func add_score(amount: int) -> void:
    score += maxi(amount, 0)
    score_changed.emit(score)

func damage_player(amount: int) -> void:
    health = maxi(health - maxi(amount, 0), 0)
    health_changed.emit(health)
    if health == 0:
        game_over.emit()

func complete_level() -> void:
    var upgrade_index: int = clampi(current_level - 1, 0, LEVEL_UPGRADES.size() - 1)
    var reward: String = LEVEL_UPGRADES[upgrade_index]
    if not unlocked_upgrades.has(reward):
        unlocked_upgrades.append(reward)
    current_level = mini(current_level + 1, 11)
    level_completed.emit(current_level - 1)
    save_game()

func set_checkpoint(level_number: int, world_position: Vector2) -> void:
    checkpoint_level = level_number
    checkpoint_position = world_position
    save_game()

func has_upgrade(upgrade_id: String) -> bool:
    return unlocked_upgrades.has(upgrade_id)

func save_game() -> void:
    var data: Dictionary = {
        "health": health,
        "coins": coins,
        "score": score,
        "current_level": current_level,
        "unlocked_upgrades": unlocked_upgrades,
        "checkpoint_level": checkpoint_level,
        "checkpoint_position": [checkpoint_position.x, checkpoint_position.y]
    }
    var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify(data))
        file.close()

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if parsed is Dictionary:
        var data: Dictionary = parsed
        coins = int(data.get("coins", 0))
        checkpoint_level = int(data.get("checkpoint_level", 0))
        var saved_position: Variant = data.get("checkpoint_position", [0.0, 0.0])
        if saved_position is Array and saved_position.size() >= 2:
            checkpoint_position = Vector2(float(saved_position[0]), float(saved_position[1]))
        score = int(data.get("score", 0))
        current_level = clampi(int(data.get("current_level", 1)), 1, 11)
        var upgrades: Variant = data.get("unlocked_upgrades", [])
        if upgrades is Array:
            unlocked_upgrades.assign(upgrades)
