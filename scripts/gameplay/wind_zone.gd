@tool
class_name WindZone
extends Area2D

## Constant air stream that accelerates every flyer inside.

const STREAK_COLOR: Color = Color(1.0, 1.0, 1.0, 0.28)
const STREAK_SPEED: float = 420.0

@export var size: Vector2 = Vector2(300, 600):
	set(value):
		size = value
		_update_shape()
## Gravity is 1400, so an upward stream needs more than that to lift a flyer without flapping.
@export var acceleration: Vector2 = Vector2(0, -1900)

var _time: float = 0.0


func _ready() -> void:
	_update_shape()
	set_physics_process(not Engine.is_editor_hint())


func _physics_process(_delta: float) -> void:
	for body: Node2D in get_overlapping_bodies():
		var player: PlayerController = body as PlayerController
		if player != null:
			player.wind += acceleration


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _update_shape() -> void:
	if is_inside_tree():
		($CollisionShape2D.shape as RectangleShape2D).size = size
	queue_redraw()


## Streaks drift through the zone in wind direction and fade at both ends.
func _draw() -> void:
	var direction: Vector2 = acceleration.normalized()
	var length: float = absf(direction.dot(size))
	var side: Vector2 = direction.orthogonal()
	var width: float = absf(side.dot(size))
	var count: int = maxi(roundi(size.x * size.y / 9000.0), 4)
	for i: int in count:
		var lane: float = fposmod(i * 0.618, 1.0) - 0.5
		var progress: float = fposmod(i * 0.377 + _time * STREAK_SPEED / length, 1.0)
		var start: Vector2 = side * lane * width + direction * (progress - 0.5) * (length - 50.0)
		var color: Color = Color(STREAK_COLOR, STREAK_COLOR.a * sin(progress * PI))
		draw_line(start - direction * 25.0, start + direction * 25.0, color, 3.0)
