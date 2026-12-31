class_name PowerUpState
extends RefCounted

## Pure size and tempo levels of the swarm. Opposite power-ups cancel each other out.

enum Type { GROW, SHRINK, FASTER, SLOWER }

const SIZE_SCALES: Array[float] = [0.6, 1.0, 1.6]
const TEMPO_SCALES: Array[float] = [0.75, 1.0, 1.35]

## Both levels run from -1 to 1, with 0 as the normal state.
var size_level: int = 0
var tempo_level: int = 0


func reset() -> void:
	size_level = 0
	tempo_level = 0


func apply(type: Type) -> void:
	match type:
		Type.GROW:
			size_level = mini(size_level + 1, 1)
		Type.SHRINK:
			size_level = maxi(size_level - 1, -1)
		Type.FASTER:
			tempo_level = mini(tempo_level + 1, 1)
		Type.SLOWER:
			tempo_level = maxi(tempo_level - 1, -1)


func get_size_scale() -> float:
	return SIZE_SCALES[size_level + 1]


func get_tempo_scale() -> float:
	return TEMPO_SCALES[tempo_level + 1]
