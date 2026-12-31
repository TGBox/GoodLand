class_name Swarm
extends Node2D

## Holds all living flyers. They share one input and count as one player.

@export var player_scene: PackedScene
## Distance below which clones of normal size push each other apart.
@export var spacing: float = 50.0
@export var push_speed: float = 160.0

var is_active: bool = false:
	set(value):
		is_active = value
		for player: PlayerController in _players:
			player.is_active = value

var power_ups: PowerUpState = PowerUpState.new()

var _players: Array[PlayerController] = []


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


## Removes all clones and starts over with a single flyer.
func reset_to(start_position: Vector2) -> void:
	for player: PlayerController in _players:
		player.queue_free()
	_players.clear()
	power_ups.reset()
	spawn(1, start_position, Vector2.ZERO)


## Adds flyers on one spot that is known to be free. Separation then spreads them out.
func spawn(count: int, at_position: Vector2, start_velocity: Vector2) -> void:
	for i: int in count:
		var player: PlayerController = player_scene.instantiate() as PlayerController
		add_child(player)
		_apply_power_ups(player)
		player.reset_to(at_position, start_velocity)
		player.is_active = is_active
		_players.append(player)


## Drops every flyer that has left the view at the left or bottom edge.
func remove_lost(view_left: float, view_bottom: float) -> void:
	for i: int in range(_players.size() - 1, -1, -1):
		if GameState.is_out_of_view(_players[i].position, _players[i].radius, view_left, view_bottom):
			_players[i].queue_free()
			_players.remove_at(i)


func get_count() -> int:
	return _players.size()


## Horizontal position of the foremost flyer. Only valid while the swarm is not empty.
func get_lead_x() -> float:
	var lead_x: float = -INF
	for player: PlayerController in _players:
		lead_x = maxf(lead_x, player.position.x)
	return lead_x


func _apply_power_ups(player: PlayerController) -> void:
	player.size_scale = power_ups.get_size_scale()
	player.tempo_scale = power_ups.get_tempo_scale()
