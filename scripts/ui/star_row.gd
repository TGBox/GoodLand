@tool
class_name StarRow
extends Control

## Draws three stars, of which the earned ones shine.

const EARNED_COLOR: Color = Color(1.0, 0.85, 0.4)
const MISSING_COLOR: Color = Color(1.0, 1.0, 1.0, 0.16)
const COUNT: int = 3

@export var stars: int = 0:
	set(value):
		stars = value
		queue_redraw()
@export var star_radius: float = 12.0


func _get_minimum_size() -> Vector2:
	return Vector2(star_radius * 2.4 * COUNT, star_radius * 2.2)


func _draw() -> void:
	for i: int in COUNT:
		var center: Vector2 = size / 2.0 + Vector2((i - 1) * star_radius * 2.4, 0.0)
		var points: PackedVector2Array = PackedVector2Array()
		for corner: int in 10:
			var reach: float = star_radius if corner % 2 == 0 else star_radius * 0.45
			points.append(center + Vector2.from_angle(TAU * corner / 10.0 - PI / 2.0) * reach)
		draw_colored_polygon(points, EARNED_COLOR if i < stars else MISSING_COLOR)
