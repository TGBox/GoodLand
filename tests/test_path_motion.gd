extends RefCounted

## Unit tests for the motion of moving obstacles.

const TRAVEL: Vector2 = Vector2(0.0, 200.0)


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_travels_there_and_back() -> bool:
	return (
		_assert_true(PathMotion.offset_at(TRAVEL, 4.0, 0.0, 0.0).is_equal_approx(Vector2.ZERO), "Motion must begin at the origin")
		and _assert_true(PathMotion.offset_at(TRAVEL, 4.0, 0.0, 2.0).is_equal_approx(TRAVEL), "Half a period must reach the full travel")
		and _assert_true(PathMotion.offset_at(TRAVEL, 4.0, 0.0, 4.0).length() < 0.01, "A full period must return to the origin")
	)


func test_phase_shifts_the_start() -> bool:
	return _assert_true(PathMotion.offset_at(TRAVEL, 4.0, 0.5, 0.0).is_equal_approx(TRAVEL), "Half a phase must begin at the far end")


func test_missing_period_does_not_move() -> bool:
	return _assert_true(PathMotion.offset_at(TRAVEL, 0.0, 0.0, 1.0) == Vector2.ZERO, "A period of zero must not divide by zero")
