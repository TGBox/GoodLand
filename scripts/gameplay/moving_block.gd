@tool
class_name MovingBlock
extends AnimatableBody2D

## Solid machine part that travels, rotates or both. It crushes flyers against walls.
## Edit the points of its CollisionPolygon2D children in the editor.

const COLOR: Color = Color(0.05, 0.07, 0.09)
const RIM_COLOR: Color = Color(0.32, 0.36, 0.38)

@export var travel: Vector2 = Vector2.ZERO
@export var period: float = 3.0
@export_range(0.0, 1.0) var phase: float = 0.0
@export var spin_degrees_per_second: float = 0.0

var time: float = 0.0

var _origin: Transform2D


func _ready() -> void:
	_origin = transform
	set_physics_process(not Engine.is_editor_hint())


func _physics_process(delta: float) -> void:
	time += delta
	transform = transform_at(time)


func transform_at(at_time: float) -> Transform2D:
	var angle: float = _origin.get_rotation() + deg_to_rad(spin_degrees_per_second) * at_time
	return Transform2D(angle, _origin.origin + PathMotion.offset_at(travel, period, phase, at_time))


func _draw() -> void:
	if Engine.is_editor_hint() and travel != Vector2.ZERO:
		draw_line(Vector2.ZERO, travel, Color.WHITE, 2.0)
	for child: Node in get_children():
		var shape: CollisionPolygon2D = child as CollisionPolygon2D
		if shape == null or shape.polygon.size() < 3:
			continue
		draw_colored_polygon(shape.polygon, COLOR)
		var rim: PackedVector2Array = shape.polygon
		rim.append(rim[0])
		draw_polyline(rim, RIM_COLOR, 3.0)
	if spin_degrees_per_second != 0.0:
		draw_circle(Vector2.ZERO, 10.0, RIM_COLOR)
