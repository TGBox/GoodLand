class_name FlightModel
extends RefCounted

## Pure one-button flight math: hold to flap and rise, release to fall.

var settings: FlightSettings
## Scales all forward motion. The vertical feel stays the same.
var tempo_scale: float = 1.0
## True when the last step contained a wing flap.
var has_flapped: bool = false
var _time_to_next_flap: float = 0.0


func _init(flight_settings: FlightSettings) -> void:
	settings = flight_settings


func reset() -> void:
	_time_to_next_flap = 0.0


## Returns the velocity for the next physics step.
func step(velocity: Vector2, is_flying: bool, is_grounded: bool, delta: float) -> Vector2:
	var next: Vector2 = velocity
	next.y += settings.gravity * delta

	_time_to_next_flap = maxf(_time_to_next_flap - delta, 0.0)
	has_flapped = is_flying and _time_to_next_flap <= 0.0
	if has_flapped:
		# Cancel any fall so the first flap always feels responsive.
		next.y = minf(next.y, 0.0) - settings.flap_impulse
		_time_to_next_flap = settings.flap_interval
	next.y = clampf(next.y, -settings.max_rise_speed, settings.max_fall_speed)

	var target_speed: float = settings.falling_speed
	if is_flying:
		target_speed = settings.flying_speed
	elif is_grounded:
		target_speed = settings.ground_speed
	next.x = move_toward(next.x, target_speed * tempo_scale, settings.forward_acceleration * tempo_scale * delta)
	return next
