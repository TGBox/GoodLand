class_name CheatCode
extends RefCounted

## Recognizes a secret word in the stream of typed characters.

var _code: String
var _typed: String = ""


func _init(code: String) -> void:
	_code = code.to_lower()


## Returns true when the last typed characters spell the code.
func feed(character: String) -> bool:
	_typed = (_typed + character.to_lower()).right(_code.length())
	if _typed != _code:
		return false
	_typed = ""
	return true
