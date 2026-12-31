class_name LevelCatalog
extends RefCounted

## Fixed order, titles and scene paths of all levels.

const TITLES: Array[String] = [
	"Aufbruch",
	"Dornenpfad",
	"Sägewerk",
	"Windschacht",
	"Stampfer",
	"Nachtflug",
	"Mühlental",
	"Herz der Maschine",
]


static func get_count() -> int:
	return TITLES.size()


## Stable key for the save file.
static func get_id(index: int) -> String:
	return "level_%02d" % (index + 1)


static func get_scene_path(index: int) -> String:
	return "res://scenes/levels/%s.tscn" % get_id(index)
