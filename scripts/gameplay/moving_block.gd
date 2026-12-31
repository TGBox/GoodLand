@tool
class_name MovingBlock
extends AnimatableBody2D

## Solid obstacle that swings, slams or spins. It crushes flyers against other solid shapes.

enum Motion { SWING, SLAM }

const COLOR: Color = Color(0.03, 0.04, 0.06)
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
	if spin_speed != 0.0:
		draw_circle(Vector2.ZERO, minf(half.x, half.y) * 1.5, COLOR)
		draw_circle(Vector2.ZERO, minf(half.x, half.y) * 0.6, MARK_COLOR)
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
