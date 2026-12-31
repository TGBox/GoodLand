class_name Difficulty
extends RefCounted

## One difficulty level: how fast the game runs and how much a checkpoint forgives.

const DEFAULT_ID: String = "normal"

var id: String
var title: String
## Factor for the speed of the whole game, traps included.
var speed: float
## Share of the swarm that comes back at a checkpoint. At least one flyer always does.
var checkpoint_share: float


func _init(difficulty_id: String, difficulty_title: String, game_speed: float, share: float) -> void:
	id = difficulty_id
	title = difficulty_title
	speed = game_speed
	checkpoint_share = share


static func create_all() -> Array[Difficulty]:
	return [
		Difficulty.new("easy", "Leicht", 1.0, 1.0),
		Difficulty.new("normal", "Normal", 1.2, 1.0),
		Difficulty.new("hard", "Schwer", 1.45, 0.5),
		Difficulty.new("extreme", "Extrem", 1.75, 0.0),
	]


func get_checkpoint_count(swarm_count: int) -> int:
	return maxi(ceili(swarm_count * checkpoint_share), 1)
