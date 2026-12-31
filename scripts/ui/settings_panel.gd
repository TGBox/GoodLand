class_name SettingsPanel
extends PanelContainer

## Volume and window settings, used by the main menu and the pause menu.

signal closed

@onready var _music_slider: HSlider = %MusicSlider
@onready var _effect_slider: HSlider = %EffectSlider
@onready var _fullscreen_button: CheckButton = %FullscreenButton


func _ready() -> void:
	_music_slider.set_value_no_signal(GameManager.save.music_volume)
	_effect_slider.set_value_no_signal(GameManager.save.sfx_volume)
	_fullscreen_button.set_pressed_no_signal(ScreenModeController.is_fullscreen())
	_music_slider.value_changed.connect(_on_music_changed)
	_effect_slider.value_changed.connect(_on_effect_changed)
	_fullscreen_button.toggled.connect(ScreenModeController.set_fullscreen)
	ScreenModeController.screen_mode_changed.connect(_fullscreen_button.set_pressed_no_signal)
	(%BackButton as Button).pressed.connect(_close)


func focus_first() -> void:
	_music_slider.grab_focus()


func _on_music_changed(value: float) -> void:
	GameManager.save.music_volume = value
	AudioManager.apply_volumes()


func _on_effect_changed(value: float) -> void:
	GameManager.save.sfx_volume = value
	AudioManager.apply_volumes()
	AudioManager.play(&"click")


func _close() -> void:
	GameManager.write_save()
	closed.emit()
