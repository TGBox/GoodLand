class_name Pickup
extends Area2D

## Base for everything the swarm collects by touching it. Works once per run.

signal collected(collector: PlayerController)

var is_collected: bool = false:
	set(value):
		is_collected = value
		visible = not value


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var collector: PlayerController = body as PlayerController
	if is_collected or collector == null:
		return
	is_collected = true
	collected.emit(collector)
