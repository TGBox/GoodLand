@tool
class_name WindZone
extends Area2D

## Air current that carries every flyer inside it along.

const STREAK_COLOR: Color = Color(1.0, 1.0, 1.0, 0.35)
const STREAK_AREA: float = 9000.0

@export var size: Vector2 = Vector2(300.0, 500.0):
	set(value):
		size = value
		queue_redraw()
## Speed in pixels per second that the current adds. Falling reaches 650, rising 420.
@export var force: Vector2 = Vector2(0.0, -900.0)

var _time: float = 0.0


func _ready() -> void:
	# Streaks never show on top of the terrain.
	z_index = -1
	if Engine.is_editor_hint():
		set_process(false)
		return
	collision_layer = 0
	collision_mask = 2
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = size
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = rectangle
	add_child(shape)
	body_entered.connect(_change_wind.bind(1.0))
	body_exited.connect(_change_wind.bind(-1.0))


func _change_wind(body: Node2D, factor: float) -> void:
	var flyer: PlayerController = body as PlayerController
	if flyer != null:
		flyer.wind += force * factor


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Streaks drift along the force and wrap around inside the zone.
func _draw() -> void:
	var count: int = roundi(size.x * size.y / STREAK_AREA)
	var direction: Vector2 = force.normalized()
	for i: int in count:
		var speed: float = 0.35 + 0.3 * fposmod(i * 0.37, 1.0)
		var cell: Vector2 = Vector2(fposmod(i * 0.618, 1.0), fposmod(i * 0.414, 1.0)) + direction * _time * speed
		var spot: Vector2 = (cell.posmod(1.0) - Vector2(0.5, 0.5)) * size
		var tail: Vector2 = (spot - direction * 34.0).clamp(-size / 2.0, size / 2.0)
		draw_line(tail, spot, STREAK_COLOR, 2.0, true)
