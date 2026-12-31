extends Control

## Title screen with level selection and settings.

const LEVEL_BUTTON_SCENE: PackedScene = preload("res://scenes/ui/level_button.tscn")
const SKY_TOP: Color = Color(0.32, 0.55, 0.58)
const SKY_BOTTOM: Color = Color(0.86, 0.92, 0.72)
const DRIFT_SPEED: float = -60.0

@onready var _background: Background = $Background
@onready var _home: Control = $Home
@onready var _levels: Control = $Levels
@onready var _settings: SettingsPanel = $Center/Settings
@onready var _level_grid: GridContainer = %LevelGrid
@onready var _play_button: Button = %PlayButton
@onready var _levels_button: Button = %LevelsButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _back_button: Button = %BackButton
@onready var _total_label: Label = %TotalLabel


func _ready() -> void:
	_background.setup(SKY_TOP, SKY_BOTTOM)
	_background.drift(DRIFT_SPEED)
	_create_level_buttons()
	_play_button.pressed.connect(_on_play_pressed)
	_levels_button.pressed.connect(_show_levels)
	_settings_button.pressed.connect(_show_settings)
	_quit_button.pressed.connect(get_tree().quit)
	_back_button.pressed.connect(_show_home)
	_settings.closed.connect(_show_home)
	_quit_button.visible = not OS.has_feature("mobile") and not OS.has_feature("web")
	if GameManager.returns_to_levels:
		_show_levels()
	else:
		_show_home()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if _settings.visible:
			_settings.close()
		elif _levels.visible:
			_show_home()


func _create_level_buttons() -> void:
	var total: int = 0
	for index: int in LevelCatalog.get_count():
		var button: LevelButton = LEVEL_BUTTON_SCENE.instantiate() as LevelButton
		_level_grid.add_child(button)
		button.setup(index)
		button.pressed.connect(GameManager.start_level.bind(index))
		total += GameManager.save.get_stars(LevelCatalog.get_id(index))
	_total_label.text = "%d von %d Sternen" % [total, LevelCatalog.get_count() * SaveData.MAX_STARS]


## Continues with the first level that is not completed yet.
func _on_play_pressed() -> void:
	for index: int in LevelCatalog.get_count():
		if not GameManager.save.is_completed(LevelCatalog.get_id(index)):
			GameManager.start_level(index)
			return
	_show_levels()


func _show_home() -> void:
	_home.show()
	_levels.hide()
	_settings.hide()
	_play_button.grab_focus()


func _show_levels() -> void:
	_home.hide()
	_levels.show()
	(_level_grid.get_child(GameManager.level_index) as LevelButton).grab_focus()


func _show_settings() -> void:
	_home.hide()
	_settings.open()
