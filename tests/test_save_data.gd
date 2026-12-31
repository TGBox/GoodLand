extends RefCounted

## Unit tests for progress, stars and the save file.

const PATH: String = "user://test_save.cfg"


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_stars_follow_the_goals() -> bool:
	var goals: Array[int] = [1, 4, 7]
	return (
		_assert_true(SaveData.compute_stars(0, goals) == 0, "Nobody rescued must give no star")
		and _assert_true(SaveData.compute_stars(4, goals) == 2, "Reaching the second goal must give two stars")
		and _assert_true(SaveData.compute_stars(20, goals) == 3, "Three stars are the maximum")
	)


func test_levels_unlock_in_order() -> bool:
	var save: SaveData = SaveData.new()
	var before: bool = _assert_true(save.is_unlocked(0) and not save.is_unlocked(1), "Only the first level must be open")
	save.record_result(LevelCatalog.get_id(0), 1, 1)
	return before and _assert_true(save.is_unlocked(1) and not save.is_unlocked(2), "One rescued flyer must open the next level")


func test_worse_result_keeps_the_best() -> bool:
	var save: SaveData = SaveData.new()
	save.record_result("level_01", 6, 2)
	save.record_result("level_01", 2, 1)
	return _assert_true(save.get_rescued("level_01") == 6 and save.get_stars("level_01") == 2, "The best result must stay")


func test_save_and_load_round_trip() -> bool:
	var save: SaveData = SaveData.new()
	save.record_result("level_02", 5, 2)
	save.music_volume = 0.25
	save.is_fullscreen = true
	var is_saved: bool = save.save_to(PATH) == OK
	var loaded: SaveData = SaveData.new()
	loaded.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return (
		_assert_true(is_saved, "Saving must succeed")
		and _assert_true(loaded.get_rescued("level_02") == 5 and loaded.get_stars("level_02") == 2, "Progress must survive")
		and _assert_true(is_equal_approx(loaded.music_volume, 0.25) and loaded.is_fullscreen, "Settings must survive")
	)


func test_damaged_values_fall_back() -> bool:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("[settings]\nmusic_volume=\"laut\"\neffects_volume=9.0\n[rescued]\nlevel_01=-4\nlevel_02=\"x\"\n")
	file.close()
	var save: SaveData = SaveData.new()
	save.load_from(PATH)
	DirAccess.remove_absolute(PATH)
	return (
		_assert_true(is_equal_approx(save.music_volume, SaveData.new().music_volume), "Text must not become a volume")
		and _assert_true(is_equal_approx(save.effects_volume, 1.0), "Volumes must be limited")
		and _assert_true(not save.is_completed("level_01") and not save.is_completed("level_02"), "Invalid results must be ignored")
	)
