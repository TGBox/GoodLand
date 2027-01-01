class_name Sprig
extends RefCounted

## One springy stalk of grass, fern or bush. It turns around its root and swings back after a touch.

enum Kind { GRASS, FERN, BUSH }

const MAX_BEND: float = 1.35
const DAMPING: float = 5.0
## Turning speed gained per pixel of overlap and second.
const PUSH: float = 26.0
const WIND_PUSH: float = 0.05

var kind: Kind
var root: Vector2
var length: float
## Direction in which the stalk grows when nothing touches it.
var rest_angle: float
## Turn away from the rest angle.
var bend: float = 0.0
var is_touched: bool = false
## Picks one of the drawn shapes.
var variant: int = 0

var _speed: float = 0.0
var _stiffness: float


func _init(sprig_kind: Kind, at_root: Vector2, sprig_length: float, angle: float = -PI / 2.0) -> void:
	kind = sprig_kind
	root = at_root
	length = sprig_length
	rest_angle = angle
	# Short stalks snap back faster than long ones.
	_stiffness = clampf(4200.0 / sprig_length, 55.0, 220.0)


func get_direction() -> Vector2:
	return Vector2.from_angle(rest_angle + bend)


## Bends the stalk away from a round body. Returns true while the body is in contact.
func touch(center: Vector2, radius: float, velocity: Vector2, delta: float) -> bool:
	var direction: Vector2 = get_direction()
	var closest: Vector2 = Geometry2D.get_closest_point_to_segment(center, root, root + direction * length)
	var overlap: float = radius - closest.distance_to(center)
	if overlap <= 0.0:
		return false
	var side: float = direction.cross(center - root)
	# A body right above the stalk takes it along in its own direction.
	var turn: float = -signf(side) if absf(side) > radius * 0.3 else signf(direction.cross(velocity))
	_speed += turn * overlap * PUSH * delta
	return true


func step(delta: float, wind: Vector2) -> void:
	_speed += (-_stiffness * bend - DAMPING * _speed + get_direction().cross(wind) * WIND_PUSH) * delta
	bend = clampf(bend + _speed * delta, -MAX_BEND, MAX_BEND)
	if absf(bend) >= MAX_BEND:
		_speed = 0.0
