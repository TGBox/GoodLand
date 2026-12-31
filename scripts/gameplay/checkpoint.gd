class_name Checkpoint
extends Node2D

## Lantern that lights up when the swarm passes. A lost swarm starts again from here.

const OFF_COLOR: Color = Color(0.05, 0.07, 0.09)
const GLOW_COLOR: Color = Color(1.0, 0.8, 0.4)

var is_reached: bool = false:
	set(value):
		is_reached = value
		queue_redraw()


func _draw() -> void:
	draw_line(Vector2(0, -400), Vector2(0, -18), OFF_COLOR, 3.0)
	if is_reached:
		draw_circle(Vector2.ZERO, 60.0, Color(GLOW_COLOR, 0.12))
		draw_circle(Vector2.ZERO, 38.0, Color(GLOW_COLOR, 0.2))
	draw_circle(Vector2.ZERO, 19.0, OFF_COLOR)
	draw_circle(Vector2.ZERO, 12.0, GLOW_COLOR if is_reached else Color(GLOW_COLOR, 0.25))
