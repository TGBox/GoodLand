@tool
class_name ClonePickup
extends Pickup

## Glowing pod that adds clones to the swarm.

const RADIUS: float = 24.0
const COLOR: Color = Color(1.0, 0.85, 0.35)
const DOT_COLOR: Color = Color(0.03, 0.04, 0.06)

@export var clone_count: int = 2:
	set(value):
		clone_count = value
		queue_redraw()


## Shows one dot per clone.
func _draw() -> void:
	draw_glow(COLOR, RADIUS)
	draw_circle(Vector2.ZERO, RADIUS, COLOR)
	if clone_count == 1:
		draw_circle(Vector2.ZERO, 6.0, DOT_COLOR)
		return
	for i: int in clone_count:
		var dot_offset: Vector2 = Vector2.from_angle(TAU * i / clone_count) * RADIUS * 0.55
		draw_circle(dot_offset, 5.0, DOT_COLOR)
