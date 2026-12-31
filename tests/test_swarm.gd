extends RefCounted

## Unit tests for the separation of clones in a swarm.

const SPACING: float = 50.0
const PUSH_SPEED: float = 160.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _push(positions: Array[Vector2], index: int) -> Vector2:
	return SwarmModel.separation_velocity(positions, index, SPACING, PUSH_SPEED)


func test_single_flyer_is_not_pushed() -> bool:
	return _assert_true(_push([Vector2(10.0, 20.0)], 0) == Vector2.ZERO, "A lone flyer must keep its flight feel")


func test_distant_clones_are_not_pushed() -> bool:
	return _assert_true(_push([Vector2.ZERO, Vector2(SPACING, 0.0)], 0) == Vector2.ZERO, "Clones with enough space must not push")


func test_close_clones_push_apart() -> bool:
	var positions: Array[Vector2] = [Vector2.ZERO, Vector2(20.0, 0.0)]
	return _assert_true(_push(positions, 0).x < 0.0, "Left clone must move left") and _assert_true(_push(positions, 1).x > 0.0, "Right clone must move right")


func test_clones_on_same_spot_leave_in_different_directions() -> bool:
	var positions: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	var first: Vector2 = _push(positions, 0)
	var second: Vector2 = _push(positions, 1)
	return _assert_true(first.length() > 0.0 and second.length() > 0.0, "Stacked clones must move") and _assert_true(not first.is_equal_approx(second), "Stacked clones must not move together")


func test_push_is_limited() -> bool:
	var positions: Array[Vector2] = [Vector2.ZERO]
	for i: int in 10:
		positions.append(Vector2(5.0, 0.0))
	return _assert_true(_push(positions, 0).length() <= PUSH_SPEED + 0.01, "A dense swarm must not catapult a clone")
