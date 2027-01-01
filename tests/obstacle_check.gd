extends Node

## Checks collisions between flyers and obstacles in a running physics world.
## Run with: godot --headless --fixed-fps 60 --path . res://tests/obstacle_check.tscn

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

const TIGHT_GAP: float = 74.0

var _failed: int = 0


func _ready() -> void:
	await _check("Säge tötet", _create_saw(), 30, true)
	await _check("Dornen töten", _create_spikes(), 60, true)
	await _check("Stampfer zerquetscht am Boden", _create_slammer(true), 120, true)
	await _check("Stampfer ohne Gegenstück tötet nicht", _create_slammer(false), 60, false)
	await _check("Ruhender Boden tötet nicht", [_create_floor()], 180, false)
	await _check_wind()
	await _check("Flamme tötet", [_create_vent(0.0)], 10, true)
	await _check("Ruhender Flammenwerfer tötet nicht", [_create_vent(0.5)], 10, false)
	await _check_bounce_cap()
	await _check_gate()
	await _check_gap("Kleine Figur passt durch die Engstelle", 0.6, true)
	await _check_gap("Normale Figur passt durch die Engstelle", 1.0, true)
	await _check_gap("Große Figur passt nicht durch die Engstelle", 1.6, false)
	print("Hindernisse: %s" % ("alles in Ordnung" if _failed == 0 else "%d Fehler" % _failed))
	get_tree().quit(0 if _failed == 0 else 1)


func _check(title: String, obstacles: Array[Node2D], frames: int, should_die: bool) -> void:
	var flyer: PlayerController = await _run(obstacles, frames)
	_report(title, flyer.is_active != should_die, obstacles, flyer)


func _check_wind() -> void:
	for is_flying: bool in [true, false]:
		var wind: WindZone = WindZone.new()
		wind.size = Vector2(4000.0, 4000.0)
		wind.force = Vector2(0.0, -800.0)
		if is_flying:
			Input.action_press("fly")
		var flyer: PlayerController = await _run([wind], 40)
		Input.action_release("fly")
		# Still air lifts less than 300 pixels in this time.
		var is_ok: bool = flyer.position.y < -400.0 if is_flying else flyer.position.y > 40.0
		_report("Aufwind hebt beim Halten" if is_flying else "Loslassen sinkt auch im Aufwind", is_ok, [wind], flyer)


func _check_bounce_cap() -> void:
	var cap: BounceCap = BounceCap.new()
	cap.radius = 400.0
	cap.position = Vector2(60.0, 420.0)
	add_child(cap)
	var flyer: PlayerController = PLAYER_SCENE.instantiate() as PlayerController
	add_child(flyer)
	flyer.reset_to(Vector2.ZERO)
	flyer.is_active = true
	var fastest_rise: float = 0.0
	for i: int in 120:
		await get_tree().physics_frame
		fastest_rise = minf(fastest_rise, flyer.velocity.y)
	_report("Pilz schleudert nach oben", fastest_rise < -400.0, [cap], flyer)


func _check_gate() -> void:
	for has_switch_in_reach: bool in [true, false]:
		var gate: SwitchGate = SwitchGate.new()
		# Tall enough that a falling flyer cannot drop past it.
		gate.size = Vector2(60.0, 6000.0)
		gate.position = Vector2(500.0, 0.0)
		gate.travel = Vector2(0.0, -4000.0)
		gate.switch_offset = Vector2(-460.0, 0.0 if has_switch_in_reach else -900.0)
		var flyer: PlayerController = await _run([gate], 180)
		var title: String = "Schalter öffnet das Tor" if has_switch_in_reach else "Tor bleibt ohne Schalter zu"
		_report(title, (flyer.position.x > 520.0) == has_switch_in_reach, [gate], flyer)


## The opening is as high as the tightest passages in the levels.
func _check_gap(title: String, size_scale: float, should_fit: bool) -> void:
	var walls: Array[Node2D] = []
	for side: float in [-1.0, 1.0]:
		var wall: MovingBlock = MovingBlock.new()
		wall.size = Vector2(300.0, 1000.0)
		wall.position = Vector2(250.0, side * (500.0 + TIGHT_GAP / 2.0))
		add_child(wall)
		walls.append(wall)
	var flyer: PlayerController = PLAYER_SCENE.instantiate() as PlayerController
	add_child(flyer)
	flyer.size_scale = size_scale
	flyer.reset_to(Vector2.ZERO)
	flyer.is_active = true
	for i: int in 240:
		if flyer.position.y > 0.0:
			Input.action_press("fly")
		else:
			Input.action_release("fly")
		await get_tree().physics_frame
	Input.action_release("fly")
	_report(title, (flyer.position.x > 450.0) == should_fit, walls, flyer)


func _run(obstacles: Array[Node2D], frames: int) -> PlayerController:
	for obstacle: Node2D in obstacles:
		add_child(obstacle)
	var flyer: PlayerController = PLAYER_SCENE.instantiate() as PlayerController
	add_child(flyer)
	flyer.reset_to(Vector2.ZERO)
	flyer.is_active = true
	for i: int in frames:
		await get_tree().physics_frame
	return flyer


func _report(title: String, is_ok: bool, obstacles: Array[Node2D], flyer: PlayerController) -> void:
	print("[%s] %s" % ["OK" if is_ok else "FEHLER", title])
	if not is_ok:
		_failed += 1
	flyer.queue_free()
	for obstacle: Node2D in obstacles:
		obstacle.queue_free()
	await get_tree().physics_frame


func _create_floor() -> Node2D:
	var ground: MovingBlock = MovingBlock.new()
	ground.size = Vector2(4000.0, 100.0)
	ground.position = Vector2(0.0, 80.0)
	return ground


func _create_saw() -> Array[Node2D]:
	var saw: Saw = Saw.new()
	saw.position = Vector2(60.0, 40.0)
	return [saw]


func _create_spikes() -> Array[Node2D]:
	var spikes: Spikes = Spikes.new()
	spikes.width = 600.0
	spikes.position = Vector2(0.0, 200.0)
	return [spikes]


func _create_vent(phase: float) -> Node2D:
	var vent: FlameVent = FlameVent.new()
	vent.position = Vector2(0.0, 120.0)
	vent.period = 5.0
	vent.phase = phase
	return vent


func _create_slammer(has_floor: bool) -> Array[Node2D]:
	var slammer: MovingBlock = MovingBlock.new()
	slammer.size = Vector2(1200.0, 100.0)
	slammer.position = Vector2(0.0, -200.0)
	slammer.motion = MovingBlock.Motion.SLAM
	slammer.travel = Vector2(0.0, 220.0)
	slammer.period = 1.5
	var obstacles: Array[Node2D] = [slammer]
	if has_floor:
		obstacles.append(_create_floor())
	return obstacles
