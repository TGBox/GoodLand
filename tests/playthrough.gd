extends Node

## Flies through every level along its route to prove that it can be finished.
## Run with: godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn [-- level_id ...]
## Add a difficulty like "extreme" to play at its speed instead of the easy one.
## Add "solo" after the "--" to lose the swarm at every checkpoint and go on from there with one flyer.
## Add "clumsy" to measure how hard the levels are: one flyer without clones, steered as inaccurately as by a person.
## The number of attempts then shows the difficulty. Add "seed=2" to repeat it with other random values.

const SOLO_ARGUMENT: String = "solo"
const CLUMSY_ARGUMENT: String = "clumsy"
const SEED_PREFIX: String = "seed="
const MAX_ATTEMPTS: int = 25
const MAX_FRAMES: int = 60 * 60 * 12
## The clumsy pilot needs many attempts in hard levels.
const MAX_CLUMSY_ATTEMPTS: int = 40

var _game: Game
var _is_solo: bool = false
var _is_clumsy: bool = false
var _seed: int = 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameManager.is_saving_enabled = false
	GameManager.save = SaveData.new()
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	_is_solo = wanted.has(SOLO_ARGUMENT)
	if _is_solo:
		wanted.remove_at(wanted.find(SOLO_ARGUMENT))
	_is_clumsy = wanted.has(CLUMSY_ARGUMENT)
	if _is_clumsy:
		wanted.remove_at(wanted.find(CLUMSY_ARGUMENT))
	for argument: String in wanted.duplicate():
		if argument.begins_with(SEED_PREFIX):
			_seed = argument.trim_prefix(SEED_PREFIX).to_int()
			wanted.remove_at(wanted.find(argument))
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
	# Nobody watches, so skip the drawing.
	_game.visible = false
	add_child(_game)
	var state: GameState = GameManager.state
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = index + _seed * 1000
	var pilot: Pilot = Pilot.new()
	pilot.is_clumsy = _is_clumsy
	pilot.random.seed = random.seed
	var max_attempts: int = MAX_CLUMSY_ATTEMPTS if _is_clumsy else MAX_ATTEMPTS
	# Every attempt starts at another moment, so timed obstacles are met differently.
	var wait_frames: int = 0
	var losses: PackedStringArray = PackedStringArray()
	_game.get_swarm().flyer_lost.connect(func(spot: Vector2) -> void: losses.append("%d/%d" % [spot.x, spot.y]))
	var frames: int = 0
	var last_checkpoint: int = -1
	while frames < MAX_FRAMES and state.attempts <= max_attempts and state.phase != GameState.Phase.FINISHED:
		await get_tree().physics_frame
		frames += 1
		match state.phase:
			GameState.Phase.READY:
				Input.action_release("fly")
				if _is_clumsy:
					_remove_clones()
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
					_press(pilot.should_fly(_game, LevelRoutes.ROUTES[info.id]))
	Input.action_release("fly")
	var is_finished: bool = state.phase == GameState.Phase.FINISHED
	print("[%s] %s: %d gerettet, %d Sterne, %d Versuche, %d s, Verluste: %s" % [
		"OK" if is_finished else "FEHLER", info.id, state.rescued, info.get_stars(state.rescued), state.attempts, frames / 60.0, ", ".join(losses.slice(-60))
	])
	_game.queue_free()
	await get_tree().process_frame
	return is_finished


func _press_start() -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = "fly"
	event.pressed = true
	Input.parse_input_event(event)


func _press(is_flying: bool) -> void:
	if is_flying:
		Input.action_press("fly")
	else:
		Input.action_release("fly")


## Without clones every crash counts as one attempt.
func _remove_clones() -> void:
	for pickup: Node in _game.level.get_node("Pickups").get_children():
		if pickup is ClonePickup:
			pickup.queue_free()
