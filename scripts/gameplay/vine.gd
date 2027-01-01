class_name Vine
extends RefCounted

## Hanging rope of points. Bodies push it aside, gravity and wind move it, and it may carry a fruit.

const SEGMENT: float = 15.0
const GRAVITY: float = 900.0
## Share of the speed that is left after one second.
const KEPT_SPEED: float = 0.3
const ITERATIONS: int = 5
const WIND_PULL: float = 1.1
## Share of a correction that a fruit takes over from its light neighbour.
const FRUIT_YIELD: float = 0.15

var points: PackedVector2Array = PackedVector2Array()
## Zero for a vine without a fruit.
var fruit_radius: float = 0.0
var is_touched: bool = false

var _previous: PackedVector2Array
var _segment: float


func _init(root: Vector2, length: float, hanging_fruit_radius: float = 0.0) -> void:
	fruit_radius = hanging_fruit_radius
	var count: int = maxi(roundi(length / SEGMENT), 2)
	_segment = length / count
	for i: int in count + 1:
		points.append(root + Vector2(0.0, i * _segment))
	_previous = points.duplicate()


func get_length() -> float:
	return _segment * (points.size() - 1)


func get_tip() -> Vector2:
	return points[points.size() - 1]


## Moves all points out of a round body. Returns true while the body is in contact.
func touch(center: Vector2, radius: float) -> bool:
	var is_hit: bool = false
	for i: int in range(1, points.size()):
		var distance: float = radius + (fruit_radius if i == points.size() - 1 else 0.0)
		var away: Vector2 = points[i] - center
		if away.length_squared() < distance * distance:
			points[i] = center + away.normalized() * distance
			is_hit = true
	return is_hit


func step(delta: float, wind: Vector2) -> void:
	var kept: float = pow(KEPT_SPEED, delta)
	var fall: Vector2 = (Vector2(0.0, GRAVITY) + wind * WIND_PULL) * delta * delta
	for i: int in range(1, points.size()):
		var current: Vector2 = points[i]
		points[i] = current + ((current - _previous[i]) * kept + fall).limit_length(_segment)
		_previous[i] = current
	for iteration: int in ITERATIONS:
		for i: int in range(1, points.size()):
			_tighten(i)


## Brings two neighbouring points back to their distance. The root never moves.
func _tighten(index: int) -> void:
	var along: Vector2 = points[index] - points[index - 1]
	var correction: Vector2 = along - along.normalized() * _segment
	var share: float = 0.5
	if index == 1:
		share = 1.0
	elif fruit_radius > 0.0 and index == points.size() - 1:
		share = FRUIT_YIELD
	points[index] -= correction * share
	points[index - 1] += correction * (1.0 - share)
