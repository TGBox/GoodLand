class_name Swarm
extends Node2D

## Holds all living flyers. They share one input and count as one player.

signal flyer_lost(at_position: Vector2)
signal flyer_rescued(at_position: Vector2)

const RESCUE_TIME: float = 0.35
const FLYER_LAYER: int = 2
## Distance between flyers that enter one after another.
const ENTRY_SPACING: float = 45.0

@export var player_scene: PackedScene
## Distance below which clones of normal size push each other apart.
@export var spacing: float = 50.0
@export var push_speed: float = 160.0
## Keeps the pairwise separation cheap and the screen readable.
@export var max_count: int = 40

var is_active: bool = false:
	set(value):
		is_active = value
		for player: PlayerController in _players:
			player.is_active = value

var power_ups: PowerUpState = PowerUpState.new()

## True while the flyers glide in from the left. They cannot be steered or hurt until they arrive.
var is_entering: bool = false

var _players: Array[PlayerController] = []
var _entry_tween: Tween


func _physics_process(_delta: float) -> void:
	if not is_active:
		return
	var positions: Array[Vector2] = []
	for player: PlayerController in _players:
		positions.append(player.position)
	var scaled_spacing: float = spacing * power_ups.get_size_scale()
	for i: int in _players.size():
		_players[i].separation = SwarmModel.separation_velocity(positions, i, scaled_spacing, push_speed)
		_apply_power_ups(_players[i])


## Removes everyone and starts over with the given number of flyers and power-up levels.
func reset_to(start_position: Vector2, count: int = 1, size_level: int = 0, tempo_level: int = 0) -> void:
	if _entry_tween != null:
		_entry_tween.kill()
	is_entering = false
	for player: PlayerController in _players:
		player.queue_free()
	_players.clear()
	power_ups.reset()
	power_ups.size_level = size_level
	power_ups.tempo_level = tempo_level
	spawn(count, start_position, Vector2.ZERO)


## Lets the waiting flyers glide from outside the view to their places and then starts the flight.
func enter_from(left_x: float, seconds: float) -> void:
	is_entering = true
	visible = true
	_entry_tween = create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i: int in _players.size():
		var player: PlayerController = _players[i]
		var target: Vector2 = player.position
		player.collision_layer = 0
		player.position = Vector2(left_x - ENTRY_SPACING * i, target.y)
		player.reset_physics_interpolation()
		_entry_tween.tween_property(player, "position", target, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_entry_tween.chain().tween_callback(_finish_entry)


func _finish_entry() -> void:
	for player: PlayerController in _players:
		player.collision_layer = FLYER_LAYER
	is_entering = false
	is_active = true


## Adds flyers on one spot that is known to be free. Separation then spreads them out.
func spawn(count: int, at_position: Vector2, start_velocity: Vector2) -> void:
	for i: int in mini(count, max_count - _players.size()):
		var player: PlayerController = player_scene.instantiate() as PlayerController
		add_child(player)
		_apply_power_ups(player)
		player.reset_to(at_position, start_velocity)
		player.is_active = is_active
		player.died.connect(_lose)
		_players.append(player)


## Drops every flyer that has left the view at the left or bottom edge.
func remove_lost(view_left: float, view_bottom: float) -> void:
	for player: PlayerController in _players.duplicate():
		if GameState.is_out_of_view(player.position, player.radius, view_left, view_bottom):
			player.die()


func lose_all() -> void:
	for player: PlayerController in _players.duplicate():
		player.die()


## Takes a flyer out of play and lets it glide into the exit.
func rescue(player: PlayerController, target: Vector2) -> void:
	if not _players.has(player):
		return
	_players.erase(player)
	player.is_active = false
	player.set_deferred("collision_layer", 0)
	var tween: Tween = player.create_tween().set_parallel()
	tween.tween_property(player, "position", target, RESCUE_TIME)
	tween.tween_property(player, "scale", Vector2.ONE * 0.1, RESCUE_TIME)
	tween.chain().tween_callback(player.queue_free)
	flyer_rescued.emit(target)


func get_count() -> int:
	return _players.size()


## Horizontal position of the foremost flyer. Only valid while the swarm is not empty.
func get_lead_x() -> float:
	return get_lead_position().x


func get_lead_position() -> Vector2:
	var lead: Vector2 = Vector2(-INF, 0.0)
	for player: PlayerController in _players:
		if player.position.x > lead.x:
			lead = player.position
	return lead


func _lose(player: PlayerController) -> void:
	_players.erase(player)
	player.queue_free()
	flyer_lost.emit(player.position)


func _apply_power_ups(player: PlayerController) -> void:
	player.size_scale = power_ups.get_size_scale()
	player.tempo_scale = power_ups.get_tempo_scale()
