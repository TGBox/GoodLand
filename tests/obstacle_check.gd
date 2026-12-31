extends Node

## Checks collisions between flyers and obstacles in a running physics world.
## Run with: godot --headless --fixed-fps 60 --path . res://tests/obstacle_check.tscn

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

var _failed: int = 0


func _ready() -> void:
	await _check("Säge tötet", _create_saw(), 30, true)
	await _check("Dornen töten", _create_spikes(), 60, true)
	await _check("Stampfer zerquetscht am Boden", _create_slammer(true), 120, true)
	await _check("Stampfer ohne Gegenstück tötet nicht", _create_slammer(false), 60, false)
	await _check("Ruhender Boden tötet nicht", [_create_floor()], 180, false)
	await _check_wind()
	print("Hindernisse: %s" % ("alles in Ordnung" if _failed == 0 else "%d Fehler" % _failed))
	get_tree().quit(0 if _failed == 0 else 1)


func _check(title: String, obstacles: Array[Node2D], frames: int, should_die: bool) -> void:
	var flyer: PlayerController = await _run(obstacles, frames)
	_report(title, flyer.is_active != should_die, obstacles, flyer)


func _check_wind() -> void:
	var wind: WindZone = WindZone.new()
	wind.size = Vector2(4000.0, 4000.0)
	wind.force = Vector2(0.0, -2000.0)
	var flyer: PlayerController = await _run([wind], 40)
	_report("Aufwind trägt", flyer.position.y < 0.0, [wind], flyer)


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
