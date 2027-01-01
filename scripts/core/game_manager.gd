extends Node

## Global services: current level, progress, pause state and scene changes with a fade.

signal pause_toggled(paused: bool)
signal difficulty_changed
signal dev_mode_changed

const SAVE_PATH: String = "user://save.cfg"
const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const GAME_SCENE: String = "res://scenes/game.tscn"
const FADE_TIME: float = 0.25

var state: GameState = GameState.new()
var save: SaveData = SaveData.new()
var levels: Array[LevelInfo] = LevelCatalog.create_levels()
var difficulties: Array[Difficulty] = Difficulty.create_all()
var level_index: int = 0
## Turned off by automated runs, so they never touch the player's own save file.
var is_saving_enabled: bool = true

var _fade: ColorRect
var _is_changing_scene: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_create_fade()
	save.load_from(SAVE_PATH)
	ScreenModeController.screen_mode_changed.connect(_on_screen_mode_changed)
	if save.is_fullscreen and DisplayServer.get_name() != "headless":
		ScreenModeController.set_fullscreen.call_deferred(true)


func get_level() -> LevelInfo:
	return levels[level_index]


## Falls back to the default if the save names an unknown difficulty.
func get_difficulty() -> Difficulty:
	var fallback: Difficulty = difficulties[0]
	for difficulty: Difficulty in difficulties:
		if difficulty.id == save.difficulty_id:
			return difficulty
		if difficulty.id == Difficulty.DEFAULT_ID:
			fallback = difficulty
	return fallback


func select_next_difficulty() -> void:
	save.difficulty_id = difficulties[(difficulties.find(get_difficulty()) + 1) % difficulties.size()].id
	write_save()
	difficulty_changed.emit()


func toggle_dev_mode() -> void:
	save.is_dev_mode = not save.is_dev_mode
	write_save()
	dev_mode_changed.emit()


func has_next_level() -> bool:
	return level_index + 1 < levels.size()


## The first level is always open, every other one after finishing its predecessor.
## Finished levels stay open, even if the order of the levels changes.
## The developer mode opens all of them.
func is_unlocked(index: int) -> bool:
	return save.is_dev_mode or index == 0 or save.is_finished(levels[index].id) or save.is_finished(levels[index - 1].id)


## First level that is open but not finished, or the last one when all are done.
func get_continue_index() -> int:
	for i: int in levels.size():
		if not save.is_finished(levels[i].id):
			return i
	return levels.size() - 1


func start_level(index: int) -> void:
	level_index = clampi(index, 0, levels.size() - 1)
	_change_scene(GAME_SCENE)


func go_to_menu() -> void:
	_change_scene(MENU_SCENE)


func set_paused(paused: bool) -> void:
	if state.is_paused == paused:
		return
	state.is_paused = paused
	get_tree().paused = paused
	pause_toggled.emit(paused)


## Stores the result of the current level. Returns true for a new best.
func record_result(rescued: int) -> bool:
	var is_new_best: bool = save.record_result(get_level().id, get_difficulty().id, rescued)
	write_save()
	return is_new_best


func write_save() -> void:
	if not is_saving_enabled:
		return
	var error: Error = save.save_to(SAVE_PATH)
	if error != OK:
		push_error("Spielstand konnte nicht gespeichert werden: %s" % error_string(error))


func _change_scene(path: String) -> void:
	if _is_changing_scene:
		return
	_is_changing_scene = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_TIME)
	await tween.finished
	set_paused(false)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_changing_scene = false
	create_tween().tween_property(_fade, "color:a", 0.0, FADE_TIME)


func _on_screen_mode_changed(is_fullscreen: bool) -> void:
	save.is_fullscreen = is_fullscreen
	write_save()


func _create_fade() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.03, 0.04, 0.06, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
