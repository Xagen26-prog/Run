extends Control
class_name UpgradeMenu

signal continue_pressed

@onready var title_label: Label = $Panel/Title
@onready var coin_label: Label = $Panel/Coins
@onready var double_jump_button: Button = $Panel/DoubleJump
@onready var continue_button: Button = $Panel/Continue

func _ready() -> void:
    double_jump_button.pressed.connect(_buy_double_jump)
    continue_button.pressed.connect(func() -> void: continue_pressed.emit())
    _refresh()

func _buy_double_jump() -> void:
    if not GameManager.has_upgrade("double_jump"):
        return
    _refresh()

func _refresh() -> void:
    coin_label.text = "Монеты: %d" % GameManager.coins
    double_jump_button.text = "Двойной прыжок: " + ("Открыт" if GameManager.has_upgrade("double_jump") else "Закрыт")
