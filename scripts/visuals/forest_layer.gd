class_name ForestLayer
extends Parallax2D

## Endless row of hills and trees behind the level. Farther layers move slower.

const TILE_WIDTH: float = 2560.0
const BOTTOM: float = 760.0

var tint: Color
var horizon: float
var tree_scale: float
var layer_seed: int


static func create(depth: float, new_tint: Color, new_horizon: float, new_tree_scale: float, new_seed: int) -> ForestLayer:
	var layer: ForestLayer = ForestLayer.new()
	layer.scroll_scale = Vector2(depth, 1.0)
	layer.repeat_size = Vector2(TILE_WIDTH, 0.0)
	layer.repeat_times = 3
	layer.tint = new_tint
	layer.horizon = new_horizon
	layer.tree_scale = new_tree_scale
	layer.layer_seed = new_seed
	return layer


func _draw() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = layer_seed
	var ground: PackedVector2Array = PackedVector2Array()
	for x: int in range(0, int(TILE_WIDTH) + 1, 64):
		ground.append(Vector2(x, _ground_y(x)))
	ground.append(Vector2(TILE_WIDTH, BOTTOM))
	ground.append(Vector2(0.0, BOTTOM))
	draw_colored_polygon(ground, tint)
	var x: float = 60.0
	while x < TILE_WIDTH - 60.0:
		_draw_tree(Vector2(x, _ground_y(x) + 10.0), random.randf_range(0.7, 1.3) * tree_scale, random)
		x += random.randf_range(90.0, 260.0) * tree_scale


## Whole waves per tile, so the tiles join without a step.
func _ground_y(x: float) -> float:
	var angle: float = TAU * x / TILE_WIDTH
	return horizon + 28.0 * sin(angle * 2.0 + layer_seed) + 14.0 * sin(angle * 5.0 + layer_seed * 2.0)


func _draw_tree(foot: Vector2, size: float, random: RandomNumberGenerator) -> void:
	var height: float = 260.0 * size
	var lean: float = random.randf_range(-20.0, 20.0) * size
	var top: Vector2 = foot + Vector2(lean, -height)
	draw_colored_polygon(PackedVector2Array([foot + Vector2(-13.0 * size, 0), foot + Vector2(13.0 * size, 0), top + Vector2(4.0 * size, 0), top + Vector2(-4.0 * size, 0)]), tint)
	for i: int in 7:
		var offset: Vector2 = Vector2(random.randf_range(-75.0, 75.0), random.randf_range(-45.0, 75.0)) * size
		draw_line(foot.lerp(top, 0.7), top + offset, tint, 4.0 * size)
		draw_circle(top + offset, random.randf_range(26.0, 50.0) * size, tint)
