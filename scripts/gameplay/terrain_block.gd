@tool
extends StaticBody2D

## Solid silhouette. Edit the points of its CollisionPolygon2D child in the editor.
## Grass on top and vines below are decoration without collision.

const VIEW_TOP: float = 0.0
const VIEW_BOTTOM: float = 720.0
const BLADE_SPACING: float = 7.0

@export var color: Color = Color(0.05, 0.07, 0.09)

var _drawn_polygon: PackedVector2Array


func _ready() -> void:
	set_process(Engine.is_editor_hint())


func _process(_delta: float) -> void:
	var shape: CollisionPolygon2D = _get_shape()
	if shape != null and shape.polygon != _drawn_polygon:
		queue_redraw()


func _draw() -> void:
	var shape: CollisionPolygon2D = _get_shape()
	if shape == null or shape.polygon.size() < 3:
		return
	_drawn_polygon = shape.polygon
	var polygon: PackedVector2Array = shape.transform * shape.polygon
	draw_colored_polygon(polygon, color)
	_draw_plants(polygon)


func _get_shape() -> CollisionPolygon2D:
	for child: Node in get_children():
		if child is CollisionPolygon2D:
			return child as CollisionPolygon2D
	return null


## Collects all plants as one triangle list, which draws much faster than single shapes.
func _draw_plants(polygon: PackedVector2Array) -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = hash(polygon[0])
	var triangles: PackedVector2Array = PackedVector2Array()
	var outward: float = -1.0 if Geometry2D.is_polygon_clockwise(polygon) else 1.0
	for i: int in polygon.size():
		var from: Vector2 = polygon[i]
		var to: Vector2 = polygon[(i + 1) % polygon.size()]
		var normal: Vector2 = from.direction_to(to).orthogonal() * outward
		var is_visible_edge: bool = maxf(from.y, to.y) > VIEW_TOP and minf(from.y, to.y) < VIEW_BOTTOM
		if not is_visible_edge or absf(normal.y) < 0.5:
			continue
		for blade: int in floori(from.distance_to(to) / BLADE_SPACING):
			var base: Vector2 = from.move_toward(to, BLADE_SPACING * (blade + random.randf()))
			if normal.y < 0.0:
				_add_grass(triangles, base, random)
			elif random.randf() < 0.22:
				_add_vine(triangles, base, random)
	if triangles.is_empty():
		return
	var indices: PackedInt32Array = PackedInt32Array(range(triangles.size()))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, triangles, PackedColorArray([color]))


func _add_grass(triangles: PackedVector2Array, base: Vector2, random: RandomNumberGenerator) -> void:
	var height: float = random.randf_range(6.0, 17.0)
	if random.randf() < 0.04:
		height *= 2.0
	var tip: Vector2 = base + Vector2(random.randf_range(-7.0, 7.0), -height)
	triangles.append_array([base + Vector2(-2.5, 3.0), base + Vector2(2.5, 3.0), tip])


func _add_vine(triangles: PackedVector2Array, base: Vector2, random: RandomNumberGenerator) -> void:
	var length: float = random.randf_range(8.0, 46.0)
	var tip: Vector2 = base + Vector2(random.randf_range(-5.0, 5.0), length)
	triangles.append_array([base + Vector2(-1.8, -3.0), base + Vector2(1.8, -3.0), tip])
	for leaf: int in floori(length / 11.0):
		var knot: Vector2 = base.lerp(tip, (leaf + 1.0) * 11.0 / length)
		var side: float = 6.0 if leaf % 2 == 0 else -6.0
		triangles.append_array([knot, knot + Vector2(side, -1.0), knot + Vector2(side * 0.5, 6.0)])
