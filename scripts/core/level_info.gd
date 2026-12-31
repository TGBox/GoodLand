class_name LevelInfo
extends RefCounted

## Describes one level: where it is, how it looks and what its rating requires.

const MAX_STARS: int = 3

var id: String
var title: String
var hint: String
var two_star_count: int
var three_star_count: int
var sky_top: Color
var sky_bottom: Color
## Selects the music and the scenery, shared by all levels of one world.
var world: int


func _init(
	level_id: String, level_title: String, level_world: int, two_stars: int, three_stars: int, top: Color, bottom: Color, level_hint: String
) -> void:
	id = level_id
	title = level_title
	world = level_world
	two_star_count = two_stars
	three_star_count = three_stars
	sky_top = top
	sky_bottom = bottom
	hint = level_hint


func get_scene_path() -> String:
	return "res://scenes/levels/%s.tscn" % id


func get_scenery() -> BackdropLayer.Scenery:
	return (world % BackdropLayer.Scenery.size()) as BackdropLayer.Scenery


func get_stars(rescued: int) -> int:
	if rescued <= 0:
		return 0
	if rescued >= three_star_count:
		return 3
	return 2 if rescued >= two_star_count else 1
