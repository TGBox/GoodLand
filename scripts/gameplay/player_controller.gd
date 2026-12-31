class_name PlayerController
extends CharacterBody2D

## One-button flyer: reads the "fly" action and draws a simple placeholder body.

const BODY_RADIUS: float = 26.0
const BODY_COLOR: Color = Color(0.05, 0.07, 0.09)

@export var settings: FlightSettings

var is_active: bool = false
## Extra velocity that keeps clones apart. Set by the swarm every physics step.
var separation: Vector2 = Vector2.ZERO

var _flight: FlightModel
var _wing_phase: float = 0.0


func _ready() -> void:
	if settings == null:
		settings = FlightSettings.new()
	_flight = FlightModel.new(settings)


func reset_to(start_position: Vector2, start_velocity: Vector2 = Vector2.ZERO) -> void:
	position = start_position
	velocity = start_velocity
	_flight.reset()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if not is_active:
		return
	velocity = _flight.step(velocity, Input.is_action_pressed("fly"), is_on_floor(), delta)
	move_and_slide()
	# Moved separately so the push never changes the flight velocity.
	if not separation.is_zero_approx():
		move_and_collide(separation * delta)


func _process(delta: float) -> void:
	if is_active and Input.is_action_pressed("fly"):
		_wing_phase += TAU * delta / settings.flap_interval
	else:
		_wing_phase = lerp_angle(_wing_phase, 0.0, minf(10.0 * delta, 1.0))
	queue_redraw()


func _draw() -> void:
	var tilt: float = clampf(velocity.y / 1400.0, -0.35, 0.45)
	draw_set_transform(Vector2.ZERO, tilt)
	var wing_y: float = -14.0 - 20.0 * cos(_wing_phase)
	draw_colored_polygon(PackedVector2Array([Vector2(-6, -8), Vector2(-46, wing_y), Vector2(-20, 8)]), BODY_COLOR)
	draw_circle(Vector2.ZERO, BODY_RADIUS, BODY_COLOR)
	draw_circle(Vector2(11, -6), 7.0, Color.WHITE)
	draw_circle(Vector2(13, -6), 3.0, BODY_COLOR)
