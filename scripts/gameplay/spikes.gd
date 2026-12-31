@tool
class_name Spikes
extends Hazard

## Row of thorns that grows upwards from its origin. Rotate it for ceilings and walls.

const COLOR: Color = Color(0.03, 0.04, 0.06)
const TIP_COLOR: Color = Color(0.85, 0.25, 0.2)
const SPIKE_WIDTH: float = 20.0

@export var width: float = 160.0:
	set(value):
		width = value
		queue_redraw()
@export var height: float = 38.0:
	set(value):
		height = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	super()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = Vector2(width - SPIKE_WIDTH * 0.5, height * 0.8)
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	shape.position = Vector2(0.0, -height * 0.4)
	add_child(shape)


func _draw() -> void:
	var count: int = maxi(roundi(width / SPIKE_WIDTH), 1)
	var step: float = width / count
	for i: int in count:
		var left: float = -width / 2.0 + i * step
		var tip: Vector2 = Vector2(left + step * 0.5, -height * (1.0 if i % 2 == 0 else 0.8))
		# The base reaches into the ground, so uneven terrain leaves no gap.
		draw_colored_polygon(PackedVector2Array([Vector2(left, 14.0), tip, Vector2(left + step, 14.0)]), COLOR)
		draw_circle(tip, 2.5, TIP_COLOR)
