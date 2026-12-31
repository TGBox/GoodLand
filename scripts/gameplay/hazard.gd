class_name Hazard
extends Area2D

## Base for everything that kills a flyer on touch.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var player: PlayerController = body as PlayerController
	if player != null:
		player.die()
