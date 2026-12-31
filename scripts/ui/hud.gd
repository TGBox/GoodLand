class_name Hud
extends CanvasLayer

## Shows swarm size, progress and short messages during a level.

const NOTICE_TIME: float = 1.6

var _notice_tween: Tween

@onready var _count_label: Label = %CountLabel
@onready var _progress_bar: ProgressBar = %ProgressBar
@onready var _title_label: Label = %TitleLabel
@onready var _message_label: Label = %MessageLabel
@onready var _notice_label: Label = %NoticeLabel
@onready var _pause_button: Button = %PauseButton


func _ready() -> void:
	_notice_label.modulate.a = 0.0
	_pause_button.pressed.connect(GameManager.set_paused.bind(true))


func show_counts(swarm_count: int, rescued: int) -> void:
	_count_label.text = "Schwarm: %d" % swarm_count
	if rescued > 0:
		_count_label.text += "   Gerettet: %d" % rescued


func show_progress(progress: float) -> void:
	_progress_bar.value = progress


func show_notice(text: String) -> void:
	_notice_label.text = text
	_notice_label.modulate.a = 1.0
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_TIME * 0.6)
	_notice_tween.tween_property(_notice_label, "modulate:a", 0.0, NOTICE_TIME * 0.4)


func show_phase(phase: GameState.Phase, info: LevelInfo, level_number: int, is_at_checkpoint: bool) -> void:
	_title_label.text = "%d. %s" % [level_number, info.title] if phase == GameState.Phase.READY else ""
	_pause_button.visible = phase != GameState.Phase.FINISHED
	match phase:
		GameState.Phase.READY:
			_message_label.text = "Drücken zum Weiterfliegen" if is_at_checkpoint else info.hint
		GameState.Phase.FAILED:
			_message_label.text = "Schwarm verloren"
		GameState.Phase.FINISHED:
			_message_label.text = "Geschafft!"
		_:
			_message_label.text = ""
