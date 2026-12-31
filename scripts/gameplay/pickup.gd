class_name Pickup
extends Area2D

## Base for everything the swarm collects by touching it. Works once per run.

signal collected(collector: PlayerController)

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
	collected.emit(collector)
