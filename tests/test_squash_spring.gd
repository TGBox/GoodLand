extends RefCounted

## Unit tests for the soft body wobble.

const DELTA: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_landing_flattens_and_then_overshoots() -> bool:
	var spring: SquashSpring = SquashSpring.new()
	spring.hit(Vector2.UP, 500.0)
	var highest: float = 0.0
	var lowest: float = 0.0
	for i: int in 60:
		spring.step(DELTA)
		highest = maxf(highest, spring.amount)
		lowest = minf(lowest, spring.amount)
	return _assert_true(highest > 0.12, "A landing must flatten the body") and _assert_true(lowest < -0.02, "The body must swing back past its round shape")


func test_wobble_dies_down() -> bool:
	var spring: SquashSpring = SquashSpring.new()
	spring.hit(Vector2.RIGHT, 5000.0)
	for i: int in 120:
		spring.step(DELTA)
	return _assert_true(absf(spring.amount) < 0.01, "The body must be round again after two seconds")


func test_squash_acts_along_the_axis() -> bool:
	var spring: SquashSpring = SquashSpring.new()
	spring.axis = Vector2.UP
	spring.amount = 0.2
	var shape: Transform2D = spring.get_transform()
	return (
		_assert_true(is_equal_approx((shape * Vector2.UP).length(), 0.8), "Height must shrink")
		and _assert_true((shape * Vector2.RIGHT).length() > 1.0, "Width must grow")
	)
