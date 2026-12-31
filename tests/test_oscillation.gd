extends RefCounted

## Unit tests for the timing of moving obstacles.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_swing_runs_there_and_back() -> bool:
	return (
		_assert_true(is_zero_approx(Oscillation.swing(0.0, 2.0, 0.0)), "Swing must start at rest")
		and _assert_true(is_equal_approx(Oscillation.swing(1.0, 2.0, 0.0), 1.0), "Half a period must reach the far end")
		and _assert_true(is_zero_approx(Oscillation.swing(2.0, 2.0, 0.0)), "A full period must return")
	)


func test_slam_waits_strikes_and_returns() -> bool:
	return (
		_assert_true(Oscillation.slam(0.2, 1.0, 0.0) == 0.0, "Slam must wait first")
		and _assert_true(is_equal_approx(Oscillation.slam(0.6, 1.0, 0.0), 1.0), "Slam must hold at full travel")
		and _assert_true(Oscillation.slam(0.999, 1.0, 0.0) < 0.01, "Slam must return before the next cycle")
	)


func test_results_stay_in_range() -> bool:
	for i: int in 200:
		for value: float in [Oscillation.swing(i * 0.037, 1.3, 0.2), Oscillation.slam(i * 0.037, 1.3, 0.2)]:
			if not _assert_true(value >= 0.0 and value <= 1.0, "Offsets must stay between 0 and 1"):
				return false
	return _assert_true(Oscillation.slam(1.0, 0.0, 0.0) == 0.0, "A missing period must not divide by zero")
