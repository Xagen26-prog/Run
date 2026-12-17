extends Node2D
class_name LevelController

const BOSS_TRIGGER_X: float = 2850.0
const FINISH_X: float = 3650.0

@onready var player: RunnerPlayer = $Player
@onready var boss: BaseBoss = $Boss
@onready var upgrade_menu: UpgradeMenu = $UpgradeMenu

var boss_started: bool = false

func _ready() -> void:
    boss.defeated.connect(_on_boss_defeated)
    player.died.connect(_on_player_died)
    boss.visible = false
    boss.collision_layer = 0
    boss.set_physics_process(false)
    upgrade_menu.hide()
    upgrade_menu.process_mode = Node.PROCESS_MODE_ALWAYS
    upgrade_menu.continue_pressed.connect(_continue_after_upgrade)

func _process(_delta: float) -> void:
    if not boss_started and player.global_position.x >= BOSS_TRIGGER_X:
        boss_started = true
        boss.visible = true
        boss.collision_layer = 4
        boss.set_physics_process(true)

func _on_boss_defeated() -> void:
    GameManager.add_score(1000)
    GameManager.complete_level()
    player.can_double_jump = GameManager.has_upgrade("double_jump")
    upgrade_menu.show()
    GameManager.is_paused = true
    get_tree().paused = true

func _continue_after_upgrade() -> void:
    GameManager.is_paused = false
    get_tree().paused = false
    upgrade_menu.hide()
    if GameManager.current_level <= 10:
        get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % GameManager.current_level)
    else:
        get_tree().change_scene_to_file("res://scenes/Victory.tscn")
    if GameManager.current_level <= 10:
        get_tree().change_scene_to_file("res://scenes/Level%d.tscn" % GameManager.current_level)
    else:
        get_tree().change_scene_to_file("res://scenes/Victory.tscn")

func _on_player_died() -> void:
    if GameManager.checkpoint_level == GameManager.current_level and GameManager.checkpoint_position != Vector2.ZERO:
        player.global_position = GameManager.checkpoint_position
        player.velocity = Vector2.ZERO
        player.health = player.max_health
        player.invulnerable = true
        GameManager.health = player.health
        GameManager.health_changed.emit(player.health)
        var respawn_timer: SceneTreeTimer = get_tree().create_timer(RunnerPlayer.INVULNERABLE_TIME if false else 1.5)
        respawn_timer.timeout.connect(player._clear_invulnerability)
        return
    GameManager.is_paused = false
    get_tree().paused = false
    get_tree().call_deferred("change_scene_to_file", "res://scenes/GameOver.tscn")
