@tool
class_name Spikes
extends Hazard

## Row of blood-red thorns that grows upwards from its origin. Rotate it for ceilings and walls.

const GROUND_COLOR: Color = Color(0.03, 0.04, 0.06)
const BASE_COLOR: Color = Color(0.6, 0.02, 0.06)
const TIP_COLOR: Color = Color(0.95, 0.07, 0.1)
const SHINE_COLOR: Color = Color(1.0, 0.6, 0.55)
const BLOOD_COLOR: Color = Color(0.85, 0.02, 0.06)
const SPIKE_WIDTH: float = 20.0
## Every n-th thorn drips.
const DRIP_SPACING: int = 3
const DRIP_TIME: float = 2.2
## Share of the drip time in which the drop swells before it lets go.
const SWELL_SHARE: float = 0.45
const FALL_DISTANCE: float = 90.0

@export var width: float = 160.0:
	set(value):
		width = value
		queue_redraw()
@export var height: float = 38.0:
	set(value):
		height = value
		queue_redraw()

var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		return
	super()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = Vector2(width - SPIKE_WIDTH * 0.5, height * 0.8)
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	shape.position = Vector2(0.0, -height * 0.4)
	add_child(shape)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var count: int = maxi(roundi(width / SPIKE_WIDTH), 1)
	var step: float = width / count
	for i: int in count:
		_draw_thorn(-width / 2.0 + i * step, step, _get_tip(i, step))
	# Drops come last, so no neighbouring thorn hides them.
	for i: int in range(1, count, DRIP_SPACING):
		_draw_drop(_get_tip(i, step), fposmod(_time / DRIP_TIME + i * 0.37, 1.0))


func _get_tip(index: int, step: float) -> Vector2:
	return Vector2(-width / 2.0 + (index + 0.5) * step, -height * (1.0 if index % 2 == 0 else 0.8))


## Straight and sharp, so thorns never pass for grass.
func _draw_thorn(left: float, step: float, tip: Vector2) -> void:
	# The dark root reaches into the ground, so uneven terrain leaves no gap.
	draw_polygon(
		PackedVector2Array([Vector2(left - 2.0, 14.0), Vector2(left, 0.0), tip, Vector2(left + step, 0.0), Vector2(left + step + 2.0, 14.0)]),
		PackedColorArray([GROUND_COLOR, BASE_COLOR, TIP_COLOR, BASE_COLOR, GROUND_COLOR])
	)
	draw_line(tip, tip.lerp(Vector2(left + 2.0, 0.0), 0.6), SHINE_COLOR, 1.5, true)


## Blood falls off hanging thorns and runs down standing ones.
func _draw_drop(tip: Vector2, progress: float) -> void:
	var down: Vector2 = Vector2.DOWN.rotated(-global_rotation)
	var swelling: float = minf(progress / SWELL_SHARE, 1.0)
	var fall: float = maxf(progress - SWELL_SHARE, 0.0) / (1.0 - SWELL_SHARE)
	var is_hanging: bool = down.y < 0.0
	var distance: float = FALL_DISTANCE * fall * fall if is_hanging else height * 0.7 * fall
	var spot: Vector2 = tip + down * (distance + 3.0)
	var size: float = 4.2 * swelling
	var color: Color = Color(BLOOD_COLOR, 1.0 - fall * fall)
	draw_circle(spot, size, color)
	if size > 1.0:
		var side: Vector2 = down.orthogonal() * size * 0.9
		draw_colored_polygon(PackedVector2Array([spot + side, spot - down * size * 2.6, spot - side]), color)
