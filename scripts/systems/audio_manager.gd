extends Node
class_name RunAudioManager

signal music_changed(track_name: String)
var music_player: AudioStreamPlayer
var active_track: String = ""

func _ready() -> void:
    music_player = AudioStreamPlayer.new()
    music_player.bus = "Master"
    add_child(music_player)

func play_music(track_name: String, stream: AudioStream, fade_seconds: float = 0.4) -> void:
    if active_track == track_name and music_player.playing:
        return
    active_track = track_name
    music_player.stream = stream
    music_player.volume_db = -18.0
    music_player.play()
    var tween: Tween = create_tween()
    tween.tween_property(music_player, "volume_db", 0.0, maxf(fade_seconds, 0.05))
    music_changed.emit(track_name)

func stop_music(fade_seconds: float = 0.35) -> void:
    var tween: Tween = create_tween()
    tween.tween_property(music_player, "volume_db", -40.0, maxf(fade_seconds, 0.05))
    tween.finished.connect(music_player.stop)
    active_track = ""
