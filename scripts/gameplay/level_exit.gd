class_name LevelExit
extends Area2D

## Glowing gate at the end of a level. Every flyer that enters it is rescued.

signal flyer_entered(flyer: PlayerController)

const GLOW_COLOR: Color = Color(1.0, 0.93, 0.7)
const RADIUS: float = 90.0
const ZONE_SIZE: Vector2 = Vector2(80.0, 1200.0)

var _time: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = ZONE_SIZE
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var flyer: PlayerController = body as PlayerController
	if flyer != null:
		flyer_entered.emit(flyer)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for ring: int in 7:
		var pulse: float = 1.0 + 0.05 * sin(_time * 2.0 + ring)
		draw_circle(Vector2.ZERO, RADIUS * (2.4 - ring * 0.25) * pulse, Color(GLOW_COLOR, 0.1))
	draw_circle(Vector2.ZERO, RADIUS * 0.6, GLOW_COLOR)
	for i: int in 3:
		var start: float = _time * (0.8 + i * 0.3) + i * 2.0
		draw_arc(Vector2.ZERO, RADIUS * (0.75 + i * 0.14), start, start + 2.4, 24, Color(1.0, 1.0, 1.0, 0.7), 4.0, true)
