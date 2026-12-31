extends Node2D

## Runs one level: scrolling, checkpoints, losing, rescuing and restarting.

## Ignores presses right after a run ends, so a held or late press does not skip the result.
const RESTART_DELAY: float = 0.4
## The camera starts this far ahead of the swarm.
const CAMERA_LEAD: float = 240.0

## How far the swarm may fly ahead of the screen centre before the camera speeds up.
@export var max_lead: float = 160.0

var _time_since_end: float = 0.0
var _attempts: int = 0
var _snapshot: RunSnapshot
var _level: Level

@onready var _swarm: Swarm = $Swarm
@onready var _camera: ShakeCamera = $Camera2D
@onready var _background: Background = $Background
@onready var _status_label: Label = $HUD/StatusLabel
@onready var _message_label: Label = $HUD/MessageLabel
@onready var _result_panel: ResultPanel = $HUD/ResultPanel
@onready var _pause_menu: PauseMenu = $HUD/PauseMenu


func _ready() -> void:
	_level = (load(LevelCatalog.get_scene_path(GameManager.level_index)) as PackedScene).instantiate() as Level
	add_child(_level)
	# Behind the swarm, so wind and moving parts are up to date before the flyers move.
	move_child(_level, _swarm.get_index())
	_background.setup(_level.sky_top, _level.sky_bottom)
	GameManager.score_changed.connect(_on_score_changed)
	_pause_menu.checkpoint_requested.connect(_start_run)
	_pause_menu.restart_requested.connect(_on_restart_requested)
	_result_panel.retry_requested.connect(_on_restart_requested)
	($HUD/PauseButton as Button).pressed.connect(_pause_menu.open)
	for pickup: Pickup in _level.get_pickups():
		pickup.collected.connect(_on_pickup_collected.bind(pickup))
	_swarm.flyer_lost.connect(_on_flyer_lost)
	_swarm.flyer_rescued.connect(_on_flyer_rescued)
	_restart_level()
	_set_phase(GameState.Phase.READY)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart") and GameManager.state.phase != GameState.Phase.FINISHED:
		_start_run()
	elif event.is_action_pressed("fly"):
		match GameManager.state.phase:
			GameState.Phase.READY:
				_start_run()
			GameState.Phase.FAILED:
				if _time_since_end >= RESTART_DELAY:
					_start_run()


func _physics_process(delta: float) -> void:
	if GameManager.state.phase != GameState.Phase.RUNNING:
		_time_since_end += delta
		return

	if _swarm.get_count() > 0:
		var scroll_speed: float = _level.scroll_speed * _swarm.power_ups.get_tempo_scale()
		_camera.position.x = GameState.compute_scroll_x(_camera.position.x, _swarm.get_lead_x(), scroll_speed, max_lead, delta)
		_update_checkpoints()

	var half_view: Vector2 = get_viewport_rect().size / 2.0
	GameManager.add_score(_swarm.take_rescued(_level.goal.position.x))
	_swarm.remove_lost(_camera.position.x - half_view.x, _camera.position.y + half_view.y)
	if _swarm.get_count() == 0:
		_set_phase(GameState.Phase.FINISHED if GameManager.state.score > 0 else GameState.Phase.FAILED)


## Forgets all checkpoints, so the next run begins at the start of the level.
func _restart_level() -> void:
	for checkpoint: Checkpoint in _level.get_checkpoints():
		checkpoint.is_reached = false
	_attempts = 0
	_snapshot = RunSnapshot.at_start(_level.start.position)
	_restore_snapshot()


func _start_run() -> void:
	_attempts += 1
	_restore_snapshot()
	_set_phase(GameState.Phase.RUNNING)


func _restore_snapshot() -> void:
	for pickup: Pickup in _level.get_pickups():
		pickup.is_collected = pickup in _snapshot.collected
	_swarm.restore(_snapshot)
	_camera.position.x = _snapshot.position.x + CAMERA_LEAD
	_camera.reset_physics_interpolation()
	GameManager.reset_score()


func _update_checkpoints() -> void:
	for checkpoint: Checkpoint in _level.get_checkpoints():
		if not checkpoint.is_reached and _swarm.get_lead_x() >= checkpoint.position.x:
			checkpoint.is_reached = true
			AudioManager.play(&"checkpoint")
			_snapshot = RunSnapshot.capture(checkpoint.position, _swarm.get_count(), _swarm.power_ups, _level.get_pickups())


func _set_phase(phase: GameState.Phase) -> void:
	GameManager.state.phase = phase
	_time_since_end = 0.0
	_swarm.is_active = phase == GameState.Phase.RUNNING
	if phase == GameState.Phase.FINISHED:
		AudioManager.play(&"finished")
		var stars: int = GameManager.finish_level(GameManager.state.score, _level.star_goals)
		_result_panel.open(GameManager.state.score, stars, _level.star_goals, _attempts)
	elif phase == GameState.Phase.FAILED:
		AudioManager.play(&"failed")
	_update_hud()


func _on_pickup_collected(collector: PlayerController, pickup: Pickup) -> void:
	AudioManager.play(&"collect" if pickup is ClonePickup else &"power_up")
	if pickup is ClonePickup:
		# Bodies must not be added while the physics server reports collisions.
		_swarm.spawn.call_deferred((pickup as ClonePickup).clone_count, collector.position, collector.velocity)
	elif pickup is PowerUpPickup:
		_swarm.power_ups.apply((pickup as PowerUpPickup).type)
	add_child(Burst.create(pickup.position, ClonePickup.COLOR, 14))
	_update_hud.call_deferred()


func _on_flyer_rescued(at_position: Vector2) -> void:
	AudioManager.play(&"rescued", randf_range(0.95, 1.1))
	add_child(Burst.create(at_position, Goal.COLOR, 14))


func _on_flyer_lost(at_position: Vector2) -> void:
	add_child(Burst.create(at_position, PlayerController.BODY_COLOR, 24))
	_camera.shake(0.7)
	AudioManager.play(&"lost", randf_range(0.9, 1.2))
	_update_hud()


func _on_score_changed(_new_score: int) -> void:
	_update_hud()


func _on_restart_requested() -> void:
	_restart_level()
	_start_run()


func _update_hud() -> void:
	_status_label.text = "Schwarm: %d    Gerettet: %d" % [_swarm.get_count(), GameManager.state.score]
	_message_label.text = _get_message()


func _get_message() -> String:
	match GameManager.state.phase:
		GameState.Phase.READY:
			return "%d. %s\n" % [GameManager.level_index + 1, LevelCatalog.TITLES[GameManager.level_index]] + "Halten zum Fliegen, loslassen zum Fallen\nLeertaste, Maustaste oder Touch"
		GameState.Phase.FAILED:
			return "Schwarm verloren\nDrücken für einen neuen Versuch"
	return ""
