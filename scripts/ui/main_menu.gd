class_name MainMenu
extends Control

## Title screen with level selection and settings.

const SKY_TOP: Color = Color(0.16, 0.36, 0.42)
const SKY_BOTTOM: Color = Color(0.95, 0.75, 0.5)
const DRIFT_SPEED: float = 60.0
## Typing this word anywhere in the menu switches the developer mode on or off.
const DEV_MODE_CODE: String = "goodland"

var _drift: float = 0.0
var _cheat: CheatCode = CheatCode.new(DEV_MODE_CODE)

@onready var _backdrop: Backdrop = $Backdrop
@onready var _home_page: Control = %HomePage
@onready var _level_page: Control = %LevelPage
@onready var _settings_panel: SettingsPanel = %SettingsPanel
@onready var _level_grid: GridContainer = %LevelGrid
@onready var _level_name: Label = %LevelName
@onready var _play_button: Button = %PlayButton
@onready var _reset_button: Button = %ResetButton
@onready var _dev_label: Label = %DevLabel
@onready var _reset_dialog: ConfirmationDialog = %ResetDialog


func _ready() -> void:
	_backdrop.setup(SKY_TOP, SKY_BOTTOM, 0, BackdropLayer.Scenery.FOREST)
	AudioManager.play_music(0)
	_play_button.pressed.connect(func() -> void: GameManager.start_level(GameManager.get_continue_index()))
	(%LevelsButton as Button).pressed.connect(_show_page.bind(_level_page))
	(%SettingsButton as Button).pressed.connect(_show_page.bind(_settings_panel))
	(%QuitButton as Button).pressed.connect(get_tree().quit)
	(%QuitButton as Button).visible = not OS.has_feature("mobile") and not OS.has_feature("web")
	(%LevelBackButton as Button).pressed.connect(_show_page.bind(_home_page))
	_settings_panel.closed.connect(_show_page.bind(_home_page))
	_reset_button.pressed.connect(_on_reset_pressed)
	_reset_dialog.confirmed.connect(_on_reset_confirmed)
	GameManager.difficulty_changed.connect(_refresh)
	GameManager.dev_mode_changed.connect(_refresh)
	_refresh()
	_show_page(_home_page)


func _process(delta: float) -> void:
	_drift += DRIFT_SPEED * delta
	_backdrop.scroll_to(_drift)


## Reads along without taking the keys away from the buttons.
func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.unicode > 0 and _cheat.feed(String.chr(key.unicode)):
		GameManager.toggle_dev_mode()
		AudioManager.play(&"checkpoint")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _home_page.visible:
		GameManager.write_save()
		_show_page(_home_page)
		get_viewport().set_input_as_handled()


func _show_page(page: Control) -> void:
	for other: Control in [_home_page, _level_page, _settings_panel]:
		other.visible = other == page
	if page == _home_page:
		_play_button.grab_focus()
	elif page == _settings_panel:
		_settings_panel.focus_first()
	else:
		(_level_grid.get_child(GameManager.get_continue_index()) as Control).grab_focus()


func _refresh() -> void:
	var has_progress: bool = GameManager.save.is_finished(GameManager.levels[0].id)
	_play_button.text = "Weiter spielen" if has_progress else "Spielen"
	_reset_button.disabled = not has_progress
	_dev_label.visible = GameManager.save.is_dev_mode
	for child: Node in _level_grid.get_children():
		_level_grid.remove_child(child)
		child.queue_free()
	for i: int in GameManager.levels.size():
		_level_grid.add_child(_create_level_button(i))


## Fifty levels fit on one page because each button only has its number. The name shows below.
func _create_level_button(index: int) -> Button:
	var info: LevelInfo = GameManager.levels[index]
	var button: Button = Button.new()
	button.custom_minimum_size = Vector2(106.0, 78.0)
	button.disabled = not GameManager.is_unlocked(index)
	button.text = "%d\n" % (index + 1)
	button.pressed.connect(GameManager.start_level.bind(index))
	button.focus_entered.connect(_show_level_name.bind(index))
	button.mouse_entered.connect(_show_level_name.bind(index))
	var stars: StarRow = StarRow.new()
	stars.star_size = 9.0
	stars.count = info.get_stars(GameManager.save.get_best(info.id, GameManager.get_difficulty().id))
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stars.visible = not button.disabled
	button.add_child(stars)
	stars.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 8)
	return button


func _show_level_name(index: int) -> void:
	_level_name.text = "%d. %s" % [index + 1, GameManager.levels[index].title]


## Preselects the harmless answer.
func _on_reset_pressed() -> void:
	_reset_dialog.popup_centered()
	_reset_dialog.get_cancel_button().grab_focus()


func _on_reset_confirmed() -> void:
	GameManager.save.clear_progress()
	GameManager.write_save()
	_refresh()
	(_level_grid.get_child(0) as Control).grab_focus()
