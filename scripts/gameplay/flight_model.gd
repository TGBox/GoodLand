class_name FlightModel
extends RefCounted

## Pure one-button flight math: hold to rise, release to fall, both without jerks.

var settings: FlightSettings
## Scales all forward motion. The vertical feel stays the same.
var tempo_scale: float = 1.0
## Runs from 0 (falling) to 1 (full lift).
var _lift: float = 0.0


func _init(flight_settings: FlightSettings) -> void:
	settings = flight_settings


func reset() -> void:
	_lift = 0.0


## Returns the velocity for the next physics step.
func step(velocity: Vector2, is_flying: bool, is_grounded: bool, delta: float, wind: Vector2 = Vector2.ZERO) -> Vector2:
	var next: Vector2 = velocity
	_lift = move_toward(_lift, 1.0 if is_flying else 0.0, delta / settings.lift_blend_time)
	# Wind shifts the speeds a flyer settles at, but holding always climbs and releasing always sinks.
	var drift: Vector2 = wind * settings.wind_response
	var rise_speed: float = minf(-settings.max_rise_speed + drift.y, -settings.min_climb_speed)
	# Wind drives flyers far beyond their own speeds, so turning around in it needs extra force.
	var wind_force: float = absf(drift.y) * settings.rise_response
	var rise: float = maxf((rise_speed - next.y) * settings.rise_response, -settings.lift_acceleration - wind_force)
	var fall_speed: float = maxf(settings.max_fall_speed + drift.y, settings.min_sink_speed)
	# An updraft lifts fast, so releasing has to brake harder there to turn around in time.
	var fall_response: float = settings.rise_response if drift.y < 0.0 else settings.fall_response
	var fall: float = minf((fall_speed - next.y) * fall_response, settings.gravity + wind_force)
	next.y += lerpf(fall, rise, _lift) * delta

	var target_speed: float = settings.falling_speed
	if is_flying:
		target_speed = settings.flying_speed
	elif is_grounded:
		target_speed = settings.ground_speed
	target_speed = maxf(target_speed * tempo_scale + drift.x, settings.min_forward_speed)
	next.x = move_toward(next.x, target_speed, settings.forward_acceleration * tempo_scale * delta)
	return next


## Adds the rebound from a surface to a velocity that has already been slid along it.
func bounce(velocity: Vector2, incoming: Vector2, normal: Vector2) -> Vector2:
	var impact: float = -incoming.dot(normal)
	if impact < settings.min_bounce_speed:
		return velocity
	return velocity + normal * impact * settings.bounciness
