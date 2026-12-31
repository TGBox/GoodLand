class_name BackdropLayer
extends Node2D

## One strip of hills and trees that repeats seamlessly while it scrolls.

enum Scenery { FOREST, PINES, MUSHROOMS, CRYSTALS, RUINS }

const TILE_WIDTH: float = 1600.0
const POINT_COUNT: int = 80

var _color: Color
var _depth: float
var _seed: int
var _scenery: Scenery
var _ridge: PackedVector2Array = PackedVector2Array()


func setup(color: Color, depth: float, layer_seed: int, scenery: Scenery) -> void:
	_color = color
	_depth = depth
	_seed = layer_seed
	_scenery = scenery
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
		_draw_plants()


func _draw_plants() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = _seed + 1000
	for i: int in range(3, POINT_COUNT - 3):
		if random.randf() > 0.3:
			continue
		var root: Vector2 = _ridge[i]
		var height: float = random.randf_range(60.0, 170.0) * (0.5 + _depth)
		match _scenery:
			Scenery.FOREST:
				_draw_tree(root, height, random)
			Scenery.PINES:
				_draw_pine(root, height * 1.15)
			Scenery.MUSHROOMS:
				_draw_mushroom(root, height, random)
			Scenery.CRYSTALS:
				_draw_crystals(root, height, random)
			Scenery.RUINS:
				_draw_ruin(root, height, random)


func _draw_trunk(root: Vector2, top: Vector2) -> void:
	var half_width: float = 3.0 + 5.0 * _depth
	draw_colored_polygon(
		PackedVector2Array([root + Vector2(-half_width, 12.0), top + Vector2(-1.5, 0.0), top + Vector2(1.5, 0.0), root + Vector2(half_width, 12.0)]), _color
	)


func _draw_tree(root: Vector2, height: float, random: RandomNumberGenerator) -> void:
	var top: Vector2 = root + Vector2(random.randf_range(-0.12, 0.12) * height, -height)
	_draw_trunk(root, top)
	for crown: int in 4:
		var offset: Vector2 = Vector2(random.randf_range(-0.22, 0.22), random.randf_range(-0.1, 0.16)) * height
		draw_circle(top + offset, height * random.randf_range(0.1, 0.19), _color)


func _draw_pine(root: Vector2, height: float) -> void:
	_draw_trunk(root, root + Vector2(0.0, -height))
	for tier: int in 4:
		var bottom: float = -height * (0.2 + 0.19 * tier)
		var half_width: float = height * (0.24 - 0.045 * tier)
		draw_colored_polygon(
			PackedVector2Array([root + Vector2(-half_width, bottom), root + Vector2(0.0, bottom - height * 0.3), root + Vector2(half_width, bottom)]), _color
		)


func _draw_mushroom(root: Vector2, height: float, random: RandomNumberGenerator) -> void:
	var top: Vector2 = root + Vector2(random.randf_range(-0.15, 0.15) * height, -height)
	_draw_trunk(root, top)
	var cap: PackedVector2Array = PackedVector2Array()
	var cap_radius: float = height * random.randf_range(0.26, 0.42)
	for i: int in 13:
		cap.append(top + Vector2(-cos(PI * i / 12.0), -0.75 * sin(PI * i / 12.0)) * cap_radius)
	draw_colored_polygon(cap, _color)
	for x: float in [-0.5, 0.45]:
		draw_circle(top + Vector2(x, -0.3) * cap_radius, cap_radius * 0.1, _color.lightened(0.18))


func _draw_crystals(root: Vector2, height: float, random: RandomNumberGenerator) -> void:
	for shard: int in 3:
		var direction: Vector2 = Vector2.from_angle(-PI / 2.0 + (shard - 1) * 0.42 + random.randf_range(-0.1, 0.1))
		var length: float = height * (0.95 if shard == 1 else 0.6)
		var side: Vector2 = direction.orthogonal() * length * 0.13
		var foot: Vector2 = root + Vector2(0.0, 14.0)
		var shoulder: Vector2 = foot + direction * length * 0.75
		draw_colored_polygon(PackedVector2Array([foot - side * 0.7, shoulder - side, foot + direction * length, shoulder + side, foot + side * 0.7]), _color)
		draw_line(foot, foot + direction * length, _color.lightened(0.14), 2.0)


## Broken columns, some of them still joined by an arch.
func _draw_ruin(root: Vector2, height: float, random: RandomNumberGenerator) -> void:
	var half_width: float = height * 0.09
	var foot: Vector2 = root + Vector2(0.0, 40.0)
	_draw_column(foot, height + 40.0, half_width, random)
	if random.randf() > 0.4:
		return
	var span: float = height * 0.8
	_draw_column(foot + Vector2(span, 0.0), height + 40.0, half_width, random)
	draw_arc(foot + Vector2(span / 2.0, -height - 34.0), span / 2.0, PI, TAU, 16, _color, half_width * 1.3)


func _draw_column(foot: Vector2, height: float, half_width: float, random: RandomNumberGenerator) -> void:
	var broken: float = random.randf_range(0.0, half_width * 1.5)
	draw_colored_polygon(
		PackedVector2Array([
			foot + Vector2(-half_width, 0.0), foot + Vector2(-half_width, -height), foot + Vector2(0.0, -height + broken * 0.5),
			foot + Vector2(half_width, -height + broken), foot + Vector2(half_width, 0.0),
		]), _color
	)
	draw_line(foot + Vector2(-half_width * 1.5, -height * 0.93), foot + Vector2(half_width * 1.5, -height * 0.93), _color, half_width * 0.6)
	draw_line(foot + Vector2(0.0, -10.0), foot + Vector2(0.0, -height * 0.85), _color.darkened(0.12), half_width * 0.25)
