class_name FlightSettings
extends Resource

## Tunable flight feel values, editable in the inspector in player.tscn.

@export_group("Vertical")
@export var max_rise_speed: float = 420.0
@export var max_fall_speed: float = 650.0
## Share of the missing speed gained per second. Higher values react harder.
@export var rise_response: float = 5.0
@export var fall_response: float = 2.6
## Seconds until a press or release takes full effect. Rounds off the change of direction.
@export var lift_blend_time: float = 0.1

@export_group("Forward")
@export var flying_speed: float = 340.0
@export var falling_speed: float = 240.0
@export var ground_speed: float = 60.0
@export var forward_acceleration: float = 600.0
