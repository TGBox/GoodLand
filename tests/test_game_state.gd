extends RefCounted

## Unit tests for run state and checkpoints.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_initial_state() -> bool:
	var state: GameState = GameState.new()
	return _assert_true(state.checkpoint_index == -1, "No checkpoint at first") and _assert_true(not state.is_paused, "Initial pause state must be false")


func test_checkpoint_stores_swarm() -> bool:
	var state: GameState = GameState.new()
	var is_new: bool = state.reach_checkpoint(0, 5, -1, 1)
	return (
		_assert_true(is_new and state.checkpoint_index == 0, "First checkpoint must count")
		and _assert_true(state.checkpoint_count == 5, "Swarm size must be stored")
		and _assert_true(state.checkpoint_size_level == -1 and state.checkpoint_tempo_level == 1, "Power-ups must be stored")
	)


func test_earlier_checkpoint_does_not_overwrite() -> bool:
	var state: GameState = GameState.new()
	state.reach_checkpoint(1, 6, 0, 0)
	var is_new: bool = state.reach_checkpoint(0, 2, 0, 0)
	return _assert_true(not is_new and state.checkpoint_index == 1 and state.checkpoint_count == 6, "Going back must change nothing")


func test_retry_keeps_checkpoint_and_restart_clears_it() -> bool:
	var state: GameState = GameState.new()
	state.reach_checkpoint(0, 4, 0, 0)
	state.rescued = 3
	state.retry()
	var kept: bool = _assert_true(state.checkpoint_index == 0 and state.attempts == 2 and state.rescued == 0, "Retry must keep the checkpoint only")
	state.start_level()
	return kept and _assert_true(state.checkpoint_index == -1 and state.attempts == 1 and state.checkpoint_count == 1, "Restart must clear everything")


func test_progress_is_limited() -> bool:
	return (
		_assert_true(is_equal_approx(GameState.compute_progress(150.0, 100.0, 200.0), 0.5), "Halfway must be 0.5")
		and _assert_true(GameState.compute_progress(900.0, 100.0, 200.0) == 1.0, "Progress must stop at 1")
		and _assert_true(GameState.compute_progress(5.0, 100.0, 100.0) == 0.0, "An empty course must not divide by zero")
	)
