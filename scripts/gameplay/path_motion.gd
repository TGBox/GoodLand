class_name PathMotion
extends RefCounted

## Pure back-and-forth motion shared by all moving obstacles.


## Eases from zero to the full travel and back once per period. Phase shifts the start by a share of it.
static func offset_at(travel: Vector2, period: float, phase: float, time: float) -> Vector2:
	if period <= 0.0:
		return Vector2.ZERO
	return travel * (0.5 - 0.5 * cos(TAU * (time / period + phase)))
