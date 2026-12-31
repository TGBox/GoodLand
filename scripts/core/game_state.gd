class_name GameState
extends RefCounted

## Pure run state and camera rules decoupled from Godot scene nodes.

enum Phase { READY, RUNNING, FAILED, FINISHED }

var phase: Phase = Phase.READY
var is_paused: bool = false
## Runs needed for the current level, counting the current one.
var attempts: int = 1
var rescued: int = 0

## Progress at the last checkpoint. The index is -1 while none has been reached.
var checkpoint_index: int = -1
var checkpoint_count: int = 1
var checkpoint_size_level: int = 0
var checkpoint_tempo_level: int = 0


func start_level() -> void:
	phase = Phase.READY
	attempts = 1
	rescued = 0
	checkpoint_index = -1
	checkpoint_count = 1
	checkpoint_size_level = 0
	checkpoint_tempo_level = 0


## Remembers the swarm at a checkpoint. Earlier checkpoints never overwrite later ones.
func reach_checkpoint(index: int, count: int, size_level: int, tempo_level: int) -> bool:
	if index <= checkpoint_index:
		return false
	checkpoint_index = index
	checkpoint_count = maxi(count, 1)
	checkpoint_size_level = size_level
	checkpoint_tempo_level = tempo_level
	return true


func retry() -> void:
	phase = Phase.READY
	attempts += 1
	rescued = 0


## Scrolls right at a constant speed, faster only when the player runs ahead of the lead distance.
static func compute_scroll_x(current_x: float, player_x: float, scroll_speed: float, max_lead: float, delta: float) -> float:
	return maxf(current_x + scroll_speed * delta, player_x - max_lead)


## True once the player has fully left the view at the left or bottom edge.
static func is_out_of_view(player_position: Vector2, radius: float, view_left: float, view_bottom: float) -> bool:
	return player_position.x + radius < view_left or player_position.y - radius > view_bottom


## Share of the way from start to exit, from 0 to 1.
static func compute_progress(current_x: float, start_x: float, exit_x: float) -> float:
	if exit_x <= start_x:
		return 0.0
	return clampf((current_x - start_x) / (exit_x - start_x), 0.0, 1.0)
