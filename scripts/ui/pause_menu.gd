class_name PauseMenu
extends CanvasLayer

## Overlay with resume, restart, settings and exit. Also listens for the pause action.

@export var game: Game

@onready var _main_panel: Control = %MainPanel
@onready var _settings_panel: SettingsPanel = %SettingsPanel
@onready var _resume_button: Button = %ResumeButton


func _ready() -> void:
	hide()
	GameManager.pause_toggled.connect(_on_pause_toggled)
	_resume_button.pressed.connect(GameManager.set_paused.bind(false))
	(%RestartButton as Button).pressed.connect(_on_restart_pressed)
	(%SettingsButton as Button).pressed.connect(_show_settings.bind(true))
	(%MenuButton as Button).pressed.connect(GameManager.go_to_menu)
	_settings_panel.closed.connect(_show_settings.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if _settings_panel.visible:
		_show_settings(false)
	elif GameManager.state.phase != GameState.Phase.FINISHED:
		GameManager.set_paused(not GameManager.state.is_paused)


func _on_pause_toggled(is_paused: bool) -> void:
	visible = is_paused
	if is_paused:
		_show_settings(false)


func _show_settings(is_open: bool) -> void:
	_settings_panel.visible = is_open
	_main_panel.visible = not is_open
	if is_open:
		_settings_panel.focus_first()
	else:
		_resume_button.grab_focus()


func _on_restart_pressed() -> void:
	GameManager.set_paused(false)
	game.restart_level()
