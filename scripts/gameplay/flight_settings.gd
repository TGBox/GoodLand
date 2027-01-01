class_name FlightSettings
extends Resource

## Tunable flight feel values, editable in the inspector in player.tscn.

@export_group("Vertical")
@export var max_rise_speed: float = 500.0
@export var max_fall_speed: float = 850.0
## Share of the missing speed gained per second. Higher values react harder.
@export var rise_response: float = 8.0
@export var fall_response: float = 6.0
## Strongest pull down and push up in pixels per second squared. They keep quick turns smooth.
@export var gravity: float = 3200.0
@export var lift_acceleration: float = 3500.0
## Seconds until a press or release takes full effect. Rounds off the change of direction.
@export var lift_blend_time: float = 0.06

@export_group("Forward")
@export var flying_speed: float = 340.0
@export var falling_speed: float = 240.0
@export var ground_speed: float = 150.0
@export var forward_acceleration: float = 600.0

@export_group("Wind")
## Speed in pixels per second that one unit of wind carries a flyer along.
@export var wind_response: float = 1.0
## Holding always climbs at least this fast, so no downdraft is hopeless.
@export var min_climb_speed: float = 120.0
## Releasing always sinks at least this fast, so every updraft can be left downwards.
@export var min_sink_speed: float = 200.0
## No headwind slows a flyer down below this speed.
@export var min_forward_speed: float = 120.0

@export_group("Contact")
## Share of the impact speed that is returned when a flyer bumps into something solid.
@export_range(0.0, 1.0) var bounciness: float = 0.35
## Softer contacts do not bounce, so flyers come to rest.
@export var min_bounce_speed: float = 110.0
