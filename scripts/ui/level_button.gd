class_name LevelButton
extends Button

## Entry of the level selection with title, best result and stars.

@onready var _number_label: Label = $Content/NumberLabel
@onready var _title_label: Label = $Content/TitleLabel
@onready var _stars: StarRow = $Content/Stars
@onready var _best_label: Label = $Content/BestLabel


func setup(index: int) -> void:
	var level_id: String = LevelCatalog.get_id(index)
	var save: SaveData = GameManager.save
	disabled = not save.is_unlocked(index)
	focus_mode = Control.FOCUS_NONE if disabled else Control.FOCUS_ALL
	_number_label.text = str(index + 1)
	_title_label.text = LevelCatalog.TITLES[index]
	_stars.stars = save.get_stars(level_id)
	_best_label.text = "Gesperrt" if disabled else "Gerettet: %d" % save.get_rescued(level_id)
	modulate.a = 0.45 if disabled else 1.0
