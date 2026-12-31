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
	var first: bool = save.record_result("a", 3)
	var worse: bool = save.record_result("a", 2)
	return _assert_true(first and not worse and save.get_best("a") == 3, "The best result must stay") and _assert_true(not save.is_finished("b"), "Unknown levels are not finished")


func test_zero_rescued_does_not_finish() -> bool:
	var save: SaveData = SaveData.new()
	return _assert_true(not save.record_result("a", 0) and not save.is_finished("a"), "Rescuing nobody must not finish a level")


func test_round_trip() -> bool:
	var save: SaveData = SaveData.new()
	save.record_result("a", 7)
	save.music_volume = 0.25
	save.is_fullscreen = true
	var error: Error = save.save_to(PATH)
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return _assert_true(error == OK and loaded.get_best("a") == 7 and is_equal_approx(loaded.music_volume, 0.25) and loaded.is_fullscreen, "Loading must restore everything")


func test_damaged_values_fall_back() -> bool:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("levels", "a", "kaputt")
	config.set_value("settings", "music_volume", 9.0)
	config.set_value("settings", "sfx_volume", "laut")
	config.save(PATH)
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return _assert_true(loaded.get_best("a") == 0 and loaded.music_volume == 1.0 and is_equal_approx(loaded.sfx_volume, 0.8), "Bad values must not break the game")
