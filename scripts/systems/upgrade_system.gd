extends Node
class_name UpgradeSystem

const PASSIVE_UPGRADES: Dictionary = {
    "heart": {"cost": 30, "title": "Дополнительное сердце"},
    "magnet": {"cost": 45, "title": "Магнит монет"},
    "combo": {"cost": 35, "title": "Усиление комбо"},
    "shield": {"cost": 50, "title": "Стартовый щит"}
}

static func purchase(upgrade_id: String) -> bool:
    if not PASSIVE_UPGRADES.has(upgrade_id):
        return false
    var item: Dictionary = PASSIVE_UPGRADES[upgrade_id]
    var cost: int = int(item["cost"])
    if GameManager.coins < cost:
        return false
    if GameManager.unlocked_upgrades.has(upgrade_id):
        return false
    GameManager.coins -= cost
    GameManager.unlocked_upgrades.append(upgrade_id)
    GameManager.coins_changed.emit(GameManager.coins)
    GameManager.save_game()
    return true
