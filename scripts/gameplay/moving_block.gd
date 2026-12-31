@tool
class_name MovingBlock
extends AnimatableBody2D

## Solid obstacle that swings, slams or spins. It crushes flyers against other solid shapes.

enum Motion { SWING, SLAM }

const COLOR: Color = Color(0.03, 0.04, 0.06)
const PANEL_COLOR: Color = Color(0.1, 0.12, 0.15)
const METAL_COLOR: Color = Color(0.24, 0.27, 0.32)
const BOLT_SPACING: float = 48.0
const MARK_COLOR: Color = Color(0.85, 0.25, 0.2)

@export var size: Vector2 = Vector2(100.0, 200.0):
	set(value):
		size = value
		queue_redraw()
@export var motion: Motion = Motion.SWING
@export var travel: Vector2 = Vector2.ZERO
@export var period: float = 3.0
@export_range(0.0, 1.0) var phase: float = 0.0
## Radians per second. Turns the block into a rotor.
@export var spin_speed: float = 0.0

var _origin: Vector2
var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	_origin = position
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	add_child(shape)


func _physics_process(delta: float) -> void:
	_time += delta
	var progress: float = (
		Oscillation.slam(_time, period, phase) if motion == Motion.SLAM else Oscillation.swing(_time, period, phase)
	)
	transform = Transform2D(rotation + spin_speed * delta, _origin + travel * progress)


func _draw() -> void:
	var half: Vector2 = size / 2.0
	draw_rect(Rect2(-half, size), COLOR)
	_draw_plating(half)
	if spin_speed != 0.0:
		_draw_hub(minf(half.x, half.y))
		return
	if motion == Motion.SLAM:
		# The chain shows where the block hangs. It is decoration and never collides.
		var anchor: Vector2 = -travel.normalized() * (half.y + travel.length())
		draw_line(Vector2.ZERO, anchor, COLOR, 6.0)
		# Marks the striking side.
		var side: float = signf(travel.y) if travel.y != 0.0 else 1.0
		for x: float in range(int(-half.x) + 12, int(half.x) - 6, 24):
			var base: float = half.y * side
			draw_colored_polygon(
				PackedVector2Array([Vector2(x - 8.0, base), Vector2(x + 8.0, base), Vector2(x, base - 16.0 * side)]), MARK_COLOR
			)


## Inset panel with a bright upper edge and a row of bolts along the longer side.
func _draw_plating(half: Vector2) -> void:
	var inset: float = minf(8.0, minf(half.x, half.y) * 0.4)
	var panel: Rect2 = Rect2(-half, size).grow(-inset)
	draw_rect(panel, PANEL_COLOR)
	draw_line(panel.position, panel.position + Vector2(panel.size.x, 0.0), METAL_COLOR, 2.0)
	var is_wide: bool = size.x > size.y
	var length: float = panel.size.x if is_wide else panel.size.y
	var count: int = maxi(int(length / BOLT_SPACING), 1)
	for i: int in count:
		var along: float = (i + 0.5) * length / count - length / 2.0
		draw_circle(Vector2(along, 0.0) if is_wide else Vector2(0.0, along), 3.5, METAL_COLOR)


func _draw_hub(thickness: float) -> void:
	draw_circle(Vector2.ZERO, thickness * 1.6, COLOR)
	draw_arc(Vector2.ZERO, thickness * 1.25, 0.0, TAU, 24, METAL_COLOR, 3.0, true)
	draw_circle(Vector2.ZERO, thickness * 0.6, MARK_COLOR)
	for i: int in 6:
		draw_circle(Vector2.from_angle(TAU * i / 6.0) * thickness * 0.95, 2.5, METAL_COLOR)
