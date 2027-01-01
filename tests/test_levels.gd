extends RefCounted

## Checks the level list, its scenes and the rating.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_stars_follow_thresholds() -> bool:
	var info: LevelInfo = LevelInfo.new("x", "X", 0, 4, 8, Color.WHITE, Color.WHITE, "")
	var stars: Array[int] = [info.get_stars(0), info.get_stars(1), info.get_stars(4), info.get_stars(8)]
	return _assert_true(stars == [0, 1, 2, 3], "Stars must rise at the thresholds")


func test_every_level_is_complete() -> bool:
	var ids: Dictionary[String, bool] = {}
	for info: LevelInfo in LevelCatalog.create_levels():
		if not _assert_true(not ids.has(info.id), "Level ids must be unique: %s" % info.id):
			return false
		ids[info.id] = true
		if not _assert_true(LevelRoutes.ROUTES.has(info.id), "Test route is missing: %s" % info.id):
			return false
		var scene: PackedScene = load(info.get_scene_path()) as PackedScene
		if not _assert_true(scene != null, "Level scene is missing: %s" % info.id) or not _check_scene(info, scene):
			return false
	return true


## Two pickups may offer a choice, but a whole column of them would block the way.
## Only the shrinking pickup in the mouth of a tight passage sits in the way on purpose,
## so that nobody gets stuck there after growing.
func test_power_ups_can_be_avoided() -> bool:
	for info: LevelInfo in LevelCatalog.create_levels():
		var level: Level = (load(info.get_scene_path()) as PackedScene).instantiate() as Level
		var spots: Array[Vector2] = []
		for pickup: Node in level.get_node("Pickups").get_children():
			if pickup is PowerUpPickup and not pickup.name.begins_with("TunnelShrink"):
				spots.append((pickup as PowerUpPickup).position)
		level.free()
		for spot: Vector2 in spots:
			var neighbours: Array[Vector2] = spots.filter(func(other: Vector2) -> bool: return absf(other.x - spot.x) < 120.0)
			if not _assert_true(neighbours.size() <= 2 and absf(spot.y - 345.0) > 100.0, "Power-up blocks the way in %s at %s" % [info.id, spot]):
				return false
	return true


## The switch must come early enough to react, and the gate must already be in view by then.
func test_switches_leave_time_to_react() -> bool:
	for info: LevelInfo in LevelCatalog.create_levels():
		var level: Level = (load(info.get_scene_path()) as PackedScene).instantiate() as Level
		var is_fair: bool = true
		for gate: Node in level.find_children("Gate*", "", true, false):
			var distance: float = -(gate as SwitchGate).switch_offset.x
			is_fair = is_fair and distance >= 350.0 and distance <= 700.0
		level.free()
		if not _assert_true(is_fair, "A switch is too close to or too far from its gate: %s" % info.id):
			return false
	return true


## A gate is closed again after a restart, so the way back in must lie before its switch.
func test_no_checkpoint_between_switch_and_gate() -> bool:
	for info: LevelInfo in LevelCatalog.create_levels():
		var level: Level = (load(info.get_scene_path()) as PackedScene).instantiate() as Level
		var is_trapped: bool = false
		for gate: Node in level.find_children("Gate*", "", true, false):
			var gate_x: float = (gate as SwitchGate).position.x
			var switch_x: float = gate_x + (gate as SwitchGate).switch_offset.x
			for checkpoint: Node2D in level.get_node("Checkpoints").get_children():
				is_trapped = is_trapped or (checkpoint.position.x > switch_x - 100.0 and checkpoint.position.x < gate_x)
		level.free()
		if not _assert_true(not is_trapped, "A checkpoint would lock players in: %s" % info.id):
			return false
	return true


## The view must never show the end of the terrain, neither sideways nor above the ceiling.
func test_terrain_fills_the_view() -> bool:
	for info: LevelInfo in LevelCatalog.create_levels():
		var level: Level = (load(info.get_scene_path()) as PackedScene).instantiate() as Level
		var bounds: Rect2 = Rect2((level.get_node("Start") as Node2D).position, Vector2.ZERO)
		for block: Node in level.get_node("Terrain").get_children():
			for shape: Node in block.get_children():
				if shape is CollisionPolygon2D:
					for point: Vector2 in (shape as CollisionPolygon2D).polygon:
						bounds = bounds.expand((block as Node2D).position + point)
		var left: float = (level.get_node("Start") as Node2D).position.x + Game.SPAWN_OFFSET - Game.VIEW_SIZE.x / 2.0
		var right: float = (level.get_node("Exit") as Node2D).position.x - Game.EXIT_OFFSET + Game.VIEW_SIZE.x / 2.0
		level.free()
		var top: float = Game.CAMERA_Y - Game.VIEW_SIZE.y / 2.0
		var is_filled: bool = bounds.position.x <= left and bounds.end.x >= right and bounds.position.y <= top and bounds.end.y >= top + Game.VIEW_SIZE.y
		if not _assert_true(is_filled, "The view shows the end of the terrain in %s" % info.id):
			return false
	return true


func _check_scene(info: LevelInfo, scene: PackedScene) -> bool:
	var level: Level = scene.instantiate() as Level
	var start_x: float = (level.get_node("Start") as Node2D).position.x
	var exit_x: float = (level.get_node("Exit") as Node2D).position.x
	var flyers: int = 1
	for pickup: Node in level.get_node("Pickups").get_children():
		if pickup is ClonePickup:
			flyers += (pickup as ClonePickup).clone_count
	var last_x: float = start_x
	var is_ordered: bool = true
	for checkpoint: Node2D in level.get_node("Checkpoints").get_children():
		is_ordered = is_ordered and checkpoint.position.x > last_x
		last_x = checkpoint.position.x
	level.free()
	return (
		_assert_true(is_ordered and exit_x > last_x, "Start, checkpoints and exit must be in order: %s" % info.id)
		and _assert_true(info.two_star_count < info.three_star_count and info.three_star_count <= flyers, "Three stars must be possible: %s" % info.id)
	)
