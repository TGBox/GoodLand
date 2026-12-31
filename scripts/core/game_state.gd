class_name GameState
extends RefCounted

## Pure game state and movement math decoupled from Godot scene nodes.

enum Phase { READY, RUNNING, FAILED, FINISHED }

var phase: Phase = Phase.READY
var score: int = 0
var is_paused: bool = false


func add_score(points: int) -> int:
	if points > 0:
		score += points
	return score


func reset_score() -> void:
	score = 0


func toggle_pause() -> bool:
	is_paused = not is_paused
	return is_paused


static func compute_movement_step(direction: Vector2, speed: float, delta: float) -> Vector2:
	if direction.is_zero_approx() or speed <= 0.0 or delta <= 0.0:
		return Vector2.ZERO
	return direction.normalized() * speed * delta


static func compute_velocity_2d(direction: Vector2, speed: float) -> Vector2:
	if direction.is_zero_approx() or speed <= 0.0:
		return Vector2.ZERO
	return direction.normalized() * speed


static func compute_velocity_3d(direction: Vector2, speed: float) -> Vector3:
	if direction.is_zero_approx() or speed <= 0.0:
		return Vector3.ZERO
	var normalized: Vector2 = direction.normalized()
	return Vector3(normalized.x * speed, 0.0, normalized.y * speed)


static func clamp_position_2d(position: Vector2, min_bounds: Vector2, max_bounds: Vector2) -> Vector2:
	return Vector2(
		clampf(position.x, min_bounds.x, max_bounds.x),
		clampf(position.y, min_bounds.y, max_bounds.y)
	)


## Scrolls right at a constant speed, faster only when the player runs ahead of the lead distance.
static func compute_scroll_x(current_x: float, player_x: float, scroll_speed: float, max_lead: float, delta: float) -> float:
	return maxf(current_x + scroll_speed * delta, player_x - max_lead)


## True once the player has fully left the view at the left or bottom edge.
static func is_out_of_view(player_position: Vector2, radius: float, view_left: float, view_bottom: float) -> bool:
	return player_position.x + radius < view_left or player_position.y - radius > view_bottom
