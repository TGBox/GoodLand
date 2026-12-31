class_name SquashSpring
extends RefCounted

## Damped spring that makes a soft body flatten on impact and wobble back into shape.

const STIFFNESS: float = 420.0
const DAMPING: float = 13.0
const LIMIT: float = 0.42
## Impact speed in pixels per second to spring speed.
const IMPACT_FACTOR: float = 0.014

## Above 0 the body is flat along the axis, below 0 it is stretched.
var amount: float = 0.0
## Direction in which the body is squashed.
var axis: Vector2 = Vector2.UP

var _speed: float = 0.0


func reset() -> void:
	amount = 0.0
	_speed = 0.0


func hit(normal: Vector2, impact_speed: float) -> void:
	axis = normal
	_speed = maxf(_speed, impact_speed * IMPACT_FACTOR)


func step(delta: float) -> void:
	_speed += (-STIFFNESS * amount - DAMPING * _speed) * delta
	amount = clampf(amount + _speed * delta, -LIMIT, LIMIT)


## Shape of the body. The area stays about the same, as with something filled with water.
func get_transform() -> Transform2D:
	var turn: Transform2D = Transform2D(axis.angle(), Vector2.ZERO)
	return turn * Transform2D(0.0, Vector2(1.0 - amount, 1.0 / (1.0 - amount)), 0.0, Vector2.ZERO) * turn.affine_inverse()
