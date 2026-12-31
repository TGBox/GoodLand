class_name FlyerLook
extends RefCounted

## Draws one furry flyer. Every instance varies in fur, ears and eyes, so a swarm looks alive.

const BODY_RADIUS: float = PlayerController.BODY_RADIUS
const BODY_COLOR: Color = Color(0.03, 0.04, 0.06)
const FUR_COLOR: Color = Color(0.1, 0.12, 0.16)
const BELLY_COLOR: Color = Color(0.17, 0.19, 0.24)
const FAR_WING_COLOR: Color = Color(0.08, 0.1, 0.13)
const HALO_COLOR: Color = Color(1.0, 1.0, 1.0, 0.1)
const EYE_COLORS: Array[Color] = [Color(1.0, 0.95, 0.8), Color(1.0, 0.8, 0.35), Color(0.65, 1.0, 0.8), Color(0.7, 0.9, 1.0), Color(1.0, 0.7, 0.62)]
const TUFT_COUNT: int = 22
const FEATHER_COUNT: int = 5
const BLINK_PERIOD: float = 4.0
const BLINK_TIME: float = 0.13

var _eye_color: Color = EYE_COLORS.pick_random()
var _eye_size: float = randf_range(0.88, 1.15)
var _ear_length: float = randf_range(0.8, 1.35)
var _blink_offset: float = randf() * BLINK_PERIOD
var _fur: PackedVector2Array = _create_fur()


## Draws around the origin in the canvas item's current transform.
func draw(canvas: CanvasItem, wing_phase: float, velocity: Vector2) -> void:
	# A faint halo keeps the dark body readable in front of dark terrain.
	canvas.draw_circle(Vector2.ZERO, BODY_RADIUS + 6.0, HALO_COLOR)
	_draw_wing(canvas, wing_phase - 0.5, Vector2(4.0, -8.0), 0.8, FAR_WING_COLOR)
	_draw_feet(canvas, velocity)
	_draw_ears(canvas, velocity)
	canvas.draw_colored_polygon(_fur, BODY_COLOR)
	canvas.draw_circle(Vector2(2.0, 3.0), BODY_RADIUS * 0.8, FUR_COLOR)
	canvas.draw_circle(Vector2(6.0, 9.0), BODY_RADIUS * 0.5, BELLY_COLOR)
	_draw_face(canvas, velocity)
	_draw_wing(canvas, wing_phase, Vector2(-10.0, -4.0), 1.0, BODY_COLOR)


## Spiky outline with longer hair on the back.
func _create_fur() -> PackedVector2Array:
	var outline: PackedVector2Array = PackedVector2Array()
	for i: int in TUFT_COUNT:
		var angle: float = TAU * i / TUFT_COUNT
		var back: float = maxf(-cos(angle), 0.0)
		outline.append(Vector2.from_angle(angle) * (BODY_RADIUS - 1.0))
		outline.append(Vector2.from_angle(angle + 0.2 + 0.1 * back) * (BODY_RADIUS + randf_range(1.5, 4.0) + back * randf_range(2.0, 7.0)))
	return outline


## Fanned feathers. The phase moves the wing from raised to lowered.
func _draw_wing(canvas: CanvasItem, phase: float, shoulder: Vector2, scale: float, color: Color) -> void:
	var lift: float = cos(phase)
	for i: int in FEATHER_COUNT:
		var share: float = float(i) / (FEATHER_COUNT - 1)
		var angle: float = PI + lerpf(0.75, -0.35, share) * (0.35 + 0.65 * absf(lift)) * signf(lift + 0.001) + 0.1
		var direction: Vector2 = Vector2.from_angle(angle)
		var tip: Vector2 = shoulder + direction * lerpf(40.0, 22.0, share) * scale
		var side: Vector2 = direction.orthogonal() * 6.0 * scale
		var middle: Vector2 = shoulder.lerp(tip, 0.6)
		canvas.draw_colored_polygon(PackedVector2Array([shoulder - side * 0.6, middle - side, tip, middle + side, shoulder + side * 0.6]), color)


## The ears lag behind the vertical movement.
func _draw_ears(canvas: CanvasItem, velocity: Vector2) -> void:
	var sway: float = clampf(velocity.y / 90.0, -5.0, 6.0)
	for ear: Vector2 in [Vector2(-9.0, -21.0), Vector2(8.0, -22.0)]:
		var tip: Vector2 = ear + Vector2(ear.x * 0.35 - 5.0, -20.0 * _ear_length - sway)
		canvas.draw_colored_polygon(PackedVector2Array([ear + Vector2(-7.0, 4.0), tip, ear + Vector2(7.0, 4.0)]), BODY_COLOR)
		canvas.draw_colored_polygon(PackedVector2Array([ear + Vector2(-3.0, 2.0), ear.lerp(tip, 0.7), ear + Vector2(3.5, 2.0)]), BELLY_COLOR)


func _draw_feet(canvas: CanvasItem, velocity: Vector2) -> void:
	var trail: float = clampf(velocity.y / 80.0, -6.0, 5.0)
	for x: float in [-6.0, 7.0]:
		var foot: Vector2 = Vector2(x - 4.0, BODY_RADIUS + 7.0 - trail)
		canvas.draw_line(Vector2(x, BODY_RADIUS - 4.0), foot, BODY_COLOR, 4.0)
		canvas.draw_circle(foot, 3.5, BODY_COLOR)


## Two eyes that follow the flight and open wide during a fast fall.
func _draw_face(canvas: CanvasItem, velocity: Vector2) -> void:
	var look: Vector2 = Vector2(2.4, clampf(velocity.y / 180.0, -2.8, 2.8))
	var fear: float = 1.0 + 0.2 * clampf(velocity.y / 600.0, 0.0, 1.0)
	var is_blinking: bool = fposmod(Time.get_ticks_msec() / 1000.0 + _blink_offset, BLINK_PERIOD) < BLINK_TIME
	for eye: Vector3 in [Vector3(3.0, -6.0, 8.0), Vector3(18.0, -7.0, 6.2)]:
		var center: Vector2 = Vector2(eye.x, eye.y)
		var size: float = eye.z * _eye_size
		if is_blinking:
			canvas.draw_line(center - Vector2(size, 0.0), center + Vector2(size, 0.0), _eye_color, 2.5)
			continue
		size *= fear
		canvas.draw_circle(center, size + 1.5, BODY_COLOR)
		canvas.draw_circle(center, size, _eye_color)
		canvas.draw_circle(center + look, size * 0.5, BODY_COLOR)
		canvas.draw_circle(center + look + Vector2(-1.4, -1.8), size * 0.17, Color.WHITE)
