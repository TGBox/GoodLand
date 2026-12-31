class_name Background
extends Node2D

## Sky, sun and forest layers, coloured to match the level.

const SHADOW: Color = Color(0.05, 0.07, 0.09)

@onready var _sky: TextureRect = $SkyLayer/Sky


func setup(sky_top: Color, sky_bottom: Color) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, sky_top)
	gradient.set_color(1, sky_bottom)
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0.0, 1.0)
	_sky.texture = texture
	for child: Node in get_children():
		if child is ForestLayer:
			child.queue_free()
	var haze: Color = sky_top.lerp(sky_bottom, 0.45)
	add_child(ForestLayer.create(0.1, sky_bottom.lerp(sky_top, 0.45).lerp(SHADOW, 0.1), 520.0, 0.8, 3))
	add_child(ForestLayer.create(0.25, haze.lerp(SHADOW, 0.22), 590.0, 1.15, 7))
	add_child(ForestLayer.create(0.5, haze.lerp(SHADOW, 0.45), 660.0, 1.6, 12))


## Lets the forest pass by without a moving camera, for the main menu.
func drift(speed: float) -> void:
	for child: Node in get_children():
		if child is ForestLayer:
			var layer: ForestLayer = child as ForestLayer
			layer.autoscroll = Vector2(speed * layer.scroll_scale.x * 2.0, 0.0)
