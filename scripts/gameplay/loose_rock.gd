@tool
class_name LooseRock
extends RigidBody2D

## Round boulder that flyers can push. Bigger flyers push harder.

const COLOR: Color = Color(0.03, 0.04, 0.06)

@export var radius: float = 40.0:
	set(value):
		radius = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = circle
	add_child(shape)
	mass = maxf(radius * radius / 1600.0, 0.1)


func _draw() -> void:
	var outline: PackedVector2Array = PackedVector2Array()
	for i: int in 14:
		outline.append(Vector2.from_angle(TAU * i / 14.0) * radius * (1.0 + 0.05 * sin(i * 2.7)))
	draw_colored_polygon(outline, COLOR)
	draw_arc(Vector2.ZERO, radius * 0.6, 0.4, 2.0, 10, Color(1.0, 1.0, 1.0, 0.08), 3.0)
