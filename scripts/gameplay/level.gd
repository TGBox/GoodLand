class_name Level
extends Node2D

## Root of every level scene. Expects the children Start, Goal, Pickups and Checkpoints.

@export var sky_top: Color = Color(0.32, 0.55, 0.58)
@export var sky_bottom: Color = Color(0.72, 0.86, 0.74)
@export var scroll_speed: float = 210.0
## Rescued clones needed for one, two and three stars.
@export var star_goals: Array[int] = [1, 4, 7]

@onready var start: Marker2D = $Start
@onready var goal: Goal = $Goal


func get_pickups() -> Array[Pickup]:
	var pickups: Array[Pickup] = []
	pickups.assign($Pickups.get_children())
	return pickups


func get_checkpoints() -> Array[Checkpoint]:
	var checkpoints: Array[Checkpoint] = []
	checkpoints.assign($Checkpoints.get_children())
	return checkpoints
