extends Control
class_name UpgradeMenu

signal continue_pressed

@onready var coin_label: Label = $Panel/Content/Coins
@onready var heart_button: Button = $Panel/Content/Heart
@onready var magnet_button: Button = $Panel/Content/Magnet
@onready var combo_button: Button = $Panel/Content/Combo
@onready var shield_button: Button = $Panel/Content/Shield
@onready var continue_button: Button = $Panel/Content/Continue

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    heart_button.pressed.connect(_buy_heart)
    magnet_button.pressed.connect(_buy_magnet)
    combo_button.pressed.connect(_buy_combo)
    shield_button.pressed.connect(_buy_shield)
    continue_button.pressed.connect(func() -> void: continue_pressed.emit())
    GameManager.coins_changed.connect(_refresh)
    _refresh(GameManager.coins)

func _buy_heart() -> void:
    UpgradeSystem.purchase("heart")
    _refresh(GameManager.coins)

func _buy_magnet() -> void:
    UpgradeSystem.purchase("magnet")
    _refresh(GameManager.coins)

func _buy_combo() -> void:
    UpgradeSystem.purchase("combo")
    _refresh(GameManager.coins)

func _buy_shield() -> void:
    UpgradeSystem.purchase("shield")
    _refresh(GameManager.coins)

func _refresh(_value: int = 0) -> void:
    coin_label.text = "Монеты: %d" % GameManager.coins
    heart_button.disabled = GameManager.has_upgrade("heart")
    magnet_button.disabled = GameManager.has_upgrade("magnet")
    combo_button.disabled = GameManager.has_upgrade("combo")
    shield_button.disabled = GameManager.has_upgrade("shield")
    heart_button.text = "Сердце — 30"
    magnet_button.text = "Магнит — 45"
    combo_button.text = "Комбо — 35"
    shield_button.text = "Щит — 50"
