@tool
class_name BounceCap
extends StaticBody2D

## Springy mushroom that flings every flyer away from its cap.

const STEM_COLOR: Color = Color(0.03, 0.04, 0.06)
const CAP_COLOR: Color = Color(0.16, 0.42, 0.4)
const SPOT_COLOR: Color = Color(0.6, 1.0, 0.85)
const CAP_POINTS: int = 16

@export var radius: float = 80.0:
	set(value):
		radius = value
		queue_redraw()
@export var launch_speed: float = 620.0

var _squash: SquashSpring = SquashSpring.new()


func _ready() -> void:
	set_physics_process(false)
	if Engine.is_editor_hint():
		return
	var shape: CollisionPolygon2D = CollisionPolygon2D.new()
	shape.polygon = _create_cap()
	add_child(shape)


## Returns the velocity of a flyer after touching the cap.
func launch(velocity: Vector2, normal: Vector2) -> Vector2:
	_squash.hit(Vector2.UP, launch_speed)
	set_physics_process(true)
	return velocity.slide(normal) + normal * launch_speed


func _physics_process(delta: float) -> void:
	_squash.step(delta)
	queue_redraw()


## Half an ellipse above the origin.
func _create_cap() -> PackedVector2Array:
	var cap: PackedVector2Array = PackedVector2Array()
	for i: int in CAP_POINTS + 1:
		var angle: float = PI * i / CAP_POINTS
		cap.append(Vector2(-cos(angle), -0.55 * sin(angle)) * radius)
	return cap


func _draw() -> void:
	var stem: float = radius * 0.22
	draw_colored_polygon(PackedVector2Array([Vector2(-stem, -4.0), Vector2(stem, -4.0), Vector2(stem * 1.5, 400.0), Vector2(-stem * 1.5, 400.0)]), STEM_COLOR)
	draw_set_transform_matrix(_squash.get_transform())
	draw_colored_polygon(_create_cap(), CAP_COLOR)
	draw_line(Vector2(-radius, 0.0), Vector2(radius, 0.0), STEM_COLOR, 7.0)
	for spot: Vector3 in [Vector3(-0.5, -0.24, 0.09), Vector3(0.0, -0.38, 0.12), Vector3(0.5, -0.22, 0.08)]:
		draw_circle(Vector2(spot.x, spot.y) * radius, spot.z * radius, SPOT_COLOR)
