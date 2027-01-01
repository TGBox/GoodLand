class_name Level
extends Node2D

## Root of every level scene. Expects the children Start, Exit, Pickups and Checkpoints.

signal pickup_collected(pickup: Pickup, collector: PlayerController)
signal checkpoint_reached(index: int)
signal flyer_entered_exit(flyer: PlayerController)

## Dark levels only show what is close to the swarm.
@export var is_dark: bool = false

@onready var _start: Marker2D = $Start
@onready var _exit: LevelExit = $Exit
@onready var _pickups: Node2D = $Pickups
@onready var _checkpoints: Node2D = $Checkpoints


func _ready() -> void:
	add_child(PlantField.new(self))
	for pickup: Pickup in _pickups.get_children():
		pickup.collected.connect(_on_pickup_collected.bind(pickup))
	for checkpoint: Checkpoint in _checkpoints.get_children():
		checkpoint.reached.connect(_on_checkpoint_reached)
	_exit.flyer_entered.connect(flyer_entered_exit.emit)


## Start of the level or, from index 0 on, the position of that checkpoint.
func get_spawn_position(checkpoint_index: int) -> Vector2:
	if checkpoint_index < 0:
		return _start.position
	return (_checkpoints.get_child(checkpoint_index) as Checkpoint).position


func get_exit_position() -> Vector2:
	return _exit.position


func get_checkpoint_count() -> int:
	return _checkpoints.get_child_count()


func light_checkpoints_up_to(index: int) -> void:
	for i: int in index + 1:
		(_checkpoints.get_child(i) as Checkpoint).light()


func _on_pickup_collected(collector: PlayerController, pickup: Pickup) -> void:
	pickup_collected.emit(pickup, collector)


func _on_checkpoint_reached(checkpoint: Checkpoint) -> void:
	checkpoint_reached.emit(checkpoint.get_index())
