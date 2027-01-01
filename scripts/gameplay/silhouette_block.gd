@tool
class_name SilhouetteBlock
extends StaticBody2D

## Solid dark terrain. Edit the points of its CollisionPolygon2D child in the editor.
## Grass on top and vines below are only a preview for the editor. In the game a PlantField grows them.

const COLOR: Color = Color(0.03, 0.04, 0.06)
const BLADE_SPACING: float = 13.0

@export var has_plants: bool = true


func _ready() -> void:
	set_process(Engine.is_editor_hint())


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for child: Node in get_children():
		var shape: CollisionPolygon2D = child as CollisionPolygon2D
		if shape == null or shape.polygon.size() < 3:
			continue
		draw_set_transform_matrix(shape.transform)
		draw_colored_polygon(shape.polygon, COLOR)
		if has_plants and Engine.is_editor_hint():
			_draw_plants(shape.polygon)


func _draw_plants(polygon: PackedVector2Array) -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = hash(polygon)
	var outward: float = -1.0 if Geometry2D.is_polygon_clockwise(polygon) else 1.0
	for i: int in polygon.size():
		var from: Vector2 = polygon[i]
		var edge: Vector2 = polygon[(i + 1) % polygon.size()] - from
		var normal: Vector2 = edge.orthogonal().normalized() * outward
		# Steep walls stay bare.
		if absf(normal.y) < 0.5:
			continue
		for step: int in int(edge.length() / BLADE_SPACING):
			var root: Vector2 = from + edge * (step + random.randf()) * BLADE_SPACING / edge.length()
			if normal.y < 0.0:
				_draw_grass(root, random)
			elif random.randf() < 0.22:
				_draw_vine(root, random)


func _draw_grass(root: Vector2, random: RandomNumberGenerator) -> void:
	var is_fern: bool = random.randf() < 0.06
	var height: float = random.randf_range(26.0, 44.0) if is_fern else random.randf_range(6.0, 16.0)
	var tip: Vector2 = root + Vector2(random.randf_range(-0.5, 0.5) * height, -height)
	draw_colored_polygon(PackedVector2Array([root + Vector2(-3.0, 3.0), tip, root + Vector2(3.0, 3.0)]), COLOR)
	if is_fern:
		for i: int in range(1, 5):
			var joint: Vector2 = root.lerp(tip, i / 5.0)
			var leaf: float = 14.0 * (1.0 - i / 6.0)
			draw_line(joint, joint + Vector2(-leaf, -leaf * 0.6), COLOR, 2.0)
			draw_line(joint, joint + Vector2(leaf, -leaf * 0.6), COLOR, 2.0)


func _draw_vine(root: Vector2, random: RandomNumberGenerator) -> void:
	var length: float = random.randf_range(10.0, 40.0)
	var tip: Vector2 = root + Vector2(random.randf_range(-6.0, 6.0), length)
	draw_line(root + Vector2(0.0, -3.0), tip, COLOR, 2.0)
	draw_circle(tip, random.randf_range(2.0, 4.5), COLOR)
