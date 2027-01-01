class_name PlayerController
extends CharacterBody2D

## One-button flyer: reads the "fly" action and moves through the level.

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
var _look: FlyerLook = FlyerLook.new()

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	if settings == null:
		settings = FlightSettings.new()
	_flight = FlightModel.new(settings)
	add_to_group(PlantField.PUSHER_GROUP)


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
	velocity = _flight.step(velocity, Input.is_action_pressed("fly"), _is_grounded, delta, wind)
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
		var cap: BounceCap = collision.get_collider() as BounceCap
		if cap != null:
			velocity = cap.launch(velocity, collision.get_normal())
			AudioManager.play(&"bounce")
		else:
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
	_look.draw(self, _wing_phase, velocity)
