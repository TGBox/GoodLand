@tool
class_name PowerUpPickup
extends Pickup

## Glowing pod that changes the size or tempo of the whole swarm.

const RADIUS: float = 24.0
const SIZE_COLOR: Color = Color(0.55, 0.35, 0.75)
const TEMPO_COLOR: Color = Color(0.15, 0.55, 0.8)
const SYMBOL_COLOR: Color = Color.WHITE

@export var type: PowerUpState.Type = PowerUpState.Type.GROW:
	set(value):
		type = value
		queue_redraw()


## Plus and minus stand for size, arrows to the right and left for tempo.
func _draw() -> void:
	var is_size: bool = type == PowerUpState.Type.GROW or type == PowerUpState.Type.SHRINK
	var color: Color = SIZE_COLOR if is_size else TEMPO_COLOR
	draw_glow(color, RADIUS)
	draw_circle(Vector2.ZERO, RADIUS, color)
	if is_size:
		draw_line(Vector2(-12, 0), Vector2(12, 0), SYMBOL_COLOR, 6.0)
		if type == PowerUpState.Type.GROW:
			draw_line(Vector2(0, -12), Vector2(0, 12), SYMBOL_COLOR, 6.0)
		return
	var direction: float = 1.0 if type == PowerUpState.Type.FASTER else -1.0
	for offset: float in [-6.0, 6.0]:
		var tip: Vector2 = Vector2((offset + 5.0) * direction, 0.0)
		var back: float = tip.x - 9.0 * direction
		draw_polyline(PackedVector2Array([Vector2(back, -10), tip, Vector2(back, 10)]), SYMBOL_COLOR, 4.0)
