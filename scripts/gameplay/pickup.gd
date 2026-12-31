@tool
class_name Pickup
extends Area2D

## Base for everything the swarm collects by touching it. Works once per run.

signal collected(collector: PlayerController)

const BOB_HEIGHT: float = 5.0

var _is_collected: bool = false
var _time: float = 0.0
var _origin: Vector2


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	_origin = position
	_time = position.x * 0.01
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_time += delta
	position = _origin + Vector2(0.0, sin(_time * 2.5) * BOB_HEIGHT)


func draw_glow(color: Color, radius: float) -> void:
	for ring: int in 4:
		draw_circle(Vector2.ZERO, radius + 6.0 + ring * 7.0, Color(color, 0.12))


func _on_body_entered(body: Node2D) -> void:
	var collector: PlayerController = body as PlayerController
	if _is_collected or collector == null:
		return
	_is_collected = true
	visible = false
	collected.emit(collector)
