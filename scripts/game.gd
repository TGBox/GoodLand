class_name Game
extends Node2D

## Runs one level: start, scrolling, checkpoints, losing, rescuing and the result.

signal phase_changed(phase: GameState.Phase)

## Part of the level on screen. The terrain must reach this far, see tests/test_levels.gd.
const VIEW_SIZE: Vector2 = Vector2(1600.0, 900.0)
## Height of the camera centre in every level.
const CAMERA_Y: float = 360.0
## Horizontal distance between a spawn point and the camera centre.
const SPAWN_OFFSET: float = 240.0
## How far the camera centre stops before the exit.
const EXIT_OFFSET: float = 330.0
const RESPAWN_DELAY: float = 1.0
## Seconds the swarm takes to glide into the level after the first press.
const ENTRY_TIME: float = 0.55
const ENTRY_MARGIN: float = 60.0
const RESULT_DELAY: float = 0.8
## Time for stragglers after the first rescue.
const STRAGGLER_TIME: float = 6.0
## Time to reach the exit after the view has stopped scrolling. Ends runs that are stuck at a closed gate.
const FINAL_TIME: float = 12.0
const PLAYER_BURST_COLOR: Color = Color(0.03, 0.04, 0.06)
const PICKUP_BURST_COLOR: Color = Color(1.0, 0.85, 0.35)
const LIGHT_SPEED: float = 6.0
## Shifts the light in dark levels forward, so dangers show up earlier.
const LIGHT_LEAD: Vector2 = Vector2(150.0, 0.0)
const SHAKE_DECAY: float = 24.0

@export var scroll_speed: float = 210.0
## Where the foremost flyer may be, relative to the screen centre, before the camera speeds up.
## Negative keeps it left of the centre, so more of the way ahead is visible.
@export var max_lead: float = -200.0

var level: Level

var _time_in_phase: float = 0.0
var _time_since_rescue: float = 0.0
var _time_at_end: float = 0.0
var _shake: float = 0.0
var _light_position: Vector2 = Vector2(0.3, 0.5)

@onready var _level_root: Node2D = $LevelRoot
@onready var _swarm: Swarm = $Swarm
@onready var _camera: Camera2D = $Camera2D
@onready var _backdrop: Backdrop = $Backdrop
@onready var _darkness: ColorRect = %Darkness
@onready var _hud: Hud = $Hud
@onready var _result_screen: ResultScreen = $ResultScreen
@onready var _state: GameState = GameManager.state


func _ready() -> void:
	var info: LevelInfo = GameManager.get_level()
	_backdrop.setup(info.sky_top, info.sky_bottom, GameManager.level_index, info.get_scenery())
	_camera.zoom = get_viewport_rect().size / VIEW_SIZE
	_swarm.flyer_lost.connect(_on_flyer_lost)
	_swarm.flyer_rescued.connect(_on_flyer_rescued)
	AudioManager.play_music(info.world)
	Engine.time_scale = GameManager.get_difficulty().speed
	restart_level()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart") and _state.phase in [GameState.Phase.READY, GameState.Phase.RUNNING]:
		_state.retry()
		_load_level()
	elif event.is_action_pressed("fly") and _state.phase == GameState.Phase.READY:
		_set_phase(GameState.Phase.RUNNING)


func _notification(what: int) -> void:
	var is_leaving: bool = what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED
	if is_leaving and is_node_ready() and _state.phase == GameState.Phase.RUNNING:
		GameManager.set_paused(true)


## Forgets all checkpoints and starts from the beginning.
func restart_level() -> void:
	_state.start_level()
	_load_level()


func get_swarm() -> Swarm:
	return _swarm


func _physics_process(delta: float) -> void:
	_time_in_phase += delta
	match _state.phase:
		GameState.Phase.RUNNING:
			_update_run(delta)
		GameState.Phase.FAILED:
			if _time_in_phase >= RESPAWN_DELAY:
				_state.retry()
				_load_level()


func _process(delta: float) -> void:
	_shake = maxf(_shake - SHAKE_DECAY * delta, 0.0)
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	if _darkness.visible and _swarm.get_count() > 0:
		_follow_with_light(delta)
	_backdrop.scroll_to(_camera.get_screen_center_position().x)


## The light glides after the first flyer, so losing it does not make the view jump.
func _follow_with_light(delta: float) -> void:
	var target: Vector2 = _swarm.get_lead_position() + LIGHT_LEAD - _camera.position
	_light_position = _light_position.lerp(target / VIEW_SIZE + Vector2(0.5, 0.5), minf(LIGHT_SPEED * delta, 1.0))
	(_darkness.material as ShaderMaterial).set_shader_parameter("light_position", _light_position)


func _update_run(delta: float) -> void:
	if _swarm.is_entering:
		return
	if _state.rescued > 0:
		_time_since_rescue += delta
		if _time_since_rescue >= STRAGGLER_TIME:
			_swarm.lose_all()
	if _swarm.get_count() == 0:
		_end_run()
		return
	_scroll(delta)
	_time_at_end = _time_at_end + delta if _camera.position.x >= level.get_exit_position().x - EXIT_OFFSET else 0.0
	if _time_at_end >= FINAL_TIME and _state.rescued == 0:
		_swarm.lose_all()
		return
	var half_view: Vector2 = VIEW_SIZE / 2.0
	_swarm.remove_lost(_camera.position.x - half_view.x, _camera.position.y + half_view.y)
	_hud.show_progress(
		GameState.compute_progress(_swarm.get_lead_x(), level.get_spawn_position(-1).x, level.get_exit_position().x) if _swarm.get_count() > 0 else 0.0
	)


func _scroll(delta: float) -> void:
	var speed: float = scroll_speed * _swarm.power_ups.get_tempo_scale()
	var next_x: float = GameState.compute_scroll_x(_camera.position.x, _swarm.get_lead_x(), speed, max_lead, delta)
	_camera.position.x = minf(next_x, maxf(level.get_exit_position().x - EXIT_OFFSET, _camera.position.x))


func _end_run() -> void:
	if _state.rescued == 0:
		_set_phase(GameState.Phase.FAILED)
		AudioManager.play(&"failed")
		return
	_set_phase(GameState.Phase.FINISHED)
	AudioManager.play(&"finished")
	var is_new_best: bool = GameManager.record_result(_state.rescued)
	await get_tree().create_timer(RESULT_DELAY, false).timeout
	_result_screen.open(GameManager.get_level(), _state.rescued, _state.attempts, is_new_best, GameManager.has_next_level())


## Builds the level anew, so every trap and pickup is back in its first state.
func _load_level() -> void:
	if level != null:
		level.queue_free()
	level = (load(GameManager.get_level().get_scene_path()) as PackedScene).instantiate() as Level
	_level_root.add_child(level)
	_darkness.visible = level.is_dark
	level.pickup_collected.connect(_on_pickup_collected)
	level.checkpoint_reached.connect(_on_checkpoint_reached)
	level.flyer_entered_exit.connect(_on_flyer_entered_exit)
	level.light_checkpoints_up_to(_state.checkpoint_index)

	var spawn_position: Vector2 = level.get_spawn_position(_state.checkpoint_index)
	_swarm.reset_to(spawn_position, _state.checkpoint_count, _state.checkpoint_size_level, _state.checkpoint_tempo_level)
	# The level waits empty. The swarm only flies in with the first press.
	_swarm.visible = false
	_camera.position = Vector2(spawn_position.x + SPAWN_OFFSET, CAMERA_Y)
	_camera.reset_physics_interpolation()
	_time_since_rescue = 0.0
	_time_at_end = 0.0
	_hud.show_progress(GameState.compute_progress(spawn_position.x, level.get_spawn_position(-1).x, level.get_exit_position().x))
	_set_phase(GameState.Phase.READY)


func _set_phase(phase: GameState.Phase) -> void:
	_state.phase = phase
	_time_in_phase = 0.0
	_swarm.is_active = false
	if phase == GameState.Phase.RUNNING:
		_swarm.enter_from(_camera.position.x - VIEW_SIZE.x / 2.0 - ENTRY_MARGIN, ENTRY_TIME)
	_hud.show_phase(phase, GameManager.get_level(), GameManager.level_index + 1, _state.checkpoint_index >= 0)
	_update_counts()
	phase_changed.emit(phase)


func _update_counts() -> void:
	_hud.show_counts(_swarm.get_count(), _state.rescued)


func _on_pickup_collected(pickup: Pickup, collector: PlayerController) -> void:
	Burst.spawn(_level_root, pickup.position, PICKUP_BURST_COLOR)
	if pickup is ClonePickup:
		AudioManager.play(&"clone")
		# Bodies must not be added while the physics server reports collisions.
		_spawn_clones.call_deferred((pickup as ClonePickup).clone_count, collector.position, collector.velocity)
	elif pickup is PowerUpPickup:
		AudioManager.play(&"power_up")
		_swarm.power_ups.apply((pickup as PowerUpPickup).type)


func _spawn_clones(count: int, at_position: Vector2, start_velocity: Vector2) -> void:
	if _state.phase != GameState.Phase.RUNNING:
		return
	_swarm.spawn(count, at_position, start_velocity)
	_update_counts()


func _on_checkpoint_reached(index: int) -> void:
	var power_ups: PowerUpState = _swarm.power_ups
	var returning_count: int = GameManager.get_difficulty().get_checkpoint_count(_swarm.get_count())
	if _state.reach_checkpoint(index, returning_count, power_ups.size_level, power_ups.tempo_level):
		AudioManager.play(&"checkpoint")
		_hud.show_notice("Checkpoint erreicht")


func _on_flyer_entered_exit(flyer: PlayerController) -> void:
	_swarm.rescue(flyer, level.get_exit_position())


func _on_flyer_rescued(_at_position: Vector2) -> void:
	_state.rescued += 1
	AudioManager.play_rescue(_state.rescued)
	_update_counts()


func _on_flyer_lost(at_position: Vector2) -> void:
	_shake = 7.0
	Burst.spawn(_level_root, at_position, PLAYER_BURST_COLOR)
	AudioManager.play(&"lost")
	_update_counts()
