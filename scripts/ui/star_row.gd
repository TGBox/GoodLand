class_name StarRow
extends Control

## Draws the rating as filled and empty stars.

const ON_COLOR: Color = Color(1.0, 0.85, 0.35)
const OFF_COLOR: Color = Color(1.0, 1.0, 1.0, 0.15)

@export var count: int = 0:
	set(value):
		count = value
		queue_redraw()
@export var star_size: float = 24.0:
	set(value):
		star_size = value
		custom_minimum_size = Vector2(LevelInfo.MAX_STARS * value * 2.4, value * 2.2)
		queue_redraw()


func _ready() -> void:
	custom_minimum_size = Vector2(LevelInfo.MAX_STARS * star_size * 2.4, star_size * 2.2)


func _draw() -> void:
	for i: int in LevelInfo.MAX_STARS:
		var center: Vector2 = size / 2.0 + Vector2((i - (LevelInfo.MAX_STARS - 1) / 2.0) * star_size * 2.4, 0.0)
		var outline: PackedVector2Array = PackedVector2Array()
		for corner: int in 10:
			var reach: float = star_size if corner % 2 == 0 else star_size * 0.45
			outline.append(center + Vector2.from_angle(TAU * corner / 10.0 - PI / 2.0) * reach)
		draw_colored_polygon(outline, ON_COLOR if i < count else OFF_COLOR)
