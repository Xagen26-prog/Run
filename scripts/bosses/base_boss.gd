extends CharacterBody2D
class_name BaseBoss

signal health_changed(current: int, maximum: int)
signal attack_telegraphed(attack_name: String)
signal defeated

const GRAVITY: float = 1400.0
const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/BossDeathBurst.tscn")
@export var boss_name: String = "Босс"
@export var max_health: int = 12
@export var attack_interval: float = 2.0

@onready var visual: Node2D = $Visual

var health: int
var phase: int = 1
var vulnerable: bool = false
var attack_timer: float = 0.0
var alive: bool = true
var hit_cooldown: float = 0.0

func _ready() -> void:
    health = max_health
    add_to_group("bosses")
    health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
    hit_cooldown = maxf(hit_cooldown - delta, 0.0)
    if not alive:
        return
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    _boss_ai(delta)
    move_and_slide()

func _boss_ai(_delta: float) -> void:
    pass

func take_stomp() -> bool:
    if not vulnerable or not alive or hit_cooldown > 0.0:
        return false
    hit_cooldown = 0.45
    health = maxi(health - 1, 0)
    health_changed.emit(health, max_health)
    visual.modulate = Color(1.0, 0.82, 0.45, 1.0)
    if health <= 0:
        alive = false
        AudioManager.play_sfx("boss")
        var burst: BossDeathBurst = DEATH_BURST_SCENE.instantiate() as BossDeathBurst
        get_tree().current_scene.add_child(burst)
        burst.global_position = global_position
        var death_tween: Tween = create_tween()
        death_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
        death_tween.tween_property(visual, "scale", Vector2(1.6, 0.15), 0.28)
        death_tween.tween_callback(queue_free)
        Engine.time_scale = 0.25
        var finale_timer: SceneTreeTimer = get_tree().create_timer(0.5, true, false, true)
        finale_timer.timeout.connect(func() -> void: Engine.time_scale = 1.0)
        var players: Array[Node] = get_tree().get_nodes_in_group("player")
        if not players.is_empty():
            var player: Node = players[0]
            var camera: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
            if camera != null:
                camera.offset = Vector2(18.0, 0.0)
                var shake_tween: Tween = camera.create_tween()
                shake_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
                shake_tween.tween_property(camera, "offset", Vector2.ZERO, 0.35)
        defeated.emit()
    return true

func open_weakness(duration: float = 1.0) -> void:
    vulnerable = true
    visual.modulate = Color(1.0, 0.72, 0.25, 1.0)
    var timer: SceneTreeTimer = get_tree().create_timer(duration)
    timer.timeout.connect(_close_weakness)

func _close_weakness() -> void:
    vulnerable = false
    if is_instance_valid(visual):
        visual.modulate = Color.WHITE
