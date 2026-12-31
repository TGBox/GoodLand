@tool
extends StaticBody2D

## Solid placeholder shape. Edit the points of its CollisionPolygon2D child in the editor.

@export var color: Color = Color(0.08, 0.13, 0.16)


func _ready() -> void:
	set_process(Engine.is_editor_hint())


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for child: Node in get_children():
		var shape: CollisionPolygon2D = child as CollisionPolygon2D
		if shape != null and shape.polygon.size() >= 3:
			draw_set_transform_matrix(shape.transform)
			draw_colored_polygon(shape.polygon, color)
