class_name SoftGlow
extends RefCounted

## Light that fades out smoothly, so it never looks like the outline of a hitbox.

const TEXTURE_SIZE: int = 128

static var _texture: GradientTexture2D


## Draws the glow around a point in the canvas item's current transform.
static func draw(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	if _texture == null:
		_texture = _create_texture()
	canvas.draw_texture_rect(_texture, Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, color)


static func _create_texture() -> GradientTexture2D:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	gradient.add_point(0.5, Color(1.0, 1.0, 1.0, 0.3))
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = TEXTURE_SIZE
	texture.height = TEXTURE_SIZE
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture
