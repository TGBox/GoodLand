class_name ShakeCamera
extends Camera2D

## Camera that shakes briefly on impacts.

const MAX_OFFSET: float = 14.0
const DECAY: float = 2.8

var _strength: float = 0.0


func shake(strength: float) -> void:
	_strength = minf(maxf(_strength, strength), 1.0)


func _process(delta: float) -> void:
	_strength = maxf(_strength - DECAY * delta, 0.0)
	var amount: float = MAX_OFFSET * _strength * _strength
	offset = Vector2(randf_range(-amount, amount), randf_range(-amount, amount))
