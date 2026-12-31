class_name Hazard
extends Area2D

## Base for everything that kills a flyer on touch.


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var flyer: PlayerController = body as PlayerController
	if flyer != null:
		flyer.die()
