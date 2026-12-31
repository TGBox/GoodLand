@tool
class_name Saw
extends Hazard

## Spinning saw blade that can also travel back and forth.

const BLADE_COLOR: Color = Color(0.05, 0.07, 0.09)
const EDGE_COLOR: Color = Color(0.86, 0.87, 0.82)
const SPIN_SPEED: float = 5.0

@export var radius: float = 60.0:
	set(value):
		radius = value
		_update_shape()
@export var travel: Vector2 = Vector2.ZERO
@export var period: float = 3.0
@export_range(0.0, 1.0) var phase: float = 0.0

var time: float = 0.0

var _origin: Vector2
var _angle: float = 0.0


func _ready() -> void:
	_update_shape()
	if Engine.is_editor_hint():
		return
	super()
	_origin = position
	position = position_at(0.0)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	time += delta
	position = position_at(time)


func _process(delta: float) -> void:
	_angle += SPIN_SPEED * delta
	queue_redraw()


func position_at(at_time: float) -> Vector2:
	return _origin + PathMotion.offset_at(travel, period, phase, at_time)


func _update_shape() -> void:
	if is_inside_tree():
		($CollisionShape2D.shape as CircleShape2D).radius = radius
	queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint() and travel != Vector2.ZERO:
		draw_line(Vector2.ZERO, travel, EDGE_COLOR, 2.0)
	var teeth: int = maxi(roundi(radius / 5.0), 8)
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in teeth:
		var angle: float = _angle + TAU * i / teeth
		points.append(Vector2.from_angle(angle) * (radius + 6.0))
		points.append(Vector2.from_angle(angle + TAU * 0.75 / teeth) * (radius - 6.0))
	draw_colored_polygon(points, EDGE_COLOR)
	draw_circle(Vector2.ZERO, radius - 7.0, BLADE_COLOR)
	draw_circle(Vector2.from_angle(_angle) * radius * 0.45, radius * 0.12, EDGE_COLOR)
	draw_circle(Vector2.from_angle(_angle + PI) * radius * 0.45, radius * 0.12, EDGE_COLOR)
