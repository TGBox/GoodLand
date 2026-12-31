class_name Goal
extends Node2D

## Light gate at the end of a level. Every flyer that crosses its line is rescued.

const COLOR: Color = Color(1.0, 0.92, 0.65)
const HEIGHT: float = 760.0

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i: int in 6:
		var width: float = 30.0 + i * 34.0 + 8.0 * sin(_time * 1.7 + i)
		draw_rect(Rect2(-width / 2.0, -HEIGHT / 2.0, width, HEIGHT), Color(COLOR, 0.13))
