class_name PlayerController
extends CharacterBody2D

## One-button flyer: reads the "fly" action and draws its silhouette.

signal died(flyer: PlayerController)

const BODY_RADIUS: float = 26.0
## Pixels per second by which the body grows or shrinks towards its new size.
const RESIZE_SPEED: float = 80.0
## Share of the radius that may be squeezed into solid shapes before the flyer is crushed.
const CRUSH_DEPTH: float = 0.45
## Surfaces at most this steep count as ground.
const GROUND_NORMAL_Y: float = -0.7
## Seconds for one beat of the wings. Only visible, the lift itself is steady.
const FLAP_TIME: float = 0.22
const PUSH_IMPULSE: float = 26.0
const BODY_COLOR: Color = Color(0.03, 0.04, 0.06)
const EYE_COLORS: Array[Color] = [Color(1.0, 0.95, 0.8), Color(1.0, 0.85, 0.45), Color(0.75, 1.0, 0.85), Color(0.8, 0.92, 1.0)]

@export var settings: FlightSettings

var is_active: bool = false
## Extra velocity that keeps clones apart. Set by the swarm every physics step.
var separation: Vector2 = Vector2.ZERO
## Sum of all air currents the flyer is in. Changed by wind zones.
var wind: Vector2 = Vector2.ZERO
var size_scale: float = 1.0
var tempo_scale: float = 1.0
var radius: float = BODY_RADIUS

var _flight: FlightModel
var _squash: SquashSpring = SquashSpring.new()
## Turn of the body while it rolls over the ground.
var _roll: float = 0.0
var _wing_phase: float = 0.0
var _is_dead: bool = false
var _is_grounded: bool = false
var _eye_color: Color = EYE_COLORS.pick_random()
var _blink_offset: float = randf() * 4.0

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	if settings == null:
		settings = FlightSettings.new()
	_flight = FlightModel.new(settings)


func reset_to(start_position: Vector2, start_velocity: Vector2 = Vector2.ZERO) -> void:
	position = start_position
	velocity = start_velocity
	_flight.reset()
	_squash.reset()
	_roll = 0.0
	_set_radius(BODY_RADIUS * size_scale)
	reset_physics_interpolation()


func die() -> void:
	if _is_dead:
		return
	_is_dead = true
	is_active = false
	died.emit(self)


func _physics_process(delta: float) -> void:
	if not is_active:
		return
	_set_radius(move_toward(radius, BODY_RADIUS * size_scale, RESIZE_SPEED * delta))
	_flight.tempo_scale = tempo_scale
	velocity = _flight.step(velocity, Input.is_action_pressed("fly"), _is_grounded, delta) + wind * delta
	var incoming: Vector2 = velocity
	move_and_slide()
	_handle_collisions(incoming)
	# Moved separately so the push never changes the flight velocity.
	if not separation.is_zero_approx():
		move_and_collide(separation * delta)
	_squash.step(delta)
	_update_roll(delta)
	if _is_crushed():
		die()


## The floating motion mode slides along every slope but knows no floor, so it is detected here.
func _handle_collisions(incoming: Vector2) -> void:
	_is_grounded = false
	for i: int in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		_is_grounded = _is_grounded or collision.get_normal().y < GROUND_NORMAL_Y
		_squash.hit(collision.get_normal(), -incoming.dot(collision.get_normal()))
		velocity = _flight.bounce(velocity, incoming, collision.get_normal())
		var body: RigidBody2D = collision.get_collider() as RigidBody2D
		if body != null:
			body.apply_impulse(-collision.get_normal() * PUSH_IMPULSE * size_scale, collision.get_position() - body.global_position)


## Rolls like a ball on the ground and turns upright again in the air.
func _update_roll(delta: float) -> void:
	if _is_grounded and not Input.is_action_pressed("fly"):
		_roll = wrapf(_roll + velocity.x / radius * delta, -PI, PI)
	else:
		_roll = lerp_angle(_roll, 0.0, minf(9.0 * delta, 1.0))


## Normal contact is resolved by the slide, so deep overlap means there is no room left.
func _is_crushed() -> bool:
	var collision: KinematicCollision2D = move_and_collide(Vector2.ZERO, true, safe_margin, true)
	return collision != null and collision.get_depth() > radius * CRUSH_DEPTH


func _set_radius(value: float) -> void:
	radius = value
	_shape.radius = value


func _process(delta: float) -> void:
	if is_active and Input.is_action_pressed("fly"):
		_wing_phase += TAU * delta / FLAP_TIME
	else:
		_wing_phase = lerp_angle(_wing_phase, 0.0, minf(10.0 * delta, 1.0))
	queue_redraw()


func _draw() -> void:
	var tilt: float = clampf(velocity.y / 1400.0, -0.35, 0.45)
	draw_set_transform_matrix(_squash.get_transform() * Transform2D(tilt + _roll, Vector2.ONE * radius / BODY_RADIUS, 0.0, Vector2.ZERO))
	# A faint halo keeps the dark body readable in front of dark terrain.
	draw_circle(Vector2.ZERO, BODY_RADIUS + 5.0, Color(1.0, 1.0, 1.0, 0.13))
	var wing_y: float = -14.0 - 20.0 * cos(_wing_phase)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -10), Vector2(-28, wing_y - 8.0), Vector2(-48, wing_y), Vector2(-34, wing_y * 0.4), Vector2(-18, 10)]), BODY_COLOR)
	# Leaf-shaped ears and a tail tuft set the figure apart from the terrain.
	draw_colored_polygon(PackedVector2Array([Vector2(-6, -20), Vector2(-14, -42), Vector2(6, -24)]), BODY_COLOR)
	draw_colored_polygon(PackedVector2Array([Vector2(4, -22), Vector2(8, -44), Vector2(17, -18)]), BODY_COLOR)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 4), Vector2(-40, 14), Vector2(-16, 18)]), BODY_COLOR)
	draw_circle(Vector2.ZERO, BODY_RADIUS, BODY_COLOR)
	var is_blinking: bool = fposmod(Time.get_ticks_msec() / 1000.0 + _blink_offset, 4.0) < 0.12
	if is_blinking:
		draw_line(Vector2(3, -5), Vector2(19, -5), _eye_color, 2.5)
		return
	draw_circle(Vector2(11, -5), 8.5, _eye_color)
	draw_circle(Vector2(14, -5 + clampf(velocity.y / 200.0, -2.5, 2.5)), 3.8, BODY_COLOR)
