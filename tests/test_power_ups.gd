extends RefCounted

## Unit tests for size and tempo power-ups.

const DELTA: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_starts_at_normal_size_and_tempo() -> bool:
	var state: PowerUpState = PowerUpState.new()
	return _assert_true(is_equal_approx(state.get_size_scale(), 1.0), "Size must start at normal") and _assert_true(is_equal_approx(state.get_tempo_scale(), 1.0), "Tempo must start at normal")


func test_opposite_power_ups_cancel_out() -> bool:
	var state: PowerUpState = PowerUpState.new()
	state.apply(PowerUpState.Type.GROW)
	state.apply(PowerUpState.Type.FASTER)
	var changed: bool = _assert_true(state.get_size_scale() > 1.0 and state.get_tempo_scale() > 1.0, "Growing and speeding up must raise the scales")
	state.apply(PowerUpState.Type.SHRINK)
	state.apply(PowerUpState.Type.SLOWER)
	return changed and _assert_true(state.size_level == 0 and state.tempo_level == 0, "Opposites must lead back to normal")


func test_levels_are_limited() -> bool:
	var state: PowerUpState = PowerUpState.new()
	for i: int in 3:
		state.apply(PowerUpState.Type.SHRINK)
		state.apply(PowerUpState.Type.FASTER)
	return _assert_true(state.size_level == -1 and state.tempo_level == 1, "Repeated power-ups must stop at the last level")


func test_reset_returns_to_normal() -> bool:
	var state: PowerUpState = PowerUpState.new()
	state.apply(PowerUpState.Type.GROW)
	state.apply(PowerUpState.Type.SLOWER)
	state.reset()
	return _assert_true(state.size_level == 0 and state.tempo_level == 0, "Reset must clear both levels")


func test_tempo_changes_only_forward_speed() -> bool:
	var normal: FlightModel = FlightModel.new(FlightSettings.new())
	var fast: FlightModel = FlightModel.new(FlightSettings.new())
	fast.tempo_scale = 1.35
	var normal_velocity: Vector2 = Vector2.ZERO
	var fast_velocity: Vector2 = Vector2.ZERO
	for i: int in 120:
		normal_velocity = normal.step(normal_velocity, true, false, DELTA)
		fast_velocity = fast.step(fast_velocity, true, false, DELTA)
	return _assert_true(is_equal_approx(fast_velocity.x, normal_velocity.x * 1.35), "Tempo must scale forward speed") and _assert_true(is_equal_approx(fast_velocity.y, normal_velocity.y), "Tempo must not change the climb")
