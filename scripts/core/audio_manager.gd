extends Node

## Plays effects and music on their own buses, so both volumes can be set separately.

const MUSIC_BUS: StringName = &"Music"
const EFFECTS_BUS: StringName = &"Effects"
const VOICES: int = 10
## A swarm triggers many equal sounds at once. One of them is enough.
const REPEAT_DELAY_MS: int = 55

var _effects: Dictionary[StringName, AudioStreamWAV] = {}
var _last_played: Dictionary[StringName, int] = {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _music_player: AudioStreamPlayer
var _music_task: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in [MUSIC_BUS, EFFECTS_BUS]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i: int in VOICES:
		_voices.append(_create_player(EFFECTS_BUS))
	_music_player = _create_player(MUSIC_BUS)
	_effects = SoundFactory.create_effects()
	_music_task = WorkerThreadPool.add_task(_create_music)


func _exit_tree() -> void:
	for player: AudioStreamPlayer in _voices + [_music_player]:
		player.stop()
	if _music_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_music_task)
		_music_task = -1


func play(effect: StringName, pitch: float = 1.0) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_played.get(effect, -REPEAT_DELAY_MS) < REPEAT_DELAY_MS:
		return
	_last_played[effect] = now
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = _effects[effect]
	voice.pitch_scale = pitch
	voice.play()


## Volume runs from 0 (silent) to 1 (full).
func set_volume(bus: StringName, volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)


func _create_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _create_music() -> void:
	_start_music.call_deferred(SoundFactory.create_music())


func _start_music(stream: AudioStreamWAV) -> void:
	_music_player.stream = stream
	_music_player.play()
