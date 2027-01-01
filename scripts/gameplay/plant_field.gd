class_name PlantField
extends Node2D

## All plants and pebbles of a level. Flyers and rocks push them, and the plants brake flyers a little.
## Only what is near the view moves and is drawn.

## Members need a radius. Bodies in this group move the plants.
const PUSHER_GROUP: StringName = &"plant_pushers"
const CHUNK_WIDTH: float = 320.0
const VIEW_MARGIN: float = 200.0
## Shares of a flyer's speed lost per second of contact. Too weak to fall behind the camera.
const BUSH_DRAG: float = 1.5
const VINE_DRAG: float = 1.0
## Speed in pixels per second that the swinging fruit of a vine or a pebble takes from a flyer.
const FRUIT_NUDGE: float = 30.0
const PEBBLE_NUDGE: float = 12.0
const VINE_COLOR: Color = Color(0.1, 0.22, 0.18)
const FRUIT_COLOR: Color = Color(0.2, 0.38, 0.3)
const FRUIT_SHINE_COLOR: Color = Color(0.34, 0.54, 0.42)
## Vines shorter than this are bare roots in the color of the terrain.
const LEAFY_LENGTH: float = 50.0
const BREEZE: float = 0.05
const MAX_LEAVES: int = 40
const LEAF_TIME: float = 2.2
## Slower contacts neither rustle nor shed leaves.
const RUSTLE_SPEED: float = 150.0
const RUSTLE_PAUSE: float = 0.14

var _layout: PlantLayout
var _shapes: PlantShapes = PlantShapes.new()
var _sprig_chunks: Dictionary[int, Array] = {}
var _vine_chunks: Dictionary[int, Array] = {}
var _sprigs: Array[Sprig] = []
var _vines: Array[Vine] = []
var _pebbles: Array[Pebble] = []
var _winds: Array[WindZone] = []
var _leaves: Array[Leaf] = []
var _pushers: Array[Pusher] = []
var _time: float = 0.0
var _rustle_pause: float = 0.0


## State of one body that moves plants during this physics step.
class Pusher:
	## Null for rocks.
	var flyer: PlayerController
	var position: Vector2
	var radius: float
	var velocity: Vector2


## Loose leaf that drifts down after a plant was hit.
class Leaf:
	var position: Vector2
	var velocity: Vector2
	var angle: float = randf() * TAU
	var age: float = 0.0
	var color: Color = PlantShapes.LEAF_COLORS.pick_random()


func _init(level: Level) -> void:
	# Behind terrain, dangers, pickups and flyers.
	z_index = -1
	_layout = PlantLayout.new(level)
	for sprig: Sprig in _layout.sprigs:
		_get_chunk(_sprig_chunks, sprig.root.x).append(sprig)
	for vine: Vine in _layout.vines:
		_get_chunk(_vine_chunks, vine.points[0].x).append(vine)
	for obstacle: Node in level.get_node("Obstacles").get_children():
		if obstacle is WindZone:
			_winds.append(obstacle as WindZone)
	for spot: Vector3 in _layout.pebbles:
		var pebble: Pebble = Pebble.new()
		pebble.position = Vector2(spot.x, spot.y)
		pebble.radius = spot.z
		add_child(pebble)
		_pebbles.append(pebble)


func _get_chunk(chunks: Dictionary[int, Array], x: float) -> Array:
	return chunks.get_or_add(floori(x / CHUNK_WIDTH), [])


func _physics_process(delta: float) -> void:
	_time += delta
	_rustle_pause -= delta
	_select_visible()
	_read_pushers()
	_move_sprigs(delta)
	_move_vines(delta)
	_move_pebbles()
	_move_leaves(delta)
	queue_redraw()


func _select_visible() -> void:
	_sprigs.clear()
	_vines.clear()
	var camera: Camera2D = get_viewport().get_camera_2d()
	var zoom: float = camera.zoom.x if camera != null else 1.0
	var half_width: float = get_viewport_rect().size.x / zoom / 2.0 + VIEW_MARGIN
	var center: float = camera.global_position.x if camera != null else half_width
	for chunk: int in range(floori((center - half_width) / CHUNK_WIDTH), floori((center + half_width) / CHUNK_WIDTH) + 1):
		_sprigs.append_array(_sprig_chunks.get(chunk, []))
		_vines.append_array(_vine_chunks.get(chunk, []))


## Copies what the plants need to know once, because every plant compares itself with every body.
func _read_pushers() -> void:
	_pushers.clear()
	for node: Node in get_tree().get_nodes_in_group(PUSHER_GROUP):
		var pusher: Pusher = Pusher.new()
		pusher.flyer = node as PlayerController
		pusher.position = (node as Node2D).position
		pusher.radius = node.get(&"radius")
		pusher.velocity = pusher.flyer.velocity if pusher.flyer != null else (node as RigidBody2D).linear_velocity
		_pushers.append(pusher)


## Bodies whose bounds come within reach of a plant.
func _get_pushers_near(spot: Vector2, reach: float) -> Array[Pusher]:
	var near: Array[Pusher] = []
	for pusher: Pusher in _pushers:
		if absf(pusher.position.x - spot.x) < reach + pusher.radius and absf(pusher.position.y - spot.y) < reach + pusher.radius:
			near.append(pusher)
	return near


func _move_sprigs(delta: float) -> void:
	var braked: Dictionary[PlayerController, bool] = {}
	for sprig: Sprig in _sprigs:
		var was_touched: bool = sprig.is_touched
		sprig.is_touched = false
		for pusher: Pusher in _get_pushers_near(sprig.root, sprig.length):
			if not sprig.touch(pusher.position, pusher.radius, pusher.velocity, delta):
				continue
			sprig.is_touched = true
			if sprig.kind != Sprig.Kind.BUSH:
				continue
			if pusher.flyer != null:
				braked[pusher.flyer] = true
			if not was_touched:
				_rustle(sprig.root + sprig.get_direction() * sprig.length * 0.8, pusher.velocity)
		sprig.step(delta, _get_wind(sprig.root))
	for flyer: PlayerController in braked:
		_brake(flyer, BUSH_DRAG * delta)


func _move_vines(delta: float) -> void:
	for vine: Vine in _vines:
		vine.step(delta, _get_wind(vine.get_tip()) + Vector2(sin(_time * 1.3 + vine.points[0].x * 0.01) * 35.0, 0.0))
		var was_touched: bool = vine.is_touched
		vine.is_touched = false
		for pusher: Pusher in _get_pushers_near(vine.points[0], vine.get_length() + vine.fruit_radius):
			var to_fruit: Vector2 = vine.get_tip() - pusher.position
			if not vine.touch(pusher.position, pusher.radius):
				continue
			vine.is_touched = true
			var flyer: PlayerController = pusher.flyer
			if flyer == null or vine.get_length() < LEAFY_LENGTH:
				continue
			_brake(flyer, VINE_DRAG * delta)
			if was_touched:
				continue
			_rustle(vine.points[vine.points.size() / 2], flyer.velocity)
			if flyer.is_active and vine.fruit_radius > 0.0 and to_fruit.length() < pusher.radius + vine.fruit_radius:
				flyer.velocity -= to_fruit.normalized() * FRUIT_NUDGE


func _move_pebbles() -> void:
	for pebble: Pebble in _pebbles:
		var wind: Vector2 = _get_wind(pebble.position)
		if not wind.is_zero_approx():
			pebble.apply_central_force(wind * pebble.mass)
		for pusher: Pusher in _get_pushers_near(pebble.position, pebble.radius):
			var flyer: PlayerController = pusher.flyer
			if flyer != null and flyer.is_active and pebble.kick(flyer.position, flyer.radius, flyer.velocity):
				flyer.velocity -= (pebble.position - flyer.position).normalized() * PEBBLE_NUDGE


func _move_leaves(delta: float) -> void:
	for leaf: Leaf in _leaves:
		leaf.age += delta
		var drift: Vector2 = Vector2(sin(leaf.age * 5.0 + leaf.angle) * 40.0, 70.0) + _get_wind(leaf.position) * 0.5
		leaf.velocity = leaf.velocity.lerp(drift, minf(3.0 * delta, 1.0))
		leaf.position += leaf.velocity * delta
		leaf.angle += leaf.velocity.x * 0.03 * delta
	_leaves = _leaves.filter(func(leaf: Leaf) -> bool: return leaf.age < LEAF_TIME)


func _rustle(spot: Vector2, velocity: Vector2) -> void:
	if velocity.length() < RUSTLE_SPEED:
		return
	if _leaves.size() < MAX_LEAVES and randf() < 0.5:
		var leaf: Leaf = Leaf.new()
		leaf.position = spot
		leaf.velocity = velocity * 0.5 + Vector2(randf_range(-60.0, 60.0), randf_range(-120.0, 0.0))
		_leaves.append(leaf)
	if _rustle_pause <= 0.0:
		_rustle_pause = RUSTLE_PAUSE
		AudioManager.play(&"rustle", randf_range(0.8, 1.2))


func _brake(flyer: PlayerController, share: float) -> void:
	if flyer.is_active:
		flyer.velocity *= 1.0 - share


func _get_wind(spot: Vector2) -> Vector2:
	var wind: Vector2 = Vector2.ZERO
	for zone: WindZone in _winds:
		if Rect2(-zone.size / 2.0, zone.size).has_point(zone.transform.affine_inverse() * spot):
			wind += zone.force
	return wind


func _draw() -> void:
	for vine: Vine in _vines:
		_draw_vine(vine)
	for sprig: Sprig in _sprigs:
		var sway: float = sin(_time * 1.6 + sprig.root.x * 0.013) * BREEZE
		draw_mesh(_shapes.get_mesh(sprig), null, Transform2D(sprig.rest_angle + sprig.bend + sway, Vector2.ONE * sprig.length, 0.0, sprig.root))
	for leaf: Leaf in _leaves:
		draw_set_transform(leaf.position, leaf.angle)
		var color: Color = Color(leaf.color, minf((LEAF_TIME - leaf.age) * 2.0, 1.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-7.0, 0.0), Vector2(0.0, -3.5), Vector2(7.0, 0.0), Vector2(0.0, 3.5)]), color)


func _draw_vine(vine: Vine) -> void:
	if vine.get_length() < LEAFY_LENGTH:
		draw_polyline(vine.points, PlantShapes.GRASS_COLOR, 2.0)
		draw_circle(vine.get_tip(), 3.0, PlantShapes.GRASS_COLOR)
		return
	draw_polyline(vine.points, VINE_COLOR, 3.5)
	for i: int in range(1, vine.points.size()):
		var along: Vector2 = (vine.points[i] - vine.points[i - 1]).normalized()
		var side: Vector2 = along.orthogonal() * (1.0 if i % 2 == 0 else -1.0)
		var tip: Vector2 = vine.points[i] + side * 11.0 + along * 7.0
		draw_primitive(
			PackedVector2Array([vine.points[i] - along * 3.0, tip, vine.points[i] + along * 4.0]),
			PackedColorArray([PlantShapes.LEAF_COLORS[i % 3]]), PackedVector2Array()
		)
	if vine.fruit_radius > 0.0:
		draw_circle(vine.get_tip(), vine.fruit_radius, FRUIT_COLOR)
		draw_circle(vine.get_tip() - Vector2.ONE * vine.fruit_radius * 0.3, vine.fruit_radius * 0.3, FRUIT_SHINE_COLOR)
