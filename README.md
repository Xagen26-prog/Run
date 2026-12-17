# RUN — 2D Endless Runner

Проект на Godot 4.x / GDScript для Android.

## Запуск
1. Откройте `project.godot` в Godot 4.3 или новее.
2. Запустите главную сцену `res://scenes/Main.tscn`.
3. Управление: тап/пробел — прыжок; свайп вниз/S — подкат; свайп вправо в воздухе/D — рывок (после открытия).

## Сборка Android
Workflow `.github/workflows/build_android.yml` собирает debug APK на push/PR и release APK по тегу `v*`. Для подписанного release добавьте GitHub Secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

## Текущий статус
Основа проекта и первый игровой вертикальный срез. Контент следующих биомов и боссов добавляется итерациями; неиспользуемые механики не считаются реализованными.
