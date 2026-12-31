extends Node

## Flies through every level along its route to prove that it can be finished.
## Run with: godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn [-- level_id ...]
## Add a difficulty like "extreme" to play at its speed instead of the easy one.
## Add "solo" after the "--" to lose the swarm at every checkpoint and go on from there with one flyer.

const SOLO_ARGUMENT: String = "solo"
const MAX_ATTEMPTS: int = 25
const MAX_FRAMES: int = 60 * 60 * 12
## Seconds the pilot looks ahead on the route.
const LOOK_AHEAD: float = 0.12

var _game: Game
var _is_solo: bool = false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameManager.is_saving_enabled = false
	GameManager.save = SaveData.new()
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	_is_solo = wanted.has(SOLO_ARGUMENT)
	if _is_solo:
		wanted.remove_at(wanted.find(SOLO_ARGUMENT))
	GameManager.save.difficulty_id = GameManager.difficulties[0].id
	for difficulty: Difficulty in GameManager.difficulties:
		if wanted.has(difficulty.id):
			GameManager.save.difficulty_id = difficulty.id
			wanted.remove_at(wanted.find(difficulty.id))
	var failed: int = 0
	for i: int in GameManager.levels.size():
		var info: LevelInfo = GameManager.levels[i]
		if not wanted.is_empty() and not wanted.has(info.id):
			continue
		if not await _play_level(i, info):
			failed += 1
	print("Durchlauf: %s" % ("alle Level geschafft" if failed == 0 else "%d Level nicht geschafft" % failed))
	get_tree().quit(0 if failed == 0 else 1)


func _play_level(index: int, info: LevelInfo) -> bool:
	GameManager.level_index = index
	_game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	add_child(_game)
	var state: GameState = GameManager.state
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = index
	# Every attempt starts at another moment, so timed obstacles are met differently.
	var wait_frames: int = 0
	var losses: PackedStringArray = PackedStringArray()
	_game.get_swarm().flyer_lost.connect(func(spot: Vector2) -> void: losses.append("%d/%d" % [spot.x, spot.y]))
	var frames: int = 0
	var last_checkpoint: int = -1
	while frames < MAX_FRAMES and state.attempts <= MAX_ATTEMPTS and state.phase != GameState.Phase.FINISHED:
		await get_tree().physics_frame
		frames += 1
		match state.phase:
			GameState.Phase.READY:
				Input.action_release("fly")
				wait_frames -= 1
				if wait_frames <= 0:
					_press_start()
			GameState.Phase.RUNNING:
				wait_frames = random.randi_range(1, 200)
				if _is_solo and state.checkpoint_index > last_checkpoint:
					last_checkpoint = state.checkpoint_index
					state.checkpoint_count = 1
					_game.get_swarm().lose_all()
				elif _game.get_swarm().get_count() > 0:
					_steer(LevelRoutes.ROUTES[info.id])
	Input.action_release("fly")
	var is_finished: bool = state.phase == GameState.Phase.FINISHED
	print("[%s] %s: %d gerettet, %d Sterne, %d Versuche, %d s, Verluste: %s" % [
		"OK" if is_finished else "FEHLER", info.id, state.rescued, info.get_stars(state.rescued), state.attempts, frames / 60.0, ", ".join(losses.slice(-20))
	])
	_game.queue_free()
	await get_tree().process_frame
	return is_finished


func _press_start() -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = "fly"
	event.pressed = true
	Input.parse_input_event(event)


func _steer(route: PackedVector2Array) -> void:
	var center: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2.ZERO
	var count: int = 0
	for flyer: Node in _game.get_swarm().get_children():
		var player: PlayerController = flyer as PlayerController
		if player.is_active:
			center += player.position
			velocity += player.velocity
			count += 1
	if count == 0:
		return
	center /= count
	velocity /= count
	var predicted: Vector2 = center + velocity * LOOK_AHEAD
	if predicted.y > _get_route_y(route, predicted.x):
		Input.action_press("fly")
	else:
		Input.action_release("fly")


func _get_route_y(route: PackedVector2Array, x: float) -> float:
	for i: int in range(1, route.size()):
		if x < route[i].x:
			var share: float = clampf(inverse_lerp(route[i - 1].x, route[i].x, x), 0.0, 1.0)
			return lerpf(route[i - 1].y, route[i].y, share)
	return route[-1].y
