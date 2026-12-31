class_name Checkpoint
extends Area2D

## Lantern that saves the swarm's progress as soon as the first flyer passes it.

signal reached(checkpoint: Checkpoint)

const POST_COLOR: Color = Color(0.03, 0.04, 0.06)
const OFF_COLOR: Color = Color(1.0, 1.0, 1.0, 0.35)
const ON_COLOR: Color = Color(1.0, 0.85, 0.35)
const ZONE_SIZE: Vector2 = Vector2(40.0, 1200.0)

var _is_lit: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = ZONE_SIZE
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	add_child(shape)
	body_entered.connect(_on_body_entered)


## Shows the lantern as already used, for restarts from this checkpoint.
func light() -> void:
	_is_lit = true
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _is_lit or not body is PlayerController:
		return
	light()
	reached.emit(self)


## The lantern hangs from above, so it never looks like an obstacle on the ground.
func _draw() -> void:
	draw_line(Vector2(0.0, -400.0), Vector2(0.0, -20.0), POST_COLOR, 3.0)
	var color: Color = ON_COLOR if _is_lit else OFF_COLOR
	if _is_lit:
		for ring: int in 4:
			draw_circle(Vector2.ZERO, 24.0 + ring * 14.0, Color(color, 0.12))
	draw_circle(Vector2.ZERO, 20.0, POST_COLOR)
	draw_circle(Vector2.ZERO, 13.0, color)
