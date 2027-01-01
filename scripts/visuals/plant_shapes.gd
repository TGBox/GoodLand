class_name PlantShapes
extends RefCounted

## Meshes for stalks that grow along the x axis from 0 to 1. Scaled and turned when drawn.

const VARIANTS: int = 5
const GRASS_COLOR: Color = Color(0.03, 0.04, 0.06)
## Lighter than terrain and flyers, so neither gets lost in front of a plant.
const LEAF_COLORS: Array[Color] = [Color(0.12, 0.27, 0.23), Color(0.17, 0.35, 0.28), Color(0.23, 0.43, 0.32)]
const STEM_COLOR: Color = Color(0.09, 0.19, 0.17)

var _meshes: Dictionary[Sprig.Kind, Array] = {}
var _random: RandomNumberGenerator = RandomNumberGenerator.new()
var _points: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()


func _init() -> void:
	_random.seed = 11
	for kind: Sprig.Kind in [Sprig.Kind.GRASS, Sprig.Kind.FERN, Sprig.Kind.BUSH]:
		_meshes[kind] = []
		for i: int in VARIANTS:
			match kind:
				Sprig.Kind.GRASS:
					_add_grass()
				Sprig.Kind.FERN:
					_add_fern()
				Sprig.Kind.BUSH:
					_add_branch()
			_meshes[kind].append(_build())


func get_mesh(sprig: Sprig) -> ArrayMesh:
	return _meshes[sprig.kind][sprig.variant % VARIANTS]


func _add_grass() -> void:
	for side: float in [-0.7, -0.2, 0.3, 0.8]:
		var tip: Vector2 = Vector2(_random.randf_range(0.6, 1.0), side + _random.randf_range(-0.25, 0.25))
		_add_triangle(Vector2(-0.2, side - 0.18), tip, Vector2(-0.2, side + 0.18), GRASS_COLOR)


func _add_fern() -> void:
	_add_triangle(Vector2(0.0, -0.035), Vector2(1.0, 0.0), Vector2(0.0, 0.035), STEM_COLOR)
	for i: int in range(1, 8):
		var joint: float = i / 8.0
		var reach: float = 0.34 * (1.0 - joint * 0.75)
		for side: float in [-1.0, 1.0]:
			_add_leaf(Vector2(joint, 0.0), Vector2(0.45, side).normalized() * reach, 0.16, LEAF_COLORS[1])


func _add_branch() -> void:
	_add_triangle(Vector2(0.0, -0.04), Vector2(0.95, 0.0), Vector2(0.0, 0.04), STEM_COLOR)
	for i: int in 9:
		var joint: float = lerpf(0.25, 0.9, i / 8.0)
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var direction: Vector2 = Vector2.from_angle(side * _random.randf_range(0.5, 1.2))
		_add_leaf(Vector2(joint, 0.0), direction * _random.randf_range(0.2, 0.32), 0.3, LEAF_COLORS[i % LEAF_COLORS.size()])


## Leaf with its widest part in the middle.
func _add_leaf(base: Vector2, along: Vector2, width: float, color: Color) -> void:
	var side: Vector2 = along.orthogonal() * width
	_add_triangle(base, base + along * 0.5 + side, base + along, color)
	_add_triangle(base, base + along, base + along * 0.5 - side, color)


func _add_triangle(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	_points.append_array([a, b, c])
	_colors.append_array([color, color, color])


func _build() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points.duplicate()
	arrays[Mesh.ARRAY_COLOR] = _colors.duplicate()
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_points.clear()
	_colors.clear()
	return mesh
