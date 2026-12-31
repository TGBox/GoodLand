extends Node

## Central autoload for the current run, saved progress, settings and scene changes.

signal score_changed(new_score: int)
signal pause_toggled(paused: bool)

const SAVE_PATH: String = "user://save.cfg"
const MENU_SCENE: String = "res://scenes/main.tscn"
const RUN_SCENE: String = "res://scenes/run.tscn"

var state: GameState = GameState.new()
var save: SaveData = SaveData.new()
## Index of the level that the run scene loads.
var level_index: int = 0
## True after leaving a level, so the menu opens at the level selection.
var returns_to_levels: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	save.load_from(SAVE_PATH)
	# The other autoloads are not ready yet.
	_apply_settings.call_deferred()


func add_score(points: int) -> void:
	var updated: int = state.add_score(points)
	score_changed.emit(updated)


func reset_score() -> void:
	state.reset_score()
	score_changed.emit(state.score)


func set_paused(paused: bool) -> void:
	if state.is_paused == paused:
		return
	state.toggle_pause()
	get_tree().paused = paused
	pause_toggled.emit(paused)


func start_level(index: int) -> void:
	set_paused(false)
	level_index = index
	get_tree().change_scene_to_file(RUN_SCENE)


func open_menu() -> void:
	set_paused(false)
	returns_to_levels = true
	get_tree().change_scene_to_file(MENU_SCENE)


## Stores the result of the current level and returns its stars.
func finish_level(rescued: int, star_goals: Array[int]) -> int:
	var stars: int = SaveData.compute_stars(rescued, star_goals)
	save.record_result(LevelCatalog.get_id(level_index), rescued, stars)
	store_save()
	return stars


func store_save() -> void:
	var error: Error = save.save_to(SAVE_PATH)
	if error != OK:
		push_warning("Speicherstand konnte nicht geschrieben werden: %s" % error_string(error))


func _apply_settings() -> void:
	AudioManager.set_volume(AudioManager.MUSIC_BUS, save.music_volume)
	AudioManager.set_volume(AudioManager.EFFECTS_BUS, save.effects_volume)
	if save.is_fullscreen:
		ScreenModeController.set_fullscreen(true)
	ScreenModeController.screen_mode_changed.connect(_on_screen_mode_changed)


func _on_screen_mode_changed(is_fullscreen: bool) -> void:
	save.is_fullscreen = is_fullscreen
	store_save()
