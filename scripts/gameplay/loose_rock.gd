@tool
class_name LooseRock
extends RigidBody2D

## Round boulder that flyers can push. Bigger flyers push harder.

const COLOR: Color = Color(0.03, 0.04, 0.06)
const FACET_COLOR: Color = Color(0.12, 0.13, 0.17)
const CRACK_COLOR: Color = Color(0.22, 0.24, 0.29)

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
	add_to_group(PlantField.PUSHER_GROUP)


func _draw() -> void:
	var outline: PackedVector2Array = PackedVector2Array()
	for i: int in 14:
		outline.append(Vector2.from_angle(TAU * i / 14.0) * radius * (1.0 + 0.05 * sin(i * 2.7)))
	draw_colored_polygon(outline, COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * radius)
	# Flat facets and cracks turn with the rock and show how it rolls.
	draw_colored_polygon(PackedVector2Array([Vector2(-0.6, -0.5), Vector2(0.1, -0.8), Vector2(0.35, -0.2), Vector2(-0.3, 0.05)]), FACET_COLOR)
	draw_colored_polygon(PackedVector2Array([Vector2(0.45, -0.1), Vector2(0.8, 0.1), Vector2(0.4, 0.7), Vector2(0.0, 0.35)]), FACET_COLOR)
	draw_polyline(PackedVector2Array([Vector2(-0.3, 0.05), Vector2(-0.45, 0.4), Vector2(-0.2, 0.7)]), CRACK_COLOR, 0.05)
