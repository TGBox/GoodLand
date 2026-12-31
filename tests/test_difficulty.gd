extends RefCounted

## Unit tests for the difficulty levels.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_every_step_is_faster_and_less_forgiving() -> bool:
	var all: Array[Difficulty] = Difficulty.create_all()
	for i: int in range(1, all.size()):
		if not _assert_true(all[i].speed > all[i - 1].speed, "%s must be faster" % all[i].id):
			return false
		if not _assert_true(all[i].checkpoint_share <= all[i - 1].checkpoint_share, "%s must not forgive more" % all[i].id):
			return false
	return true


func test_checkpoint_always_returns_someone() -> bool:
	for difficulty: Difficulty in Difficulty.create_all():
		if not _assert_true(difficulty.get_checkpoint_count(1) == 1, "One flyer must come back on %s" % difficulty.id):
			return false
	var hard: Difficulty = Difficulty.new("x", "X", 1.0, 0.5)
	return _assert_true(hard.get_checkpoint_count(9) == 5, "Half of the swarm must come back, rounded up")
