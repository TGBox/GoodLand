extends RefCounted

## Unit tests for the springy plants and where they grow.

const DELTA: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_sprig_bends_away_and_returns() -> bool:
	var sprig: Sprig = Sprig.new(Sprig.Kind.BUSH, Vector2.ZERO, 60.0)
	for i: int in 10:
		sprig.touch(Vector2(-20.0, -40.0), 26.0, Vector2(300.0, 0.0), DELTA)
		sprig.step(DELTA, Vector2.ZERO)
	var is_bent: bool = _assert_true(sprig.bend > 0.1, "A body on the left must bend the sprig to the right")
	for i: int in 240:
		sprig.step(DELTA, Vector2.ZERO)
	return is_bent and _assert_true(absf(sprig.bend) < 0.02, "The sprig must swing back")


func test_vine_keeps_its_length_and_is_pushed() -> bool:
	var vine: Vine = Vine.new(Vector2.ZERO, 150.0, 10.0)
	var farthest: float = 0.0
	for i: int in 60:
		vine.step(DELTA, Vector2.ZERO)
		vine.touch(Vector2(-60.0 + i * 5.0, 100.0), 26.0)
		farthest = maxf(farthest, vine.get_tip().x)
	var is_pushed: bool = _assert_true(farthest > 20.0, "A passing body must push the vine along")
	for i: int in 600:
		vine.step(DELTA, Vector2.ZERO)
	return (
		is_pushed
		and _assert_true(vine.points[0].is_zero_approx(), "The root must stay in place")
		and _assert_true(vine.get_tip().distance_to(Vector2(0.0, 150.0)) < 8.0, "The vine must hang straight again: %s" % vine.get_tip())
	)


func test_updraft_lifts_vine() -> bool:
	var vine: Vine = Vine.new(Vector2.ZERO, 150.0)
	for i: int in 240:
		vine.step(DELTA, Vector2(40.0, -1100.0))
	return _assert_true(vine.get_tip().y < 0.0, "A strong updraft must lift the vine")


## Plants make every level livelier but must never cover what players have to see early.
func test_plants_grow_everywhere_but_keep_dangers_clear() -> bool:
	for info: LevelInfo in LevelCatalog.create_levels():
		var level: Level = (load(info.get_scene_path()) as PackedScene).instantiate() as Level
		var layout: PlantLayout = PlantLayout.new(level)
		level.free()
		var bushes: int = 0
		var vines: int = 0
		var is_clear: bool = true
		for sprig: Sprig in layout.sprigs:
			if sprig.kind == Sprig.Kind.BUSH:
				bushes += 1
				is_clear = is_clear and layout.is_clear(Rect2(sprig.root, Vector2.ZERO).expand(sprig.root + sprig.get_direction() * sprig.length * 0.9))
		for vine: Vine in layout.vines:
			if vine.get_length() >= PlantField.LEAFY_LENGTH:
				vines += 1
				is_clear = is_clear and layout.is_clear(Rect2(vine.points[0], Vector2.ZERO).expand(vine.get_tip()))
				is_clear = is_clear and not layout.is_solid(vine.get_tip())
		print("  %s: %d Buschzweige, %d Lianen, %d Kiesel" % [info.id, bushes, vines, layout.pebbles.size()])
		if not _assert_true(is_clear, "A plant covers something important: %s" % info.id):
			return false
		if not _assert_true(bushes >= 30 and vines >= 10 and layout.pebbles.size() >= 3, "Too few plants: %s" % info.id):
			return false
	return true
