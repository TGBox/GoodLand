@tool
class_name FlameVent
extends Hazard

## Vent that spits fire in a steady rhythm. It glows first, so players can time their flight.
## The flame rises from the origin. Rotate the vent for ceilings and walls.

const BASE_COLOR: Color = Color(0.1, 0.12, 0.15)
const GLOW_COLOR: Color = Color(1.0, 0.45, 0.15)
const FLAME_COLORS: Array[Color] = [Color(0.95, 0.3, 0.12, 0.85), Color(1.0, 0.6, 0.2, 0.9), Color(1.0, 0.92, 0.6, 0.95)]
const WIDTH: float = 46.0
## Shares of one cycle: burning and glowing as a warning. The vent rests in between.
const BURN_SHARE: float = 0.4
const WARNING_SHARE: float = 0.2

@export var length: float = 280.0:
	set(value):
		length = value
		queue_redraw()
@export var period: float = 2.8
@export_range(0.0, 1.0) var phase: float = 0.0

var _time: float = 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	super()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	# Slightly smaller than the drawing, so near misses feel fair.
	rectangle.size = Vector2(WIDTH * 0.7, length * 0.9)
	_shape = CollisionShape2D.new()
	_shape.shape = rectangle
	_shape.position = Vector2(0.0, -length * 0.45)
	_shape.disabled = not is_burning(_get_progress())
	add_child(_shape)


static func is_burning(progress: float) -> bool:
	return progress < BURN_SHARE


## Runs from 0 to 1 while the vent announces the next flame.
static func get_warning(progress: float) -> float:
	return clampf((progress - (1.0 - WARNING_SHARE)) / WARNING_SHARE, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	_time += delta
	_shape.disabled = not is_burning(_get_progress())
	queue_redraw()


func _get_progress() -> float:
	return fposmod(_time / period + phase, 1.0)


func _draw() -> void:
	var progress: float = _get_progress()
	if Engine.is_editor_hint() or is_burning(progress):
		for i: int in FLAME_COLORS.size():
			_draw_flame(1.0 - i * 0.27, FLAME_COLORS[i])
	var warning: float = get_warning(progress)
	if warning > 0.0:
		for ring: int in 3:
			draw_circle(Vector2(0.0, -8.0), (12.0 + ring * 9.0) * warning, Color(GLOW_COLOR, 0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(-34.0, 14.0), Vector2(-24.0, -12.0), Vector2(24.0, -12.0), Vector2(34.0, 14.0)]), BASE_COLOR)
	draw_line(Vector2(-20.0, -12.0), Vector2(20.0, -12.0), GLOW_COLOR.darkened(0.6 * (1.0 - warning)), 5.0)


## Flickering tongue whose sides wave in opposite rhythm.
func _draw_flame(share: float, color: Color) -> void:
	var outline: PackedVector2Array = PackedVector2Array()
	var steps: int = 6
	for i: int in steps + 1:
		var rise: float = float(i) / steps
		outline.append(Vector2(-_get_flame_width(rise, share, 0.0), -length * share * rise))
	for i: int in range(steps - 1, -1, -1):
		var rise: float = float(i) / steps
		outline.append(Vector2(_get_flame_width(rise, share, 1.7), -length * share * rise))
	draw_colored_polygon(outline, color)


func _get_flame_width(rise: float, share: float, offset: float) -> float:
	var flicker: float = 1.0 + 0.22 * sin(_time * 21.0 + rise * 7.0 + offset)
	return WIDTH * 0.5 * share * flicker * (0.6 + 0.8 * rise) * (1.0 - rise * rise)
