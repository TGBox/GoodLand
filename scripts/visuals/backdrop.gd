class_name Backdrop
extends CanvasLayer

## Sky, glow and parallax hills behind a level, all tinted by the level's colors.

const VIEW_SIZE: Vector2 = Vector2(1280.0, 720.0)
const LAYER_COUNT: int = 4

var _layers: Array[BackdropLayer] = []

@onready var _sky: TextureRect = $Sky
@onready var _glow: TextureRect = $Glow
@onready var _hills: Node2D = $Hills


func setup(top: Color, bottom: Color, variation: int, scenery: BackdropLayer.Scenery) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, top)
	gradient.set_color(1, bottom)
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0.0, 1.0)
	_sky.texture = texture
	_glow.modulate = Color(bottom.lightened(0.6), 0.75)
	for layer: BackdropLayer in _layers:
		layer.queue_free()
	_layers.clear()
	for i: int in LAYER_COUNT:
		var depth: float = float(i + 1) / (LAYER_COUNT + 1)
		var layer: BackdropLayer = BackdropLayer.new()
		layer.setup(bottom.lerp(Color(0.03, 0.04, 0.06), 0.15 + 0.55 * depth), depth, variation * 10 + i, scenery)
		_hills.add_child(layer)
		_layers.append(layer)


func scroll_to(camera_x: float) -> void:
	for layer: BackdropLayer in _layers:
		layer.scroll_to(camera_x)
