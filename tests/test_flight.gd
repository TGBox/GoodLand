extends RefCounted

## Unit tests for the one-button flight model and the scrolling rules.

const DELTA: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## Returns the total displacement after flying or falling for the given time.
func _simulate(model: FlightModel, start_velocity: Vector2, is_flying: bool, seconds: float) -> Vector2:
	var velocity: Vector2 = start_velocity
	var offset: Vector2 = Vector2.ZERO
	for i: int in roundi(seconds / DELTA):
		velocity = model.step(velocity, is_flying, false, DELTA)
		offset += velocity * DELTA
	return offset


func test_holding_rises_and_releasing_falls() -> bool:
	var rise: Vector2 = _simulate(FlightModel.new(FlightSettings.new()), Vector2.ZERO, true, 1.0)
	var fall: Vector2 = _simulate(FlightModel.new(FlightSettings.new()), Vector2.ZERO, false, 1.0)
	return _assert_true(rise.y < -100.0, "Holding must gain height") and _assert_true(fall.y > 100.0, "Releasing must lose height")


func test_first_flap_stops_a_fall() -> bool:
	var velocity: Vector2 = FlightModel.new(FlightSettings.new()).step(Vector2(0.0, 600.0), true, false, DELTA)
	return _assert_true(velocity.y < 0.0, "The first flap must turn a fall into a rise at once")


func test_airborne_keeps_up_and_ground_lags() -> bool:
	var settings: FlightSettings = FlightSettings.new()
	var scroll_speed: float = 210.0
	return (
		_assert_true(settings.flying_speed > scroll_speed, "Flying must be faster than the scroll")
		and _assert_true(settings.falling_speed > scroll_speed, "Falling must still keep up with the scroll")
		and _assert_true(settings.ground_speed < scroll_speed, "Resting on the ground must fall behind")
	)


func test_vertical_speed_is_limited() -> bool:
	var settings: FlightSettings = FlightSettings.new()
	var velocity: Vector2 = Vector2.ZERO
	var model: FlightModel = FlightModel.new(settings)
	for i: int in 300:
		velocity = model.step(velocity, false, false, DELTA)
	return _assert_true(is_equal_approx(velocity.y, settings.max_fall_speed), "Falling must reach the limit and stay there")


func test_scroll_is_constant_until_player_leads() -> bool:
	var steady: float = GameState.compute_scroll_x(100.0, 100.0, 200.0, 150.0, 0.5)
	var pushed: float = GameState.compute_scroll_x(100.0, 500.0, 200.0, 150.0, 0.5)
	return _assert_true(is_equal_approx(steady, 200.0), "Camera must scroll at its own speed") and _assert_true(is_equal_approx(pushed, 350.0), "Camera must keep up with a leading player")


func test_out_of_view_left_and_bottom() -> bool:
	return (
		_assert_true(GameState.is_out_of_view(Vector2(69.0, 300.0), 30.0, 100.0, 720.0), "Left behind must count as out")
		and _assert_true(GameState.is_out_of_view(Vector2(400.0, 751.0), 30.0, 100.0, 720.0), "Fallen into a pit must count as out")
		and _assert_true(not GameState.is_out_of_view(Vector2(71.0, 749.0), 30.0, 100.0, 720.0), "Partly visible must still count as in")
	)
