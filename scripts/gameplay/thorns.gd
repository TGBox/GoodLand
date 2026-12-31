@tool
class_name Thorns
extends Hazard

## Deadly thorn bush. Edit the points of its CollisionPolygon2D child in the editor.

const COLOR: Color = Color(0.05, 0.07, 0.09)
const TIP_COLOR: Color = Color(0.85, 0.3, 0.2)
const THORN_LENGTH: float = 20.0
const THORN_WIDTH: float = 13.0


func _ready() -> void:
	if not Engine.is_editor_hint():
		super()


func _draw() -> void:
	var polygon: PackedVector2Array = ($CollisionPolygon2D as CollisionPolygon2D).polygon
	if polygon.size() < 3:
		return
	draw_colored_polygon(polygon, COLOR)
	var outward: float = -1.0 if Geometry2D.is_polygon_clockwise(polygon) else 1.0
	for i: int in polygon.size():
		var from: Vector2 = polygon[i]
		var to: Vector2 = polygon[(i + 1) % polygon.size()]
		var along: Vector2 = from.direction_to(to)
		var normal: Vector2 = along.orthogonal() * outward
		var count: int = floori(from.distance_to(to) / THORN_WIDTH)
		for thorn: int in count:
			var base: Vector2 = from + along * THORN_WIDTH * (thorn + 0.5)
			var tip: Vector2 = base + normal * THORN_LENGTH + along * (6.0 if thorn % 2 == 0 else -6.0)
			var neck: Vector2 = base.lerp(tip, 0.55)
			draw_colored_polygon(PackedVector2Array([base - along * 6.0, base + along * 6.0, tip]), COLOR)
			draw_colored_polygon(PackedVector2Array([neck - along * 2.7, neck + along * 2.7, tip]), TIP_COLOR)
