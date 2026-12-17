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
            else:
                var player_visual: Sprite2D = instance.get_node("Player/Visual") as Sprite2D
                if player_visual == null or player_visual.texture == null or not player_visual.texture.resource_path.ends_with(".svg"):
                    push_error("Главный персонаж не использует SVG-модель: " + scene_path)
                    failed += 1
            if instance.get_node_or_null("AmbientDust") == null:
                push_error("В уровне отсутствуют фоновые частицы пыли: " + scene_path)
                failed += 1
            if level_number == 1:
                var meadow_enemy_scripts: Dictionary = {
                    "SlimeA": "res://scripts/enemies/slime.gd",
                    "Beetle": "res://scripts/enemies/beetle.gd",
                    "Bee": "res://scripts/enemies/pea_shooter.gd",
                    "SpikeTurtle": "res://scripts/enemies/spike_turtle.gd",
                    "Plant": "res://scripts/enemies/plant.gd"
                }
                for enemy_name: String in meadow_enemy_scripts:
                    var meadow_enemy: Node = instance.get_node_or_null(enemy_name)
                    if meadow_enemy == null:
                        push_error("На первом уровне отсутствует враг " + enemy_name)
                        failed += 1
                        continue
                    var enemy_script: Script = meadow_enemy.get_script() as Script
                    if enemy_script == null or enemy_script.resource_path != meadow_enemy_scripts[enemy_name]:
                        push_error("Неверная роль врага " + enemy_name)
                        failed += 1
                    var enemy_visual: Sprite2D = meadow_enemy.get_node_or_null("Visual") as Sprite2D
                    if enemy_visual == null or enemy_visual.texture == null or not enemy_visual.texture.resource_path.ends_with(".svg"):
                        push_error("Враг не использует отдельную SVG-модель: " + enemy_name)
                        failed += 1
            if instance.get_node_or_null("Boss") == null:
                push_error("В уровне нет Boss: " + scene_path)
                failed += 1
            if instance.get_node_or_null("HUD") == null:
                push_error("В уровне нет HUD: " + scene_path)
                failed += 1
            else:
                var level_hud: RunnerHUD = instance.get_node("HUD") as RunnerHUD
                if level_hud.boss_bar.visible or level_hud.boss_label.visible:
                    push_error("Полоса здоровья босса видна до встречи: " + scene_path)
                    failed += 1
            if instance.get_node_or_null("MidwayCheckpoint") == null:
                push_error("В уровне нет контрольной точки: " + scene_path)
                failed += 1
            else:
                var checkpoint: Node2D = instance.get_node("MidwayCheckpoint") as Node2D
                if checkpoint.global_position.x < 11000.0 or checkpoint.global_position.x > 11800.0:
                    push_error("Контрольная точка находится вне безопасного участка: " + scene_path)
                    failed += 1

            var ground_segments: int = 0
            var air_platforms: int = 0
            var stone_blocks: int = 0
            var spike_traps: int = 0
            var moving_platforms: int = 0
            var spring_pads: int = 0
            var crumble_platforms: int = 0
            var level_enemy_count: int = 0
            for child: Node in instance.get_children():
                if child.name.begins_with("GroundSegment"):
                    ground_segments += 1
                elif child.name.begins_with("AirPlatform"):
                    air_platforms += 1
                elif child.name.begins_with("StoneBlock"):
                    stone_blocks += 1
                elif child.name.begins_with("SpikeTrap"):
                    spike_traps += 1
                elif child.name.begins_with("MovingPlatform"):
                    moving_platforms += 1
                elif child.name.begins_with("SpringPad"):
                    spring_pads += 1
                elif child.name.begins_with("CrumblePlatform"):
                    crumble_platforms += 1
                if child.is_in_group("enemies"):
                    level_enemy_count += 1
            if ground_segments < 6 or air_platforms < 16 or stone_blocks < 12:
                push_error("Не хватает геометрии уровня: " + scene_path)
                failed += 1
            if spike_traps < 5 or moving_platforms < 5 or spring_pads < 5 or crumble_platforms < 5:
                push_error("Не хватает игровых препятствий или способов их преодоления: " + scene_path)
                failed += 1
            if level_enemy_count < 5 or level_enemy_count > 7:
                push_error("Неверное количество врагов для темпа уровня: " + scene_path)
                failed += 1

            # Проверяем, что волны не слиплись и не поставлены в опасные полосы.
            var placed_enemies: Array[Node2D] = []
            for child: Node in instance.get_children():
                if child.is_in_group("enemies") and child is Node2D:
                    placed_enemies.append(child as Node2D)
            placed_enemies.sort_custom(func(a: Node2D, b: Node2D) -> bool:
                return a.global_position.x < b.global_position.x
            )
            var occupied: Array[Vector2] = []
            for enemy: Node2D in placed_enemies:
                if enemy.global_position.x >= 19000.0:
                    push_error("Враг размещён внутри арены босса: " + scene_path)
                    failed += 1
                if not bool(instance.call("_is_enemy_spawn_lane_clear", enemy.global_position.x, enemy.global_position.y, occupied)):
                    push_error("Враг пересекается с опасной геометрией или другой волной: " + scene_path + " x=" + str(enemy.global_position.x) + " y=" + str(enemy.global_position.y) + " occupied=" + str(occupied))
                    failed += 1
                occupied.append(enemy.global_position)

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
            if int(boss.get("collision_layer")) != 0:
                push_error("Босс блокирует автоматическое движение в арене: " + scene_path)
                failed += 1
            if not bool(player.get("arena_mode")) or is_zero_approx(float(player.get("arena_move_direction"))):
                push_error("Игрок не бежит автоматически на арене: " + scene_path)
                failed += 1
            if not bool((instance.get_node("HUD") as RunnerHUD).boss_bar.visible):
                push_error("Полоса здоровья не появилась при встрече с боссом: " + scene_path)
                failed += 1
            if RunnerPlayer.JUMP_VELOCITY > -650.0:
                push_error("Высота прыжка не увеличена: " + scene_path)
                failed += 1
            var boss_health: int = int(boss.get("health"))
            player.global_position = (boss as Node2D).global_position + Vector2(0.0, -100.0)
            player.velocity = Vector2(0.0, 120.0)
            boss.call("_check_stomp_contacts")
            if int(boss.get("health")) != boss_health - 3 or player.velocity.y >= 0.0:
                push_error("Прыжок на голову босса не наносит урон или не отскакивает: " + scene_path)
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
