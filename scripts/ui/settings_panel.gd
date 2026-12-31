class_name SettingsPanel
extends PanelContainer

## Volume and window settings, used by the main menu and the pause menu.

signal closed

@onready var _music_slider: HSlider = %MusicSlider
@onready var _effects_slider: HSlider = %EffectsSlider
@onready var _fullscreen_check: CheckButton = %FullscreenCheck
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	_music_slider.value = GameManager.save.music_volume
	_effects_slider.value = GameManager.save.effects_volume
	_music_slider.value_changed.connect(_on_music_changed)
	_effects_slider.value_changed.connect(_on_effects_changed)
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	ScreenModeController.screen_mode_changed.connect(_show_fullscreen)
	_back_button.pressed.connect(close)


func open() -> void:
	_show_fullscreen(ScreenModeController.is_fullscreen())
	show()
	_music_slider.grab_focus()


func close() -> void:
	GameManager.store_save()
	hide()
	closed.emit()


func _show_fullscreen(is_on: bool) -> void:
	_fullscreen_check.set_pressed_no_signal(is_on)
	_fullscreen_check.text = "Vollbild (F11): %s" % ("An" if is_on else "Aus")


func _on_music_changed(value: float) -> void:
	GameManager.save.music_volume = value
	AudioManager.set_volume(AudioManager.MUSIC_BUS, value)


func _on_effects_changed(value: float) -> void:
	GameManager.save.effects_volume = value
	AudioManager.set_volume(AudioManager.EFFECTS_BUS, value)
	AudioManager.play(&"collect")


func _on_fullscreen_toggled(is_on: bool) -> void:
	ScreenModeController.set_fullscreen(is_on)
