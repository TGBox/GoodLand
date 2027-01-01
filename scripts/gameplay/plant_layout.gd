class_name PlantLayout
extends RefCounted

## Decides where plants and pebbles grow in a level. The same level always gets the same plants.
## They keep away from dangers, switches and pickups, so they never hide them.

const GRASS_SPACING: float = 24.0
const FERN_SPACING: Vector2 = Vector2(90.0, 260.0)
const BUSH_SPACING: Vector2 = Vector2(230.0, 460.0)
const TENDRIL_SPACING: Vector2 = Vector2(30.0, 90.0)
const VINE_SPACING: Vector2 = Vector2(210.0, 420.0)
const PEBBLE_SPACING: Vector2 = Vector2(350.0, 800.0)
## Free space around everything a player has to see early.
const CLEARANCE: float = 70.0
## Lower passages only get grass and tendrils.
const MIN_OPEN_HEIGHT: float = 220.0
## Share of the open height that a vine may take up.
const VINE_SHARE: float = 0.42
const VINE_LENGTH: Vector2 = Vector2(70.0, 190.0)
const FRUIT_CHANCE: float = 0.4
## Height of the view. Nothing lies further apart.
const MAX_HEIGHT: float = 720.0

var sprigs: Array[Sprig] = []
var vines: Array[Vine] = []
## Centre and radius of each pebble.
var pebbles: Array[Vector3] = []
## Areas that stay free of everything.
var clear_areas: Array[Rect2] = []

var _polygons: Array[PackedVector2Array] = []
var _bounds: Array[Rect2] = []
var _random: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(level: Level) -> void:
	_collect_clear_areas(level)
	var planted: Array[PackedVector2Array] = []
	for block: Node in level.get_node("Terrain").get_children():
		for child: Node in block.get_children():
			var shape: CollisionPolygon2D = child as CollisionPolygon2D
			if shape == null:
				continue
			var polygon: PackedVector2Array = (block as Node2D).transform * shape.transform * shape.polygon
			_polygons.append(polygon)
			_bounds.append(_get_bounds(polygon))
			if block is SilhouetteBlock and (block as SilhouetteBlock).has_plants:
				planted.append(polygon)
	for polygon: PackedVector2Array in planted:
		_plant(polygon)


## Solid ground at this spot.
func is_solid(spot: Vector2) -> bool:
	for i: int in _polygons.size():
		if _bounds[i].has_point(spot) and Geometry2D.is_point_in_polygon(spot, _polygons[i]):
			return true
	return false


func is_clear(area: Rect2) -> bool:
	return not clear_areas.any(func(other: Rect2) -> bool: return other.intersects(area))


func _collect_clear_areas(level: Level) -> void:
	for obstacle: Node in level.get_node("Obstacles").get_children():
		if obstacle is WindZone or obstacle is LooseRock:
			continue
		for area: Rect2 in _get_obstacle_areas(obstacle as Node2D):
			clear_areas.append(area.grow(CLEARANCE))
	for pickup: Node2D in level.get_node("Pickups").get_children():
		clear_areas.append(_around(pickup.position, 30.0 + CLEARANCE))
	for checkpoint: Node2D in level.get_node("Checkpoints").get_children():
		clear_areas.append(Rect2(checkpoint.position - Vector2(50.0, 400.0), Vector2(100.0, 470.0)))
	clear_areas.append(_around((level.get_node("Exit") as Node2D).position, 220.0))


## Everything an obstacle covers on its whole path.
func _get_obstacle_areas(obstacle: Node2D) -> Array[Rect2]:
	if obstacle is Spikes:
		var spikes: Spikes = obstacle as Spikes
		return [obstacle.transform * Rect2(-spikes.width / 2.0, -spikes.height, spikes.width, spikes.height)]
	if obstacle is FlameVent:
		var length: float = (obstacle as FlameVent).length
		return [obstacle.transform * Rect2(-FlameVent.WIDTH / 2.0, -length, FlameVent.WIDTH, length)]
	if obstacle is Saw:
		var saw: Saw = obstacle as Saw
		var start: Rect2 = _around(saw.position, saw.radius)
		return [start.merge(Rect2(start.position + saw.travel, start.size))]
	if obstacle is MovingBlock:
		var block: MovingBlock = obstacle as MovingBlock
		var rest: Rect2 = block.transform * Rect2(-block.size / 2.0, block.size)
		if block.spin_speed != 0.0:
			rest = _around(block.position, block.size.length() / 2.0)
		return [rest.merge(Rect2(rest.position + block.travel, rest.size))]
	if obstacle is SwitchGate:
		var gate: SwitchGate = obstacle as SwitchGate
		return [Rect2(gate.position - gate.size / 2.0, gate.size), _around(gate.position + gate.switch_offset, SwitchGate.SWITCH_RADIUS)]
	if obstacle is BounceCap:
		return [_around(obstacle.position, (obstacle as BounceCap).radius)]
	return [_around(obstacle.position, 100.0)]


func _around(center: Vector2, radius: float) -> Rect2:
	return Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0)


func _get_bounds(polygon: PackedVector2Array) -> Rect2:
	var bounds: Rect2 = Rect2(polygon[0], Vector2.ZERO)
	for point: Vector2 in polygon:
		bounds = bounds.expand(point)
	return bounds


func _plant(polygon: PackedVector2Array) -> void:
	_random.seed = hash(polygon)
	var outward: float = -1.0 if Geometry2D.is_polygon_clockwise(polygon) else 1.0
	var floor_edges: Array[PackedVector2Array] = []
	var ceiling_edges: Array[PackedVector2Array] = []
	for i: int in polygon.size():
		var edge: PackedVector2Array = PackedVector2Array([polygon[i], polygon[(i + 1) % polygon.size()]])
		# The far sides of the terrain lie outside the view.
		if maxf(edge[0].y, edge[1].y) < 0.0 or minf(edge[0].y, edge[1].y) > MAX_HEIGHT:
			continue
		var normal_y: float = (edge[1] - edge[0]).orthogonal().normalized().y * outward
		# Steep walls stay bare.
		if normal_y < -0.5:
			floor_edges.append(edge)
		elif normal_y > 0.5:
			ceiling_edges.append(edge)
	_spread(floor_edges, Vector2.ONE * GRASS_SPACING, _add_grass)
	_spread(floor_edges, FERN_SPACING, _add_fern)
	_spread(floor_edges, BUSH_SPACING, _add_bush)
	_spread(floor_edges, PEBBLE_SPACING, _add_pebble)
	_spread(ceiling_edges, TENDRIL_SPACING, _add_tendril)
	_spread(ceiling_edges, VINE_SPACING, _add_vine_group.bind(ceiling_edges))


## Walks along the edges and calls add with a root at random distances.
func _spread(edges: Array[PackedVector2Array], spacing: Vector2, add: Callable) -> void:
	var next: float = _random.randf() * spacing.y
	for edge: PackedVector2Array in edges:
		var length: float = edge[0].distance_to(edge[1])
		while next < length:
			add.call(edge[0].lerp(edge[1], next / length))
			next += _random.randf_range(spacing.x, spacing.y)
		next -= length


func _add_grass(root: Vector2) -> void:
	if _is_bare(root, -1.0):
		_add_sprig(Sprig.Kind.GRASS, root + Vector2(0.0, 2.0), _random.randf_range(10.0, 20.0), _random.randf_range(-0.25, 0.25))


func _add_fern(root: Vector2) -> void:
	var height: float = _random.randf_range(28.0, 46.0)
	if _has_room(Rect2(root.x - height / 2.0, root.y - height, height, height), root, -1.0):
		for lean: float in [-0.6, 0.0, 0.6]:
			_add_sprig(Sprig.Kind.FERN, root + Vector2(0.0, 3.0), height * (1.0 - 0.3 * absf(lean)), lean + _random.randf_range(-0.15, 0.15))


func _add_bush(root: Vector2) -> void:
	var height: float = _random.randf_range(48.0, 82.0)
	if not _has_room(Rect2(root.x - height, root.y - height, height * 2.0, height), root, -1.0):
		return
	var count: int = _random.randi_range(7, 9)
	for i: int in count:
		var lean: float = lerpf(-1.1, 1.1, float(i) / (count - 1))
		_add_sprig(Sprig.Kind.BUSH, root + Vector2(lean * 9.0, 6.0), height * (1.0 - 0.3 * absf(lean)) * _random.randf_range(0.85, 1.05), lean)


func _add_pebble(root: Vector2) -> void:
	var radius: float = _random.randf_range(7.0, 12.0)
	var center: Vector2 = root - Vector2(0.0, radius + 4.0)
	if _has_room(_around(center, radius), root, -1.0):
		pebbles.append(Vector3(center.x, center.y, radius))


## Short hanging root, present in tight passages too.
func _add_tendril(root: Vector2) -> void:
	if _is_bare(root, 1.0):
		vines.append(Vine.new(root + Vector2(0.0, -3.0), _random.randf_range(14.0, 40.0)))


func _add_vine_group(root: Vector2, edges: Array[PackedVector2Array]) -> void:
	var x: float = root.x
	for i: int in _random.randi_range(2, 4):
		_add_vine(_find_root(edges, x))
		x += _random.randf_range(20.0, 42.0)


func _add_vine(root: Vector2) -> void:
	if not root.is_finite():
		return
	var length: float = minf(_random.randf_range(VINE_LENGTH.x, VINE_LENGTH.y), _get_open_height(root, 1.0) * VINE_SHARE)
	var fruit_radius: float = _random.randf_range(7.0, 11.0) if _random.randf() < FRUIT_CHANCE else 0.0
	if _has_room(Rect2(root.x - 20.0, root.y, 40.0, length + fruit_radius), root, 1.0):
		vines.append(Vine.new(root + Vector2(0.0, -4.0), length, fruit_radius))


## Point of the edges at this horizontal position, or infinity next to them.
func _find_root(edges: Array[PackedVector2Array], x: float) -> Vector2:
	for edge: PackedVector2Array in edges:
		var share: float = inverse_lerp(edge[0].x, edge[1].x, x)
		if share >= 0.0 and share <= 1.0:
			return edge[0].lerp(edge[1], share)
	return Vector2.INF


func _add_sprig(kind: Sprig.Kind, root: Vector2, length: float, lean: float) -> void:
	var sprig: Sprig = Sprig.new(kind, root, length, lean - PI / 2.0)
	sprig.variant = _random.randi()
	sprigs.append(sprig)


## Surface that is neither buried in other terrain nor part of a clear area.
func _is_bare(root: Vector2, side: float) -> bool:
	return not is_solid(root + Vector2(0.0, side * 5.0)) and is_clear(Rect2(root, Vector2.ONE))


func _has_room(area: Rect2, root: Vector2, side: float) -> bool:
	return is_clear(area) and _is_bare(root, side) and _get_open_height(root, side) >= MIN_OPEN_HEIGHT


## Distance from a root to the opposite terrain. Side is 1 below a ceiling and -1 above a floor.
func _get_open_height(root: Vector2, side: float) -> float:
	var nearest: float = MAX_HEIGHT
	for i: int in _polygons.size():
		if root.x < _bounds[i].position.x or root.x > _bounds[i].end.x:
			continue
		var polygon: PackedVector2Array = _polygons[i]
		for j: int in polygon.size():
			var from: Vector2 = polygon[j]
			var to: Vector2 = polygon[(j + 1) % polygon.size()]
			if is_equal_approx(from.x, to.x) or (root.x - from.x) * (root.x - to.x) > 0.0:
				continue
			var distance: float = (lerpf(from.y, to.y, inverse_lerp(from.x, to.x, root.x)) - root.y) * side
			if distance > 5.0:
				nearest = minf(nearest, distance)
	return nearest
