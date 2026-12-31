class_name FlightSettings
extends Resource

## Tunable flight feel values, editable in the inspector on the Player node.

@export_group("Vertical")
@export var gravity: float = 1400.0
## Upward speed added by a single wing flap.
@export var flap_impulse: float = 330.0
## Seconds between flaps while the button is held.
@export var flap_interval: float = 0.14
@export var max_rise_speed: float = 420.0
@export var max_fall_speed: float = 650.0

@export_group("Forward")
@export var flying_speed: float = 340.0
@export var falling_speed: float = 240.0
@export var ground_speed: float = 60.0
@export var forward_acceleration: float = 600.0
