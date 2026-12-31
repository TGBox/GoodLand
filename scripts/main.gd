extends Node2D

## Runs one attempt on the course: start, scrolling, failing, finishing and restarting.

const PIXELS_PER_METER: float = 100.0
## Ignores presses right after a run ends, so a held or late press does not skip the result.
const RESTART_DELAY: float = 0.4

@export var scroll_speed: float = 210.0
## How far the player may fly ahead of the screen centre before the camera speeds up.
@export var max_lead: float = 160.0

var _best_distance: int = 0
var _time_since_end: float = 0.0
var _camera_start: Vector2

@onready var _swarm: Swarm = $Swarm
@onready var _start: Marker2D = $Start
@onready var _camera: Camera2D = $Camera2D
@onready var _finish_line: Node2D = $TestCourse/FinishLine
@onready var _pickups: Node2D = $TestCourse/Pickups
@onready var _status_label: Label = $HUD/MarginContainer/StatusLabel
@onready var _message_label: Label = $HUD/MessageLabel


func _ready() -> void:
	_camera_start = _camera.position
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.pause_toggled.connect(_on_pause_toggled)
	ScreenModeController.screen_mode_changed.connect(_on_screen_mode_changed)
	for pickup: Pickup in _pickups.get_children():
		pickup.collected.connect(_on_pickup_collected.bind(pickup))
	_swarm.reset_to(_start.position)
	GameManager.reset_score()
	_set_phase(GameState.Phase.READY)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_start_run()
	elif event.is_action_pressed("fly"):
		match GameManager.state.phase:
			GameState.Phase.READY:
				_start_run()
			GameState.Phase.FAILED, GameState.Phase.FINISHED:
				if _time_since_end >= RESTART_DELAY:
					_start_run()


func _physics_process(delta: float) -> void:
	if GameManager.state.phase != GameState.Phase.RUNNING:
		_time_since_end += delta
		return

	var lead_x: float = _swarm.get_lead_x()
	_camera.position.x = GameState.compute_scroll_x(_camera.position.x, lead_x, scroll_speed * _swarm.power_ups.get_tempo_scale(), max_lead, delta)

	var distance: int = int((lead_x - _start.position.x) / PIXELS_PER_METER)
	GameManager.add_score(distance - GameManager.state.score)

	var half_view: Vector2 = get_viewport_rect().size / 2.0
	_swarm.remove_lost(_camera.position.x - half_view.x, _camera.position.y + half_view.y)
	if lead_x >= _finish_line.position.x:
		_end_run(GameState.Phase.FINISHED)
	elif _swarm.get_count() == 0:
		_end_run(GameState.Phase.FAILED)


func _start_run() -> void:
	_swarm.reset_to(_start.position)
	for pickup: Pickup in _pickups.get_children():
		pickup.reset()
	_camera.position = _camera_start
	_camera.reset_physics_interpolation()
	GameManager.reset_score()
	_set_phase(GameState.Phase.RUNNING)


func _end_run(result: GameState.Phase) -> void:
	_best_distance = maxi(_best_distance, GameManager.state.score)
	_time_since_end = 0.0
	_set_phase(result)


func _set_phase(phase: GameState.Phase) -> void:
	GameManager.state.phase = phase
	_swarm.is_active = phase == GameState.Phase.RUNNING
	_update_hud()


func _on_pickup_collected(collector: PlayerController, pickup: Pickup) -> void:
	if pickup is ClonePickup:
		# Bodies must not be added while the physics server reports collisions.
		_swarm.spawn.call_deferred((pickup as ClonePickup).clone_count, collector.position, collector.velocity)
	elif pickup is PowerUpPickup:
		_swarm.power_ups.apply((pickup as PowerUpPickup).type)


func _on_score_changed(_new_score: int) -> void:
	_update_hud()


func _on_pause_toggled(_paused: bool) -> void:
	_update_hud()


func _on_screen_mode_changed(_is_fullscreen: bool) -> void:
	_update_hud()


func _update_hud() -> void:
	_status_label.text = (
		"Strecke: %d m | Bestwert: %d m | Schwarm: %d\n" % [GameManager.state.score, _best_distance, _swarm.get_count()]
		+ "Neustart: R | Pause: Esc | Vollbild: F11"
	)
	_message_label.text = _get_message()


func _get_message() -> String:
	if GameManager.state.is_paused:
		return "Pausiert\nWeiter mit Esc"
	match GameManager.state.phase:
		GameState.Phase.READY:
			return "Halten zum Fliegen, loslassen zum Fallen\nLeertaste, Maustaste oder Touch"
		GameState.Phase.FAILED:
			return "Ausgeschieden nach %d m\nDrücken für einen neuen Versuch" % GameManager.state.score
		GameState.Phase.FINISHED:
			return "Geschafft! Gerettet: %d\nDrücken für einen neuen Versuch" % _swarm.get_count()
	return ""
