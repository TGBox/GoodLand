extends RefCounted

## Unit tests for progress and settings on disk.

const PATH: String = "user://test_save.cfg"


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_only_better_results_count() -> bool:
	var save: SaveData = SaveData.new()
	var first: bool = save.record_result("a", "normal", 3)
	var worse: bool = save.record_result("a", "normal", 2)
	return _assert_true(first and not worse and save.get_best("a", "normal") == 3, "The best result must stay") and _assert_true(not save.is_finished("b"), "Unknown levels are not finished")


func test_zero_rescued_does_not_finish() -> bool:
	var save: SaveData = SaveData.new()
	return _assert_true(not save.record_result("a", "normal", 0) and not save.is_finished("a"), "Rescuing nobody must not finish a level")


func test_round_trip() -> bool:
	var save: SaveData = SaveData.new()
	save.record_result("a", "normal", 7)
	save.music_volume = 0.25
	save.is_fullscreen = true
	save.difficulty_id = "hard"
	save.is_dev_mode = true
	var error: Error = save.save_to(PATH)
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return _assert_true(error == OK and loaded.get_best("a", "normal") == 7 and is_equal_approx(loaded.music_volume, 0.25) and loaded.is_fullscreen and loaded.difficulty_id == "hard" and loaded.is_dev_mode, "Loading must restore everything")


func test_results_are_kept_per_difficulty() -> bool:
	var save: SaveData = SaveData.new()
	save.record_result("a", "easy", 9)
	var is_new_on_hard: bool = save.record_result("a", "hard", 2)
	return (
		_assert_true(is_new_on_hard and save.get_best("a", "easy") == 9 and save.get_best("a", "hard") == 2, "Difficulties must not share results")
		and _assert_true(save.is_finished("a"), "Any difficulty must finish the level")
	)


func test_old_saves_count_as_easy() -> bool:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("levels", "a", 5)
	config.save(PATH)
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return _assert_true(loaded.get_best("a", "easy") == 5 and loaded.is_finished("a"), "Progress from older versions must survive")


func test_damaged_values_fall_back() -> bool:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("levels", "a", "kaputt")
	config.set_value("settings", "music_volume", 9.0)
	config.set_value("settings", "sfx_volume", "laut")
	config.save(PATH)
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return _assert_true(loaded.get_best("a", "normal") == 0 and loaded.music_volume == 1.0 and is_equal_approx(loaded.sfx_volume, 0.8), "Bad values must not break the game")
