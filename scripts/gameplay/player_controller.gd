class_name PlayerController
extends CharacterBody2D

## One-button flyer: reads the "fly" action and draws a simple placeholder body.

signal died

const BODY_RADIUS: float = 26.0
## Pixels per second by which the body grows or shrinks towards its new size.
const RESIZE_SPEED: float = 80.0
## Share of the body radius that no wall may enter.
const CRUSH_CORE: float = 0.6
const BODY_COLOR: Color = Color(0.05, 0.07, 0.09)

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
	if is_active and Input.is_action_pressed("fly"):
		_wing_phase += TAU * delta / settings.flap_interval
	else:
		_wing_phase = lerp_angle(_wing_phase, 0.0, minf(10.0 * delta, 1.0))
	queue_redraw()


func _draw() -> void:
	var tilt: float = clampf(velocity.y / 1400.0, -0.35, 0.45)
	draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE * radius / BODY_RADIUS)
	var wing_y: float = -14.0 - 20.0 * cos(_wing_phase)
	draw_colored_polygon(PackedVector2Array([Vector2(-6, -8), Vector2(-46, wing_y), Vector2(-20, 8)]), BODY_COLOR)
	draw_circle(Vector2.ZERO, BODY_RADIUS, BODY_COLOR)
	draw_circle(Vector2(11, -6), 7.0, Color.WHITE)
	draw_circle(Vector2(13, -6), 3.0, BODY_COLOR)
