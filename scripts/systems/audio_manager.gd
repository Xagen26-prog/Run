extends Node
class_name RunAudioManager

signal music_changed(track_name: String)

const SAMPLE_RATE: float = 22050.0
const BUFFER_SECONDS: float = 0.45
const NOTE_SECONDS: float = 0.36
const BASE_GAIN: float = 0.055
const INTENSE_GAIN: float = 0.095
const SCALE_NOTES: Array[float] = [220.0, 261.63, 293.66, 329.63, 392.0, 440.0, 392.0, 329.63]

var music_player: AudioStreamPlayer
var generator: AudioStreamGenerator
var playback: AudioStreamGeneratorPlayback
var active_track: String = ""
var phase: float = 0.0
var note_clock: float = 0.0
var note_index: int = 0
var biome_offset: int = 0
var mix_gain: float = BASE_GAIN
var target_gain: float = BASE_GAIN
var sfx_player: AudioStreamPlayer
var sfx_generator: AudioStreamGenerator
var sfx_playback: AudioStreamGeneratorPlayback
var sfx_frequency: float = 440.0
var sfx_remaining: float = 0.0
var sfx_phase: float = 0.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var settings: ConfigFile = ConfigFile.new()
    settings.load("user://run_settings.cfg")
    var saved_volume: float = float(settings.get_value("audio", "master", 0.8))
    var master_bus: int = AudioServer.get_bus_index("Master")
    if master_bus >= 0:
        AudioServer.set_bus_mute(master_bus, saved_volume <= 0.001)
        AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(saved_volume, 0.001)))
    music_player = AudioStreamPlayer.new()
    music_player.bus = "Master"
    add_child(music_player)
    sfx_player = AudioStreamPlayer.new()
    add_child(sfx_player)

func _process(delta: float) -> void:
    if playback != null:
        _fill_music_buffer(delta)
    if sfx_playback != null:
        _fill_sfx_buffer()

func _fill_music_buffer(delta: float) -> void:
    note_clock += delta
    if note_clock >= NOTE_SECONDS:
        note_clock = 0.0
        note_index = (note_index + 1) % SCALE_NOTES.size()
    mix_gain = lerpf(mix_gain, target_gain, minf(delta * 2.0, 1.0))
    var frames_available: int = playback.get_frames_available()
    for frame_index: int in range(frames_available):
        var frequency: float = SCALE_NOTES[(note_index + biome_offset) % SCALE_NOTES.size()]
        var sample: float = sin(phase * TAU) * mix_gain
        sample += sin(phase * TAU * 0.5) * mix_gain * 0.35
        phase = fmod(phase + frequency / SAMPLE_RATE, 1.0)
        playback.push_frame(Vector2(sample, sample))

func start_biome_music(biome_index: int) -> void:
    biome_offset = posmod(biome_index, SCALE_NOTES.size())
    active_track = "biome_%d" % biome_index
    generator = AudioStreamGenerator.new()
    generator.mix_rate = SAMPLE_RATE
    generator.buffer_length = BUFFER_SECONDS
    music_player.stream = generator
    music_player.volume_db = 0.0
    music_player.play()
    playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback
    music_changed.emit(active_track)

func set_intensity(intensity: float) -> void:
    target_gain = INTENSE_GAIN if intensity > 1.0 else BASE_GAIN

func stop_music() -> void:
    music_player.stop()
    playback = null
    active_track = ""

func play_sfx(effect_name: String) -> void:
    match effect_name:
        "jump":
            sfx_frequency = 520.0
            sfx_remaining = 0.12
        "stomp":
            sfx_frequency = 180.0
            sfx_remaining = 0.16
        "coin":
            sfx_frequency = 880.0
            sfx_remaining = 0.1
        "hit":
            sfx_frequency = 110.0
            sfx_remaining = 0.2
        "boss":
            sfx_frequency = 72.0
            sfx_remaining = 0.5
        _:
            return
    sfx_generator = AudioStreamGenerator.new()
    sfx_generator.mix_rate = SAMPLE_RATE
    sfx_generator.buffer_length = 0.25
    sfx_player.stream = sfx_generator
    sfx_player.play()
    sfx_playback = sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
    sfx_phase = 0.0

func _fill_sfx_buffer() -> void:
    var frames_available: int = sfx_playback.get_frames_available()
    for frame_index: int in range(frames_available):
        if sfx_remaining <= 0.0:
            sfx_playback.push_frame(Vector2.ZERO)
            continue
        var envelope: float = minf(sfx_remaining * 12.0, 1.0)
        var sample: float = sin(sfx_phase * TAU) * envelope * 0.13
        sfx_phase = fmod(sfx_phase + sfx_frequency / SAMPLE_RATE, 1.0)
        sfx_remaining -= 1.0 / SAMPLE_RATE
        sfx_playback.push_frame(Vector2(sample, sample))
