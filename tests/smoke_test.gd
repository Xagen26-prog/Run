extends Node

const SCENE_PATHS: Array[String] = [
    "res://scenes/Level1.tscn",
    "res://scenes/Level2.tscn",
    "res://scenes/Level3.tscn",
    "res://scenes/Level4.tscn",
    "res://scenes/Level5.tscn",
    "res://scenes/Level6.tscn",
    "res://scenes/Level7.tscn",
    "res://scenes/Level8.tscn",
    "res://scenes/Level9.tscn",
    "res://scenes/Level10.tscn",
    "res://scenes/EnemySlime.tscn",
    "res://scenes/EnemyBeetle.tscn",
    "res://scenes/EnemyBee.tscn",
    "res://scenes/EnemySpikeTurtle.tscn",
    "res://scenes/EnemyPlant.tscn",
    "res://scenes/enemies/SandScorpion.tscn",
    "res://scenes/enemies/DuneMimic.tscn",
    "res://scenes/enemies/DustMoth.tscn",
    "res://scenes/enemies/SandShark.tscn",
    "res://scenes/enemies/CactusTurret.tscn",
    "res://scenes/enemies/CaveBat.tscn",
    "res://scenes/enemies/CaveWisp.tscn",
    "res://scenes/enemies/StalactiteBug.tscn",
    "res://scenes/enemies/StoneSentinel.tscn",
    "res://scenes/enemies/CrystalCrawler.tscn",
    "res://scenes/enemies/FrostWolf.tscn",
    "res://scenes/enemies/GlacierCrab.tscn",
    "res://scenes/enemies/IceGolem.tscn",
    "res://scenes/enemies/FrostTurret.tscn",
    "res://scenes/enemies/SnowOwl.tscn",
    "res://scenes/enemies/FireSlime.tscn",
    "res://scenes/enemies/MagmaGolem.tscn",
    "res://scenes/enemies/LavaBat.tscn",
    "res://scenes/enemies/AshPhantom.tscn",
    "res://scenes/enemies/FireTurret.tscn",
    "res://scenes/enemies/GearGuard.tscn",
    "res://scenes/enemies/BladeHound.tscn",
    "res://scenes/enemies/ClockworkBee.tscn",
    "res://scenes/enemies/TrapMimic.tscn",
    "res://scenes/enemies/IronSentinel.tscn",
    "res://scenes/enemies/AbyssEel.tscn",
    "res://scenes/enemies/CoralCrawler.tscn",
    "res://scenes/enemies/PufferFish.tscn",
    "res://scenes/enemies/ReefJelly.tscn",
    "res://scenes/enemies/InkTurret.tscn",
    "res://scenes/enemies/CloudRay.tscn",
    "res://scenes/enemies/WindSprite.tscn",
    "res://scenes/enemies/StormHawk.tscn",
    "res://scenes/enemies/SkyGolem.tscn",
    "res://scenes/enemies/GustTurret.tscn",
    "res://scenes/enemies/GlitchBug.tscn",
    "res://scenes/enemies/PixelSlime.tscn",
    "res://scenes/enemies/DataWraith.tscn",
    "res://scenes/enemies/PortalMimic.tscn",
    "res://scenes/enemies/VirusDrone.tscn",
    "res://scenes/enemies/UFO.tscn",
    "res://scenes/enemies/SpaceJelly.tscn",
    "res://scenes/enemies/AsteroidCrab.tscn",
    "res://scenes/enemies/GravityOrb.tscn",
    "res://scenes/enemies/LaserDrone.tscn",
    "res://scenes/KingSlime.tscn",
    "res://scenes/bosses/Sandworm.tscn",
    "res://scenes/bosses/CaveGolem.tscn",
    "res://scenes/bosses/IceQueen.tscn",
    "res://scenes/bosses/MagmaTitan.tscn",
    "res://scenes/bosses/ClockworkKnight.tscn",
    "res://scenes/bosses/Kraken.tscn",
    "res://scenes/bosses/StormEagle.tscn",
    "res://scenes/bosses/VirusCore.tscn",
    "res://scenes/bosses/CosmicEmperor.tscn",
    "res://scenes/MainMenu.tscn",
    "res://scenes/HUD.tscn",
    "res://scenes/UpgradeMenu.tscn",
    "res://scenes/GameOver.tscn",
    "res://scenes/Victory.tscn"
]

func _ready() -> void:
    call_deferred("_run_smoke_tests")

func _run_smoke_tests() -> void:
    var failed: int = 0
    var game_manager: Node = get_tree().root.get_node_or_null("GameManager")
    if game_manager == null:
        push_error("Smoke test: автозагрузка GameManager недоступна")
        get_tree().quit(1)
        return
    for scene_path: String in SCENE_PATHS:
        var packed_scene: PackedScene = load(scene_path) as PackedScene
        if packed_scene == null:
            push_error("Smoke test: не удалось загрузить сцену: " + scene_path)
            failed += 1
            continue
        var instance: Node = packed_scene.instantiate()
        if scene_path.begins_with("res://scenes/Level"):
            var level_number: int = int(scene_path.get_file().trim_prefix("Level").trim_suffix(".tscn"))
            game_manager.set("current_level", level_number)
            get_tree().root.add_child(instance)
            await get_tree().process_frame
            await get_tree().process_frame
            if instance.get_node_or_null("Player") == null:
                push_error("В уровне нет Player: " + scene_path)
                failed += 1
            if instance.get_node_or_null("Boss") == null:
                push_error("В уровне нет Boss: " + scene_path)
                failed += 1
            if instance.get_node_or_null("HUD") == null:
                push_error("В уровне нет HUD: " + scene_path)
                failed += 1

            var ground_segments: int = 0
            var air_platforms: int = 0
            var stone_blocks: int = 0
            for child: Node in instance.get_children():
                if child.name.begins_with("GroundSegment"):
                    ground_segments += 1
                elif child.name.begins_with("AirPlatform"):
                    air_platforms += 1
                elif child.name.begins_with("StoneBlock"):
                    stone_blocks += 1
            if ground_segments < 6 or air_platforms < 16 or stone_blocks < 12:
                push_error("Не хватает геометрии уровня: " + scene_path)
                failed += 1
            if get_tree().get_nodes_in_group("enemies").size() < 25:
                push_error("На уровне недостаточно врагов: " + scene_path)
                failed += 1

            var player: Node2D = instance.get_node("Player") as Node2D
            var camera: Camera2D = player.get_node("Camera2D") as Camera2D
            player.global_position.y = 300.0
            instance.call("_process", 0.016)
            if not is_equal_approx(camera.global_position.y, 490.0):
                push_error("Камера следует за прыжком по вертикали: " + scene_path)
                failed += 1

            player.global_position.x = 19001.0
            instance.call("_process", 0.016)
            var boss: Node = instance.get_node("Boss")
            if not bool(boss.get("visible")):
                push_error("Босс не появляется в арене: " + scene_path)
                failed += 1
            var boss_health: int = int(boss.get("health"))
            boss.set("vulnerable", true)
            var hit_result: Variant = boss.call("take_stomp")
            if not bool(hit_result) or int(boss.get("health")) != boss_health - 1:
                push_error("Босс не получает урон: " + scene_path)
                failed += 1

            get_tree().root.remove_child(instance)
            instance.free()
            await get_tree().process_frame
        else:
            instance.free()
    if failed > 0:
        push_error("Проверка сцен завершилась с ошибками: %d" % failed)
        get_tree().quit(1)
        return
    print("Smoke test OK: проверено сцен: %d" % SCENE_PATHS.size())
    get_tree().quit(0)
