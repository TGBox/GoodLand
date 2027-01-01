class_name Pilot
extends RefCounted

## Steers the swarm in automated runs. It follows the route of a level and looks ahead to dodge moving dangers.
## The clumsy pilot aims inaccurately and reacts late like a person, which makes it a measure of difficulty.

const STEP_TIME: float = 0.1
const SUB_STEPS: int = 2
const STEP_COUNT: int = 13
const MAX_BRANCHES: int = 30
## Frames between two decisions at normal game speed.
const FRAMES_PER_PLAN: int = 5
const HIT_COST: float = 1000.0
const NEAR_COST: float = 45.0
const BUMP_COST: float = 25.0
const SAFE_MARGIN: float = 16.0
## Who aims badly keeps more distance.
const CLUMSY_MARGIN: float = 75.0
const CLUMSY_OFFSET: float = 42.0
## Frames between a decision and the key press. People know roughly how slow they are and aim ahead.
const CLUMSY_DELAY: Vector2i = Vector2i(3, 15)

var is_clumsy: bool = false
var random: RandomNumberGenerator = RandomNumberGenerator.new()

var _frame: int = 0
var _aim_offset: float = 0.0
var _aim_target: float = 0.0
var _wanted: bool = false
var _delay: int = 0
var _query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
var _circle: CircleShape2D = CircleShape2D.new()
var _saws: Array[Saw] = []
var _vents: Array[FlameVent] = []
var _blocks: Array[MovingBlock] = []
var _spikes: Array[Rect2] = []
var _winds: Array[WindZone] = []


## One possible future of the swarm.
class Branch:
	var position: Vector2
	var velocity: Vector2
	var lift: float
	var cost: float
	var first: bool


func _init() -> void:
	_query.shape = _circle
	_query.collision_mask = 1


## Call once per physics frame while the swarm flies. Returns whether the key should be held.
func should_fly(game: Game, route: PackedVector2Array) -> bool:
	_frame += 1
	# A faster game moves further per frame, so decide more often. People do not get faster, though.
	var interval: int = FRAMES_PER_PLAN if is_clumsy else maxi(roundi(FRAMES_PER_PLAN / Engine.time_scale), 2)
	if _frame % interval == 1:
		var wish: bool = _plan(game, route)
		if wish != _wanted:
			_wanted = wish
			_delay = random.randi_range(CLUMSY_DELAY.x, CLUMSY_DELAY.y) if is_clumsy else 0
	_delay -= 1
	if _delay >= 0:
		return not _wanted
	return _wanted


func _plan(game: Game, route: PackedVector2Array) -> bool:
	var players: Array[PlayerController] = []
	var center: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2.ZERO
	for child: Node in game.get_swarm().get_children():
		var player: PlayerController = child as PlayerController
		if player.is_active:
			players.append(player)
			center += player.position
			velocity += player.velocity
	if players.is_empty():
		return false
	center /= players.size()
	velocity /= players.size()
	var spread: float = 0.0
	for player: PlayerController in players:
		spread = maxf(spread, absf(player.position.y - center.y))
	if is_clumsy:
		if random.randf() < 0.12:
			_aim_target = random.randf_range(-CLUMSY_OFFSET, CLUMSY_OFFSET)
		_aim_offset = lerpf(_aim_offset, _aim_target, 0.2)
		center.y += _aim_offset
	_collect(game.level, center.x)
	return _search(game, route, players[0], center, velocity, (CLUMSY_MARGIN if is_clumsy else SAFE_MARGIN) + minf(spread, 45.0))


func _collect(level: Level, x: float) -> void:
	_saws.clear()
	_vents.clear()
	_blocks.clear()
	_spikes.clear()
	_winds.clear()
	var excluded: Array[RID] = []
	for node: Node in level.get_node("Obstacles").get_children():
		var obstacle: Node2D = node as Node2D
		if obstacle is WindZone:
			if absf(obstacle.position.x - x) < (obstacle as WindZone).size.x / 2.0 + 600.0:
				_winds.append(obstacle)
		elif obstacle is MovingBlock:
			excluded.append((obstacle as MovingBlock).get_rid())
			if absf(obstacle.position.x - x) < 800.0:
				_blocks.append(obstacle)
		elif absf(obstacle.position.x - x) > 850.0:
			continue
		elif obstacle is Saw:
			_saws.append(obstacle)
		elif obstacle is FlameVent:
			_vents.append(obstacle)
		elif obstacle is Spikes:
			var spikes: Spikes = obstacle as Spikes
			_spikes.append(spikes.transform * Rect2(-spikes.width / 2.0, -spikes.height * 0.8, spikes.width, spikes.height * 0.8))
	_query.exclude = excluded


func _search(game: Game, route: PackedVector2Array, flyer: PlayerController, center: Vector2, velocity: Vector2, margin: float) -> bool:
	var space: PhysicsDirectSpaceState2D = game.get_world_2d().direct_space_state
	var model: FlightModel = FlightModel.new(flyer.settings)
	model.tempo_scale = flyer.tempo_scale
	var radius: float = flyer.radius
	_circle.radius = radius
	var start: Branch = Branch.new()
	start.position = center
	start.velocity = velocity
	start.lift = flyer._flight._lift
	if is_clumsy:
		_wait_for_reaction(start, model)
	var branches: Array[Branch] = [start]
	var left_edge: float = game.get_node("Camera2D").position.x - Game.VIEW_SIZE.x / 2.0
	for step: int in STEP_COUNT:
		var time: float = (step + 1) * STEP_TIME
		var best: Dictionary[int, Branch] = {}
		for branch: Branch in branches:
			for is_flying: bool in [false, true]:
				var next: Branch = Branch.new()
				next.velocity = branch.velocity
				next.position = branch.position
				model._lift = branch.lift
				var wind: Vector2 = _get_wind(next.position)
				for i: int in SUB_STEPS:
					next.velocity = model.step(next.velocity, is_flying, false, STEP_TIME / SUB_STEPS, wind)
					next.position += next.velocity * STEP_TIME / SUB_STEPS
				next.lift = model._lift
				next.first = is_flying if step == 0 else branch.first
				next.cost = branch.cost + absf(next.position.y - get_route_y(route, next.position.x)) * 0.04 - (next.position.x - branch.position.x) * 0.02
				_query.transform = Transform2D(0.0, next.position)
				if not space.intersect_shape(_query, 1).is_empty():
					next.cost += BUMP_COST
					next.position.y = branch.position.y
					next.position.x = lerpf(branch.position.x, next.position.x, 0.5)
					next.velocity.y = 0.0
				var distance: float = _get_danger_distance(next.position, time) - radius
				if distance < 0.0:
					next.cost += HIT_COST
				elif distance < margin:
					next.cost += NEAR_COST * (1.0 - distance / margin)
				if next.position.y > 800.0 or next.position.x < left_edge + 210.0 * time:
					next.cost += HIT_COST
				var key: int = int(next.position.y / 14.0) * 1000 + int((next.velocity.y + 2000.0) / 90.0)
				if not best.has(key) or best[key].cost > next.cost:
					best[key] = next
		branches.assign(best.values())
		if branches.size() > MAX_BRANCHES:
			branches.sort_custom(func(a: Branch, b: Branch) -> bool: return a.cost < b.cost)
			branches.resize(MAX_BRANCHES)
	var winner: Branch = branches[0]
	for branch: Branch in branches:
		if branch.cost < winner.cost:
			winner = branch
	return winner.first


func _wait_for_reaction(branch: Branch, model: FlightModel) -> void:
	var seconds: float = (CLUMSY_DELAY.x + CLUMSY_DELAY.y) / 2.0 / 60.0 * Engine.time_scale
	model._lift = branch.lift
	for i: int in SUB_STEPS:
		branch.velocity = model.step(branch.velocity, Input.is_action_pressed("fly"), false, seconds / SUB_STEPS, _get_wind(branch.position))
		branch.position += branch.velocity * seconds / SUB_STEPS
	branch.lift = model._lift


func _get_wind(spot: Vector2) -> Vector2:
	var wind: Vector2 = Vector2.ZERO
	for zone: WindZone in _winds:
		if absf(zone.position.x - spot.x) < zone.size.x / 2.0 and absf(zone.position.y - spot.y) < zone.size.y / 2.0:
			wind += zone.force
	return wind


## Distance from a spot to the nearest danger at a moment in the future.
func _get_danger_distance(spot: Vector2, time: float) -> float:
	var nearest: float = INF
	for saw: Saw in _saws:
		var center: Vector2 = saw._origin + saw.travel * Oscillation.swing(saw._time + time, saw.period, saw.phase)
		nearest = minf(nearest, center.distance_to(spot) - saw.radius * 0.92)
	for area: Rect2 in _spikes:
		nearest = minf(nearest, _get_distance(area, spot))
	for vent: FlameVent in _vents:
		# A little earlier and later too, so the pilot never cuts it too close.
		if FlameVent.is_burning(fposmod((vent._time + time + 0.06) / vent.period + vent.phase, 1.0)) or FlameVent.is_burning(fposmod((vent._time + time - 0.06) / vent.period + vent.phase, 1.0)):
			var area: Rect2 = Rect2(-FlameVent.WIDTH * 0.35, -vent.length * 0.9, FlameVent.WIDTH * 0.7, vent.length * 0.9)
			nearest = minf(nearest, _get_distance(area, vent.transform.affine_inverse() * spot))
	for block: MovingBlock in _blocks:
		var moment: float = block._time + time
		var progress: float = (
			Oscillation.slam(moment, block.period, block.phase) if block.motion == MovingBlock.Motion.SLAM
			else Oscillation.swing(moment, block.period, block.phase)
		)
		var frame: Transform2D = Transform2D(block.rotation + block.spin_speed * time, block._origin + block.travel * progress)
		nearest = minf(nearest, _get_distance(Rect2(-block.size / 2.0, block.size), frame.affine_inverse() * spot))
	return nearest


func _get_distance(area: Rect2, spot: Vector2) -> float:
	return spot.distance_to(spot.clamp(area.position, area.end))


static func get_route_y(route: PackedVector2Array, x: float) -> float:
	for i: int in range(1, route.size()):
		if x < route[i].x:
			var share: float = clampf(inverse_lerp(route[i - 1].x, route[i].x, x), 0.0, 1.0)
			return lerpf(route[i - 1].y, route[i].y, share)
	return route[-1].y
