@tool
class_name Saw
extends Hazard

## Spinning blade that can travel back and forth.

const COLOR: Color = Color(0.03, 0.04, 0.06)
const HUB_COLOR: Color = Color(0.85, 0.25, 0.2)
const TOOTH_SPACING: float = 22.0

@export var radius: float = 50.0:
	set(value):
		radius = value
		queue_redraw()
## Offset of the far end of the path. Zero keeps the saw in place.
@export var travel: Vector2 = Vector2.ZERO
@export var period: float = 3.0
@export_range(0.0, 1.0) var phase: float = 0.0
@export var spin_speed: float = 5.0

var _origin: Vector2
var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	super()
	_origin = position
	var circle: CircleShape2D = CircleShape2D.new()
	# Slightly smaller than the drawing, so near misses feel fair.
	circle.radius = radius * 0.92
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = circle
	add_child(shape)
	position = _origin + travel * Oscillation.swing(0.0, period, phase)


func _physics_process(delta: float) -> void:
	_time += delta
	rotation += spin_speed * delta
	if not travel.is_zero_approx():
		position = _origin + travel * Oscillation.swing(_time, period, phase)


func _draw() -> void:
	var teeth: int = maxi(roundi(TAU * radius / TOOTH_SPACING), 8)
	var outline: PackedVector2Array = PackedVector2Array()
	for i: int in teeth:
		outline.append(Vector2.from_angle(TAU * i / teeth) * radius * 0.8)
		outline.append(Vector2.from_angle(TAU * (i + 0.75) / teeth) * radius * 1.05)
	draw_colored_polygon(outline, COLOR)
	draw_circle(Vector2.ZERO, radius * 0.28, HUB_COLOR)
	draw_circle(Vector2.ZERO, radius * 0.14, COLOR)
