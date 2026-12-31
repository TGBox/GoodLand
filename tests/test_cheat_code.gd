extends RefCounted

## Unit tests for the secret word that turns on the developer mode.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _type(cheat: CheatCode, text: String) -> int:
	var hits: int = 0
	for character: String in text:
		if cheat.feed(character):
			hits += 1
	return hits


func test_code_is_found_inside_other_typing() -> bool:
	return _assert_true(_type(CheatCode.new("abc"), "xxaBcxx") == 1, "The code must count once, in any case and anywhere")


func test_wrong_typing_does_not_count() -> bool:
	return _assert_true(_type(CheatCode.new("abc"), "abxc ab c") == 0, "Interrupted codes must not count")


func test_code_can_be_typed_again() -> bool:
	return _assert_true(_type(CheatCode.new("abc"), "abcabc") == 2, "Typing the code again must count again")
