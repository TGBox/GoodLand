extends RefCounted

## Checks that every level in the catalog can be loaded and is complete.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_all_levels_are_complete() -> bool:
	var ok: bool = true
	for index: int in LevelCatalog.get_count():
		ok = _check_level(LevelCatalog.get_scene_path(index)) and ok
	return ok


func _check_level(path: String) -> bool:
	if not _assert_true(ResourceLoader.exists(path), "%s must exist" % path):
		return false
	var level: Level = (load(path) as PackedScene).instantiate() as Level
	if not _assert_true(level != null, "%s must have a Level root" % path):
		return false
	var start_x: float = (level.get_node("Start") as Node2D).position.x
	var goal_x: float = (level.get_node("Goal") as Node2D).position.x
	var clone_total: int = 1
	for pickup: Pickup in level.get_pickups():
		if pickup is ClonePickup:
			clone_total += (pickup as ClonePickup).clone_count
	var last_x: float = start_x
	var in_order: bool = true
	for checkpoint: Checkpoint in level.get_checkpoints():
		in_order = in_order and checkpoint.position.x > last_x
		last_x = checkpoint.position.x
	var goals: Array[int] = level.star_goals
	var ok: bool = (
		_assert_true(in_order and last_x < goal_x, "%s: checkpoints must lie in order before the goal" % path)
		and _assert_true(goals.size() == 3 and goals[0] >= 1 and goals[0] < goals[1] and goals[1] < goals[2], "%s: star goals must rise" % path)
		and _assert_true(goals[2] <= clone_total, "%s: three stars must be reachable" % path)
	)
	level.free()
	return ok
