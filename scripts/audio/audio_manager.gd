extends Node

## Plays effects and per-world music. Everything is computed at runtime.

const MUSIC_BUS: StringName = &"Music"
const EFFECT_BUS: StringName = &"Effects"
const VOICE_COUNT: int = 10
const MUSIC_FADE_TIME: float = 1.5
const SILENT_DB: float = -60.0
## Steps of a pentatonic scale, so a whole swarm entering the exit plays a small tune.
const RESCUE_PITCHES: Array[float] = [1.0, 1.122, 1.26, 1.498, 1.682]
## Shortest gap between two plays of the same effect, so a swarm does not stack up.
const MIN_REPEAT_MSEC: int = 60

var _effects: Dictionary[StringName, AudioStreamWAV] = {}
var _last_played: Dictionary[StringName, int] = {}
var _voices: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _music_streams: Dictionary[int, AudioStreamWAV] = {}
var _music_tasks: Dictionary[int, int] = {}
var _wanted_world: int = -1
var _is_silent: bool = DisplayServer.get_name() == "headless"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in [MUSIC_BUS, EFFECT_BUS]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	apply_volumes()
	if _is_silent:
		return
	for i: int in VOICE_COUNT:
		_voices.append(_create_player(EFFECT_BUS))
	_music_player = _create_player(MUSIC_BUS)
	_create_effects()


func _exit_tree() -> void:
	for world: int in _music_tasks:
		WorkerThreadPool.wait_for_task_completion(_music_tasks[world])


func play(effect: StringName, pitch: float = 1.0) -> void:
	if _is_silent:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_played.get(effect, -MIN_REPEAT_MSEC) < MIN_REPEAT_MSEC:
		return
	_last_played[effect] = now
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			voice.stream = _effects[effect]
			voice.pitch_scale = pitch * randf_range(0.97, 1.03)
			voice.play()
			return


func play_rescue(rescued: int) -> void:
	play(&"rescued", RESCUE_PITCHES[(rescued - 1) % RESCUE_PITCHES.size()])


## Fades to the music of a world as soon as it has been computed.
func play_music(world: int) -> void:
	if _is_silent or world == _wanted_world:
		return
	_wanted_world = world
	if _music_streams.has(world):
		_start_music(world)
	elif not _music_tasks.has(world):
		_music_tasks[world] = WorkerThreadPool.add_task(_compute_music.bind(world))


func apply_volumes() -> void:
	_set_bus_volume(MUSIC_BUS, GameManager.save.music_volume)
	_set_bus_volume(EFFECT_BUS, GameManager.save.sfx_volume)


func _set_bus_volume(bus: StringName, volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, volume <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))


func _create_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _create_effects() -> void:
	_effects[&"flap"] = SoundSynth.create_tone(210.0, 120.0, 0.11, 0.16, 0.8)
	_effects[&"clone"] = SoundSynth.create_chime([329.63, 493.88], 0.07, 0.26)
	_effects[&"power_up"] = SoundSynth.create_chime([392.0, 493.88, 587.33], 0.06, 0.28)
	_effects[&"lost"] = SoundSynth.create_tone(320.0, 70.0, 0.28, 0.35, 0.45)
	_effects[&"failed"] = SoundSynth.create_chime([293.66, 233.08, 174.61], 0.16, 0.3)
	_effects[&"checkpoint"] = SoundSynth.create_chime([440.0, 659.25], 0.12, 0.28)
	_effects[&"rescued"] = SoundSynth.create_tone(200.0, 310.0, 0.2, 0.2)
	_effects[&"finished"] = SoundSynth.create_chime([196.0, 261.63, 329.63, 392.0], 0.13, 0.24)
	_effects[&"bounce"] = SoundSynth.create_tone(120.0, 260.0, 0.18, 0.26)
	_effects[&"rustle"] = SoundSynth.create_tone(300.0, 200.0, 0.16, 0.12, 1.0)
	_effects[&"click"] = SoundSynth.create_tone(480.0, 380.0, 0.07, 0.25)


## Runs on a worker thread.
func _compute_music(world: int) -> void:
	_on_music_ready.call_deferred(world, MusicComposer.create_music(world))


func _on_music_ready(world: int, stream: AudioStreamWAV) -> void:
	WorkerThreadPool.wait_for_task_completion(_music_tasks[world])
	_music_tasks.erase(world)
	_music_streams[world] = stream
	if world == _wanted_world:
		_start_music(world)


func _start_music(world: int) -> void:
	var tween: Tween = create_tween()
	if _music_player.playing:
		tween.tween_property(_music_player, "volume_db", SILENT_DB, MUSIC_FADE_TIME)
	else:
		_music_player.volume_db = SILENT_DB
	tween.tween_callback(_switch_music.bind(world))
	tween.tween_property(_music_player, "volume_db", 0.0, MUSIC_FADE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _switch_music(world: int) -> void:
	_music_player.stream = _music_streams[world]
	_music_player.play()
