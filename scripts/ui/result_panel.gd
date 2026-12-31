class_name ResultPanel
extends Control

## Shows how a level went and leads to the next one.

signal retry_requested

## Keeps a press that was meant for flying from choosing a button.
const INPUT_DELAY: float = 0.7

@onready var _title_label: Label = %TitleLabel
@onready var _stars: StarRow = %Stars
@onready var _details_label: Label = %DetailsLabel
@onready var _next_button: Button = %NextButton
@onready var _retry_button: Button = %RetryButton
@onready var _levels_button: Button = %LevelsButton


func _ready() -> void:
	hide()
	_next_button.pressed.connect(_on_next_pressed)
	_retry_button.pressed.connect(_on_retry_pressed)
	_levels_button.pressed.connect(GameManager.open_menu)


func open(rescued: int, stars: int, star_goals: Array[int], attempts: int) -> void:
	var is_last: bool = GameManager.level_index == LevelCatalog.get_count() - 1
	_title_label.text = "Alle Level geschafft!" if is_last else "Geschafft!"
	_stars.stars = stars
	_details_label.text = "Gerettet: %d    Versuche: %d" % [rescued, attempts]
	if stars < star_goals.size():
		_details_label.text += "\nNächster Stern ab %d Geretteten" % star_goals[stars]
	_next_button.visible = not is_last
	_set_disabled(true)
	show()
	await get_tree().create_timer(INPUT_DELAY).timeout
	_set_disabled(false)
	(_levels_button if is_last else _next_button).grab_focus()


func _set_disabled(is_disabled: bool) -> void:
	for button: Button in [_next_button, _retry_button, _levels_button]:
		button.disabled = is_disabled


func _on_next_pressed() -> void:
	GameManager.start_level(GameManager.level_index + 1)


func _on_retry_pressed() -> void:
	hide()
	retry_requested.emit()
