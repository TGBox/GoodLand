class_name SaveData
extends RefCounted

## Progress and settings of the player, stored as a plain config file.

const MAX_STARS: int = 3

var music_volume: float = 0.7
var effects_volume: float = 0.8
var is_fullscreen: bool = false

## Best number of rescued flyers and stars by level id.
var _best_rescued: Dictionary[String, int] = {}
var _best_stars: Dictionary[String, int] = {}


static func compute_stars(rescued: int, star_goals: Array[int]) -> int:
	var stars: int = 0
	for goal: int in star_goals:
		if rescued >= goal:
			stars += 1
	return stars


## Keeps the better value of the old and the new result.
func record_result(level_id: String, rescued: int, stars: int) -> void:
	_best_rescued[level_id] = maxi(get_rescued(level_id), rescued)
	_best_stars[level_id] = maxi(get_stars(level_id), stars)


func get_rescued(level_id: String) -> int:
	return _best_rescued.get(level_id, 0)


func get_stars(level_id: String) -> int:
	return _best_stars.get(level_id, 0)


func is_completed(level_id: String) -> bool:
	return get_rescued(level_id) > 0


## The first level is always open, every other one needs its predecessor.
func is_unlocked(level_index: int) -> bool:
	return level_index == 0 or is_completed(LevelCatalog.get_id(level_index - 1))


## A missing or damaged file leaves the defaults in place.
func load_from(path: String) -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return
	music_volume = _read_volume(file, "music_volume", music_volume)
	effects_volume = _read_volume(file, "effects_volume", effects_volume)
	is_fullscreen = file.get_value("settings", "is_fullscreen", is_fullscreen) == true
	for index: int in LevelCatalog.get_count():
		var level_id: String = LevelCatalog.get_id(index)
		var rescued: int = _read_count(file, "rescued", level_id)
		if rescued > 0:
			record_result(level_id, rescued, mini(_read_count(file, "stars", level_id), MAX_STARS))


func save_to(path: String) -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.set_value("settings", "music_volume", music_volume)
	file.set_value("settings", "effects_volume", effects_volume)
	file.set_value("settings", "is_fullscreen", is_fullscreen)
	for level_id: String in _best_rescued:
		file.set_value("rescued", level_id, get_rescued(level_id))
		file.set_value("stars", level_id, get_stars(level_id))
	return file.save(path)


static func _read_volume(file: ConfigFile, key: String, fallback: float) -> float:
	var value: Variant = file.get_value("settings", key, fallback)
	return clampf(value, 0.0, 1.0) if value is float or value is int else fallback


static func _read_count(file: ConfigFile, section: String, key: String) -> int:
	var value: Variant = file.get_value(section, key, 0)
	return maxi(value, 0) if value is int else 0
