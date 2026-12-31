class_name ClonePickup
extends Area2D

## Placeholder pickup that adds clones to the swarm when a flyer touches it.

signal collected(clone_count: int, collector: PlayerController)

const RADIUS: float = 24.0
const COLOR: Color = Color(1.0, 0.85, 0.35)
const DOT_COLOR: Color = Color(0.05, 0.07, 0.09)

@export var clone_count: int = 2

var _is_collected: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func reset() -> void:
	_is_collected = false
	visible = true


func _on_body_entered(body: Node2D) -> void:
	var collector: PlayerController = body as PlayerController
	if _is_collected or collector == null:
		return
	_is_collected = true
	visible = false
	collected.emit(clone_count, collector)


## Shows one dot per clone.
func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, COLOR)
	for i: int in clone_count:
		var dot_offset: Vector2 = Vector2.from_angle(TAU * i / clone_count) * RADIUS * 0.5
		draw_circle(dot_offset, 5.0, DOT_COLOR)
