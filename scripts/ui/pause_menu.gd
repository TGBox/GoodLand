class_name PauseMenu
extends Control

## Pauses a run and offers everything that is possible from there.

signal checkpoint_requested
signal restart_requested

@onready var _menu: Control = $Center/Menu
@onready var _settings: SettingsPanel = $Center/Settings
@onready var _resume_button: Button = %ResumeButton
@onready var _settings_button: Button = %SettingsButton


func _ready() -> void:
	hide()
	_settings.hide()
	_resume_button.pressed.connect(close)
	(%CheckpointButton as Button).pressed.connect(_on_checkpoint_pressed)
	(%RestartButton as Button).pressed.connect(_on_restart_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	(%LevelsButton as Button).pressed.connect(GameManager.open_menu)
	_settings.closed.connect(_on_settings_closed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and GameManager.state.phase == GameState.Phase.RUNNING:
		open()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if _settings.visible:
		_settings.close()
	elif visible:
		close()
	else:
		open()


func open() -> void:
	if visible or GameManager.state.phase == GameState.Phase.FINISHED:
		return
	GameManager.set_paused(true)
	show()
	_menu.show()
	_resume_button.grab_focus()


func close() -> void:
	hide()
	GameManager.set_paused(false)


func _on_checkpoint_pressed() -> void:
	close()
	checkpoint_requested.emit()


func _on_restart_pressed() -> void:
	close()
	restart_requested.emit()


func _on_settings_pressed() -> void:
	_menu.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_menu.show()
	_settings_button.grab_focus()
