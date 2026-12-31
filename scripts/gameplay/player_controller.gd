class_name PlayerController
extends CharacterBody2D

## One-button flyer: reads the "fly" action and draws the body.

signal died

const BODY_RADIUS: float = 26.0
## Pixels per second by which the body grows or shrinks towards its new size.
const RESIZE_SPEED: float = 80.0
## Share of the body radius that no wall may enter.
const CRUSH_CORE: float = 0.6
const BODY_COLOR: Color = Color(0.05, 0.07, 0.09)
const GLOW_COLOR: Color = Color(1.0, 0.85, 0.45)
const BLINK_PERIOD: float = 3.4
const BLINK_DURATION: float = 0.12

@export var settings: FlightSettings

var is_active: bool = false
var is_dead: bool = false
## Extra velocity that keeps clones apart. Set by the swarm every physics step.
var separation: Vector2 = Vector2.ZERO
## Acceleration from wind zones, collected anew every physics step.
var wind: Vector2 = Vector2.ZERO
var size_scale: float = 1.0
var tempo_scale: float = 1.0
var radius: float = BODY_RADIUS

var _flight: FlightModel
var _wing_phase: float = 0.0
## Random start, so a swarm does not blink in step.
var _blink_time: float = randf() * BLINK_PERIOD
var _fur: PackedVector2Array = _create_fur()
var _crush_query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	if settings == null:
		settings = FlightSettings.new()
	_flight = FlightModel.new(settings)
	_crush_query.shape = CircleShape2D.new()
	_crush_query.collision_mask = collision_mask


func reset_to(start_position: Vector2, start_velocity: Vector2 = Vector2.ZERO) -> void:
	position = start_position
	velocity = start_velocity
	_flight.reset()
	_set_radius(BODY_RADIUS * size_scale)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if not is_active:
		return
	_set_radius(move_toward(radius, BODY_RADIUS * size_scale, RESIZE_SPEED * delta))
	_flight.tempo_scale = tempo_scale
	velocity = _flight.step(velocity + wind * delta, Input.is_action_pressed("fly"), is_on_floor(), delta)
	wind = Vector2.ZERO
	if _flight.has_flapped:
		AudioManager.play(&"flap", randf_range(0.9, 1.15))
	move_and_slide()
	# Moved separately so the push never changes the flight velocity.
	if not separation.is_zero_approx():
		move_and_collide(separation * delta)
	if _is_crushed():
		die()


## True when a wall reaches deep into the body, which only happens between moving parts.
func _is_crushed() -> bool:
	(_crush_query.shape as CircleShape2D).radius = radius * CRUSH_CORE
	_crush_query.transform = global_transform
	return not get_world_2d().direct_space_state.intersect_shape(_crush_query, 1).is_empty()


## Called by hazards. The swarm removes the flyer in response.
func die() -> void:
	if is_active and not is_dead:
		is_dead = true
		died.emit()


func _set_radius(value: float) -> void:
	radius = value
	_shape.radius = value


func _process(delta: float) -> void:
	_blink_time = fposmod(_blink_time + delta, BLINK_PERIOD)
	if is_active and Input.is_action_pressed("fly"):
		_wing_phase += TAU * delta / settings.flap_interval
	else:
		_wing_phase = lerp_angle(_wing_phase, 0.0, minf(10.0 * delta, 1.0))
	queue_redraw()


func _draw() -> void:
	var tilt: float = clampf(velocity.y / 1400.0, -0.35, 0.45)
	draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE * radius / BODY_RADIUS)
	var flap: float = cos(_wing_phase)
	_draw_wing(Vector2(2, -10), Vector2(-26, -20.0 - 22.0 * flap))
	_draw_antenna(Vector2(8, -22), Vector2(22, -46.0 + 4.0 * flap))
	_draw_antenna(Vector2(-2, -24), Vector2(2, -50.0 + 4.0 * flap))
	draw_colored_polygon(_fur, BODY_COLOR)
	_draw_wing(Vector2(-4, -4), Vector2(-42, -12.0 - 26.0 * flap))
	if _blink_time < BLINK_DURATION:
		draw_line(Vector2(5, -4), Vector2(20, -4), Color.WHITE, 2.5)
	else:
		draw_circle(Vector2(12, -5), 9.0, Color.WHITE)
		draw_circle(Vector2(15, -5.0 + clampf(velocity.y / 200.0, -3.0, 3.0)), 4.0, BODY_COLOR)


func _draw_wing(root: Vector2, tip: Vector2) -> void:
	var side: Vector2 = root.direction_to(tip).orthogonal() * 9.0
	var middle: Vector2 = root.lerp(tip, 0.55)
	draw_colored_polygon(PackedVector2Array([root, middle + side, tip, middle - side]), BODY_COLOR)


func _draw_antenna(root: Vector2, tip: Vector2) -> void:
	draw_line(root, tip, BODY_COLOR, 2.5)
	draw_circle(tip, 7.0, Color(GLOW_COLOR, 0.25))
	draw_circle(tip, 3.5, GLOW_COLOR)


## Round body with short tufts of fur.
static func _create_fur() -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 22:
		points.append(Vector2.from_angle(TAU * i / 22.0) * (BODY_RADIUS - 2.0))
		points.append(Vector2.from_angle(TAU * (i + 0.6) / 22.0) * (BODY_RADIUS + 3.0))
	return points
