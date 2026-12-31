class_name SwarmModel
extends RefCounted

## Pure swarm math: keeps clones from overlapping.


## Returns the velocity that pushes one member away from all others closer than the spacing.
static func separation_velocity(positions: Array[Vector2], index: int, spacing: float, push_speed: float) -> Vector2:
	var push: Vector2 = Vector2.ZERO
	for other: int in positions.size():
		if other == index:
			continue
		var offset: Vector2 = positions[index] - positions[other]
		var distance: float = offset.length()
		if distance >= spacing:
			continue
		# Clones spawn on the same spot, so give each one its own direction to leave it.
		var direction: Vector2 = Vector2.from_angle(index * 2.4) if is_zero_approx(distance) else offset / distance
		push += direction * (1.0 - distance / spacing)
	return push.limit_length(1.0) * push_speed
