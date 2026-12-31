@tool
class_name SwitchGate
extends Node2D

## Closed gate with a glowing switch. The first flyer that touches the switch opens the gate for good.

const COLOR: Color = Color(0.03, 0.04, 0.06)
const PANEL_COLOR: Color = Color(0.1, 0.12, 0.15)
const CLOSED_COLOR: Color = Color(0.95, 0.45, 0.25)
const OPEN_COLOR: Color = Color(0.45, 0.95, 0.65)
const SWITCH_RADIUS: float = 26.0
const OPENING_TIME: float = 0.7

@export var size: Vector2 = Vector2(60.0, 560.0):
	set(value):
		size = value
		queue_redraw()
## Where the gate moves when it opens.
@export var travel: Vector2 = Vector2(0.0, -420.0)
@export var switch_offset: Vector2 = Vector2(-500.0, 0.0):
	set(value):
		switch_offset = value
		queue_redraw()

var _is_open: bool = false
var _body: AnimatableBody2D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_body = AnimatableBody2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	_add_shape(_body, rectangle)
	add_child(_body)

	var button: Area2D = Area2D.new()
	button.position = switch_offset
	button.collision_layer = 0
	button.collision_mask = 2
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = SWITCH_RADIUS
	_add_shape(button, circle)
	button.body_entered.connect(_open)
	add_child(button)


func _add_shape(owner_body: CollisionObject2D, form: Shape2D) -> void:
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = form
	owner_body.add_child(shape)


func _open(_flyer: Node2D) -> void:
	if _is_open:
		return
	_is_open = true
	AudioManager.play(&"checkpoint")
	var tween: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(_body, "position", travel, OPENING_TIME).set_trans(Tween.TRANS_SINE)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var color: Color = OPEN_COLOR if _is_open else CLOSED_COLOR
	var gate: Rect2 = Rect2((_body.position if _body != null else Vector2.ZERO) - size / 2.0, size)
	draw_rect(gate, COLOR)
	draw_rect(gate.grow(-9.0), PANEL_COLOR)
	draw_line(gate.get_center() - Vector2(0.0, size.y * 0.4), gate.get_center() + Vector2(0.0, size.y * 0.4), color, 4.0)
	for ring: int in 3:
		draw_circle(switch_offset, SWITCH_RADIUS + 6.0 + ring * 8.0, Color(color, 0.12))
	draw_circle(switch_offset, SWITCH_RADIUS, COLOR)
	draw_circle(switch_offset, SWITCH_RADIUS * 0.65, color)
