class_name BackdropLayer
extends Node2D

## One strip of hills and trees that repeats seamlessly while it scrolls.

const TILE_WIDTH: float = 1600.0
const POINT_COUNT: int = 80

var _color: Color
var _depth: float
var _seed: int
var _ridge: PackedVector2Array = PackedVector2Array()


func setup(color: Color, depth: float, layer_seed: int) -> void:
	_color = color
	_depth = depth
	_seed = layer_seed
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = _seed
	var base: float = 330.0 + 230.0 * depth
	var offsets: Array[float] = [random.randf() * TAU, random.randf() * TAU, random.randf() * TAU]
	for i: int in POINT_COUNT + 1:
		var angle: float = TAU * i / POINT_COUNT
		# Whole multiples of the angle keep both ends of the strip equal.
		var height: float = 55.0 * sin(angle * 2.0 + offsets[0]) + 28.0 * sin(angle * 5.0 + offsets[1]) + 10.0 * sin(angle * 13.0 + offsets[2])
		_ridge.append(Vector2(TILE_WIDTH * i / POINT_COUNT, base + height))


func scroll_to(camera_x: float) -> void:
	position.x = -fposmod(camera_x * _depth * 0.5, TILE_WIDTH)


func _draw() -> void:
	for tile: int in 2:
		draw_set_transform(Vector2(tile * TILE_WIDTH, 0.0))
		var hill: PackedVector2Array = _ridge.duplicate()
		hill.append(Vector2(TILE_WIDTH, 760.0))
		hill.append(Vector2(0.0, 760.0))
		draw_colored_polygon(hill, _color)
		_draw_trees()


func _draw_trees() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = _seed + 1000
	for i: int in range(3, POINT_COUNT - 3):
		if random.randf() > 0.3:
			continue
		var root: Vector2 = _ridge[i]
		var height: float = random.randf_range(60.0, 170.0) * (0.5 + _depth)
		var lean: float = random.randf_range(-0.12, 0.12) * height
		var top: Vector2 = root + Vector2(lean, -height)
		var half_width: float = 3.0 + 5.0 * _depth
		draw_colored_polygon(
			PackedVector2Array([root + Vector2(-half_width, 12.0), top + Vector2(-1.5, 0.0), top + Vector2(1.5, 0.0), root + Vector2(half_width, 12.0)]),
			_color
		)
		for crown: int in 4:
			var offset: Vector2 = Vector2(random.randf_range(-0.22, 0.22), random.randf_range(-0.1, 0.16)) * height
			draw_circle(top + offset, height * random.randf_range(0.1, 0.19), _color)
