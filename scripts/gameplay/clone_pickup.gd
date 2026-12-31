class_name ClonePickup
extends Pickup

## Pickup that adds clones to the swarm.

const RADIUS: float = 24.0
const COLOR: Color = Color(1.0, 0.85, 0.35)
const DOT_COLOR: Color = Color(0.05, 0.07, 0.09)

@export var clone_count: int = 2


## Shows one dot per clone.
func _draw() -> void:
	_draw_glow(RADIUS, COLOR)
	draw_circle(Vector2.ZERO, RADIUS, COLOR)
	for i: int in clone_count:
		var dot_offset: Vector2 = Vector2.from_angle(TAU * i / clone_count) * RADIUS * 0.5
		draw_circle(dot_offset, 5.0, DOT_COLOR)
