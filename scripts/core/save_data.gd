class_name SaveData
extends RefCounted

## Progress and settings that survive between sessions.

const LEVEL_SECTION: String = "levels"
const SETTINGS_SECTION: String = "settings"

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var is_fullscreen: bool = false

## Best number of rescued flyers per level id. A missing entry means not finished yet.
var _best_rescued: Dictionary[String, int] = {}


## Returns true if this is a new best result.
func record_result(level_id: String, rescued: int) -> bool:
	if rescued <= get_best(level_id):
		return false
	_best_rescued[level_id] = rescued
	return true


func get_best(level_id: String) -> int:
	return _best_rescued.get(level_id, 0)


func is_finished(level_id: String) -> bool:
	return get_best(level_id) > 0


func clear_progress() -> void:
	_best_rescued.clear()


func save_to(path: String) -> Error:
	var config: ConfigFile = ConfigFile.new()
	for level_id: String in _best_rescued:
		config.set_value(LEVEL_SECTION, level_id, _best_rescued[level_id])
	config.set_value(SETTINGS_SECTION, "music_volume", music_volume)
	config.set_value(SETTINGS_SECTION, "sfx_volume", sfx_volume)
	config.set_value(SETTINGS_SECTION, "is_fullscreen", is_fullscreen)
	return config.save(path)


## Keeps the defaults for everything that is missing or has the wrong type.
func load_from(path: String) -> Error:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(path)
	if error != OK:
		return error
	_best_rescued.clear()
	if config.has_section(LEVEL_SECTION):
		for level_id: String in config.get_section_keys(LEVEL_SECTION):
			var rescued: Variant = config.get_value(LEVEL_SECTION, level_id)
			if rescued is int and rescued > 0:
				_best_rescued[level_id] = rescued
	music_volume = _read_volume(config, "music_volume", music_volume)
	sfx_volume = _read_volume(config, "sfx_volume", sfx_volume)
	var fullscreen: Variant = config.get_value(SETTINGS_SECTION, "is_fullscreen", is_fullscreen)
	if fullscreen is bool:
		is_fullscreen = fullscreen
	return OK


func _read_volume(config: ConfigFile, key: String, default_value: float) -> float:
	var value: Variant = config.get_value(SETTINGS_SECTION, key, default_value)
	if value is float or value is int:
		return clampf(value, 0.0, 1.0)
	return default_value
