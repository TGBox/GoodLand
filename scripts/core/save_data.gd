class_name SaveData
extends RefCounted

## Progress and settings that survive between sessions.

const LEGACY_SECTION: String = "levels"
## Results are stored per difficulty in sections like "levels_hard".
const DIFFICULTY_SECTION_PREFIX: String = "levels_"
## Older saves have one section that was played at the easy speed.
const LEGACY_DIFFICULTY_ID: String = "easy"
const SETTINGS_SECTION: String = "settings"

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var is_fullscreen: bool = false
var difficulty_id: String = Difficulty.DEFAULT_ID
## Opens every level for testing.
var is_dev_mode: bool = false

## Best number of rescued flyers per level id, grouped by difficulty id. A missing entry means not finished yet.
var _best_rescued: Dictionary[String, Dictionary] = {}


## Returns true if this is a new best result.
func record_result(level_id: String, difficulty: String, rescued: int) -> bool:
	if rescued <= get_best(level_id, difficulty):
		return false
	_best_rescued.get_or_add(difficulty, {})[level_id] = rescued
	return true


func get_best(level_id: String, difficulty: String) -> int:
	return _best_rescued.get(difficulty, {}).get(level_id, 0)


## Finishing a level on any difficulty opens the next one.
func is_finished(level_id: String) -> bool:
	for difficulty: String in _best_rescued:
		if get_best(level_id, difficulty) > 0:
			return true
	return false


func clear_progress() -> void:
	_best_rescued.clear()


func save_to(path: String) -> Error:
	var config: ConfigFile = ConfigFile.new()
	for difficulty: String in _best_rescued:
		for level_id: String in _best_rescued[difficulty]:
			config.set_value(DIFFICULTY_SECTION_PREFIX + difficulty, level_id, _best_rescued[difficulty][level_id])
	config.set_value(SETTINGS_SECTION, "difficulty", difficulty_id)
	config.set_value(SETTINGS_SECTION, "is_dev_mode", is_dev_mode)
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
	_load_results(config, LEGACY_SECTION, LEGACY_DIFFICULTY_ID)
	for section: String in config.get_sections():
		if section.begins_with(DIFFICULTY_SECTION_PREFIX):
			_load_results(config, section, section.trim_prefix(DIFFICULTY_SECTION_PREFIX))
	var dev_mode: Variant = config.get_value(SETTINGS_SECTION, "is_dev_mode", is_dev_mode)
	if dev_mode is bool:
		is_dev_mode = dev_mode
	var difficulty: Variant = config.get_value(SETTINGS_SECTION, "difficulty", difficulty_id)
	if difficulty is String:
		difficulty_id = difficulty
	music_volume = _read_volume(config, "music_volume", music_volume)
	sfx_volume = _read_volume(config, "sfx_volume", sfx_volume)
	var fullscreen: Variant = config.get_value(SETTINGS_SECTION, "is_fullscreen", is_fullscreen)
	if fullscreen is bool:
		is_fullscreen = fullscreen
	return OK


func _load_results(config: ConfigFile, section: String, difficulty: String) -> void:
	if not config.has_section(section):
		return
	for level_id: String in config.get_section_keys(section):
		var rescued: Variant = config.get_value(section, level_id)
		if rescued is int:
			record_result(level_id, difficulty, rescued)


func _read_volume(config: ConfigFile, key: String, default_value: float) -> float:
	var value: Variant = config.get_value(SETTINGS_SECTION, key, default_value)
	if value is float or value is int:
		return clampf(value, 0.0, 1.0)
	return default_value
