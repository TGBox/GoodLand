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


func test_pressing_soon_stops_a_fall() -> bool:
	var velocity: Vector2 = Vector2(0.0, 600.0)
	var model: FlightModel = FlightModel.new(FlightSettings.new())
	for i: int in 18:
		velocity = model.step(velocity, true, false, DELTA)
	return _assert_true(velocity.y < 0.0, "Holding must turn a fast fall into a rise within 0.3 seconds")


func test_pressing_and_releasing_never_jerks() -> bool:
	var velocity: Vector2 = Vector2.ZERO
	var model: FlightModel = FlightModel.new(FlightSettings.new())
	var largest_change: float = 0.0
	for i: int in 240:
		var next: Vector2 = model.step(velocity, i / 30 % 2 == 0, false, DELTA)
		largest_change = maxf(largest_change, absf(next.y - velocity.y))
		velocity = next
	return _assert_true(largest_change < 60.0, "Vertical speed must change gradually, but jumped by %.0f" % largest_change)


## Seconds until a flyer that moves the wrong way at cruising speed has gained the given distance.
func _get_dodge_time(is_flying: bool, distance: float) -> float:
	var direction: float = -1.0 if is_flying else 1.0
	var model: FlightModel = FlightModel.new(FlightSettings.new())
	var velocity: Vector2 = Vector2(0.0, -300.0 * direction)
	# Lets the lift settle, so the dodge starts from the opposite input.
	model.step(velocity, not is_flying, false, 1.0)
	var offset: float = 0.0
	var seconds: float = 0.0
	while offset * direction < distance and seconds < 5.0:
		velocity = model.step(velocity, is_flying, false, DELTA)
		offset += velocity.y * DELTA
		seconds += DELTA
	return seconds


func test_flames_can_be_dodged_after_their_warning() -> bool:
	var warning: float = FlameVent.WARNING_SHARE * 2.8
	var down: float = _get_dodge_time(false, 150.0)
	var up: float = _get_dodge_time(true, 100.0)
	return (
		_assert_true(down < warning, "Diving away took %.2f s, but flames warn for only %.2f s" % [down, warning])
		and _assert_true(up < warning, "Climbing away took %.2f s, but flames warn for only %.2f s" % [up, warning])
	)


func test_only_hard_impacts_bounce() -> bool:
	var model: FlightModel = FlightModel.new(FlightSettings.new())
	var hard: Vector2 = model.bounce(Vector2(200.0, 0.0), Vector2(200.0, 400.0), Vector2.UP)
	var soft: Vector2 = model.bounce(Vector2(200.0, 0.0), Vector2(200.0, 40.0), Vector2.UP)
	return (
		_assert_true(hard.y < 0.0 and hard.y > -400.0, "A hard landing must bounce with less speed than it had")
		and _assert_true(soft == Vector2(200.0, 0.0), "A soft landing must stay on the ground")
	)


func test_updraft_lifts_while_flapping() -> bool:
	var settings: FlightSettings = FlightSettings.new()
	var model: FlightModel = FlightModel.new(settings)
	var velocity: Vector2 = Vector2.ZERO
	for i: int in 120:
		velocity = model.step(velocity, true, false, DELTA, Vector2(0.0, -900.0))
	return _assert_true(velocity.y < -settings.max_rise_speed * 2.0, "An updraft must lift a flapping flyer much faster than still air")


func test_releasing_soon_sinks_in_any_updraft() -> bool:
	var settings: FlightSettings = FlightSettings.new()
	var model: FlightModel = FlightModel.new(settings)
	# The flyer comes in climbing at full speed.
	var velocity: Vector2 = Vector2(0.0, -settings.max_rise_speed)
	for i: int in 30:
		velocity = model.step(velocity, false, false, DELTA, Vector2(0.0, -5000.0))
	var is_turned: bool = _assert_true(velocity.y > 0.0, "Releasing must turn a climb into sinking within 0.5 seconds")
	for i: int in 120:
		velocity = model.step(velocity, false, false, DELTA, Vector2(0.0, -5000.0))
	return is_turned and _assert_true(velocity.y > 150.0, "Releasing must keep sinking in an updraft")


func test_no_wind_is_hopeless() -> bool:
	var settings: FlightSettings = FlightSettings.new()
	var model: FlightModel = FlightModel.new(settings)
	var velocity: Vector2 = Vector2.ZERO
	for i: int in 120:
		velocity = model.step(velocity, true, false, DELTA, Vector2(-5000.0, 5000.0))
	return (
		_assert_true(velocity.y < 0.0, "Holding must still climb in a downdraft")
		and _assert_true(velocity.x > 0.0, "A headwind must not blow flyers backwards")
	)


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
	for i: int in 600:
		velocity = model.step(velocity, false, false, DELTA)
	return _assert_true(absf(velocity.y - settings.max_fall_speed) < 1.0, "Falling must approach the limit and stay there")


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
