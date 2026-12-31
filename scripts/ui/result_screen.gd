class_name ResultScreen
extends CanvasLayer

## Shows the rating after a finished level.

## Keeps a late flap from pressing a button by accident.
const INPUT_DELAY: float = 0.6

@onready var _title_label: Label = %TitleLabel
@onready var _stars: StarRow = %Stars
@onready var _detail_label: Label = %DetailLabel
@onready var _next_button: Button = %NextButton
@onready var _retry_button: Button = %RetryButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	hide()
	_next_button.pressed.connect(func() -> void: GameManager.start_level(GameManager.level_index + 1))
	_retry_button.pressed.connect(func() -> void: GameManager.start_level(GameManager.level_index))
	_menu_button.pressed.connect(GameManager.go_to_menu)


func open(info: LevelInfo, rescued: int, attempts: int, is_new_best: bool, has_next: bool) -> void:
	var stars: int = info.get_stars(rescued)
	_title_label.text = "%s geschafft" % info.title if has_next else "Alle Level geschafft!"
	_stars.count = stars
	_detail_label.text = _get_details(info, rescued, attempts, is_new_best, stars)
	_next_button.visible = has_next
	for button: Button in [_next_button, _retry_button, _menu_button]:
		button.disabled = true
	show()
	await get_tree().create_timer(INPUT_DELAY).timeout
	for button: Button in [_next_button, _retry_button, _menu_button]:
		button.disabled = false
	(_next_button if has_next else _menu_button).grab_focus()


func _get_details(info: LevelInfo, rescued: int, attempts: int, is_new_best: bool, stars: int) -> String:
	var lines: PackedStringArray = PackedStringArray(["Gerettet: %d   Versuche: %d   Stufe: %s" % [rescued, attempts, GameManager.get_difficulty().title]])
	if is_new_best:
		lines.append("Neuer Bestwert!")
	if stars < LevelInfo.MAX_STARS:
		var needed: int = info.two_star_count if stars < 2 else info.three_star_count
		lines.append("Für %d Sterne %d retten" % [stars + 1, needed])
	return "\n".join(lines)
