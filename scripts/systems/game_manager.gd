extends Node
class_name RunGameManager

signal health_changed(value: int)
signal coins_changed(value: int)
signal extra_life_awarded
signal score_changed(value: int)
signal level_completed(level_number: int)
signal game_over
signal pause_changed(paused: bool)

const SAVE_PATH: String = "user://save.json"
const MAX_HEALTH: int = 3
const LEVEL_UPGRADES: Array[String] = ["double_jump", "dash", "wall_jump", "air_dash", "fire_shield", "grapple", "gravity_flip", "double_dash", "slow_motion", "mega_jump"]

var health: int = MAX_HEALTH
var coins: int = 0
var score: int = 0
var current_level: int = 1
var unlocked_upgrades: Array[String] = []
var is_paused: bool = false
var settings_return_scene: String = ""
var checkpoint_level: int = 0
var checkpoint_position: Vector2 = Vector2.ZERO
var best_score: int = 0
var achievements: Array[String] = []
var leaderboard: Array[Dictionary] = []

func _ready() -> void:
    load_game()
    process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        is_paused = not is_paused
        get_tree().paused = is_paused
        pause_changed.emit(is_paused)
        get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED:
        is_paused = true
        get_tree().paused = true
        pause_changed.emit(true)
    elif what == NOTIFICATION_APPLICATION_RESUMED:
        is_paused = false
        get_tree().paused = false
        pause_changed.emit(false)

func start_run() -> void:
    score = 0
    health = MAX_HEALTH + (1 if unlocked_upgrades.has("heart") else 0)
    is_paused = false
    checkpoint_level = 0
    checkpoint_position = Vector2.ZERO
    score_changed.emit(score)
    health_changed.emit(health)
    save_game()

func reset_run() -> void:
    health = MAX_HEALTH
    coins = 0
    score = 0
    health_changed.emit(health)
    coins_changed.emit(coins)
    score_changed.emit(score)

func add_coin(amount: int = 1) -> void:
    var previous_life_milestone: int = int(coins / 10)
    coins += maxi(amount, 0)
    coins_changed.emit(coins)
    var new_life_milestone: int = int(coins / 10)
    for milestone: int in range(previous_life_milestone, new_life_milestone):
        extra_life_awarded.emit()
    if coins >= 1:
        unlock_achievement("first_coin")
    if coins >= 100:
        unlock_achievement("coin_collector")
    save_game()

func add_score(amount: int) -> void:
    score += maxi(amount, 0)
    var previous_best: int = best_score
    best_score = maxi(best_score, score)
    score_changed.emit(score)
    if best_score > previous_best:
        save_game()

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
    unlock_achievement("level_%02d" % current_level)
    if current_level == 10:
        unlock_achievement("all_biomes")
    current_level = mini(current_level + 1, 11)
    checkpoint_level = 0
    checkpoint_position = Vector2.ZERO
    level_completed.emit(current_level - 1)
    save_game()

func unlock_achievement(achievement_id: String) -> void:
    if achievements.has(achievement_id):
        return
    achievements.append(achievement_id)
    save_game()

func record_run() -> void:
    leaderboard.append({"score": score, "level": mini(current_level, 10), "date": Time.get_datetime_string_from_system()})
    leaderboard.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
        return int(a.get("score", 0)) > int(b.get("score", 0))
    )
    while leaderboard.size() > 10:
        leaderboard.pop_back()
    best_score = maxi(best_score, score)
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
        "checkpoint_position": [checkpoint_position.x, checkpoint_position.y],
        "best_score": best_score,
        "achievements": achievements,
        "leaderboard": leaderboard
    }
    SaveData.write_data(data)

func load_game() -> void:
    var data: Dictionary = SaveData.read_data()
    if data.is_empty():
        return
    health = clampi(int(data.get("health", MAX_HEALTH)), 0, MAX_HEALTH + 1)
    coins = maxi(int(data.get("coins", 0)), 0)
    score = maxi(int(data.get("score", 0)), 0)
    current_level = clampi(int(data.get("current_level", 1)), 1, 11)
    best_score = maxi(int(data.get("best_score", 0)), score)
    var saved_achievements: Variant = data.get("achievements", [])
    if saved_achievements is Array:
        achievements.assign(saved_achievements)
    var saved_leaderboard: Variant = data.get("leaderboard", [])
    if saved_leaderboard is Array:
        leaderboard.assign(saved_leaderboard)
    checkpoint_level = clampi(int(data.get("checkpoint_level", 0)), 0, 10)
    var saved_position: Variant = data.get("checkpoint_position", [0.0, 0.0])
    if saved_position is Array and saved_position.size() >= 2:
        checkpoint_position = Vector2(float(saved_position[0]), float(saved_position[1]))
    var upgrades: Variant = data.get("unlocked_upgrades", [])
    if upgrades is Array:
        unlocked_upgrades.assign(upgrades)
