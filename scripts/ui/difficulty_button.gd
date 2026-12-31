class_name DifficultyButton
extends Button

## Steps through the difficulty levels. All buttons on screen stay in sync.


func _ready() -> void:
	pressed.connect(GameManager.select_next_difficulty)
	GameManager.difficulty_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var difficulty: Difficulty = GameManager.get_difficulty()
	text = "Schwierigkeit: %s (Tempo %d %%)" % [difficulty.title, roundi(difficulty.speed * 100.0)]
