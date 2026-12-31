class_name RunSnapshot
extends RefCounted

## Everything needed to continue a run from the start or from a checkpoint.

var position: Vector2 = Vector2.ZERO
var swarm_count: int = 1
var size_level: int = 0
var tempo_level: int = 0
## Pickups that stay collected because the swarm already profits from them.
var collected: Array[Pickup] = []


static func at_start(start_position: Vector2) -> RunSnapshot:
	var snapshot: RunSnapshot = RunSnapshot.new()
	snapshot.position = start_position
	return snapshot


static func capture(at_position: Vector2, count: int, power_ups: PowerUpState, pickups: Array[Pickup]) -> RunSnapshot:
	var snapshot: RunSnapshot = RunSnapshot.new()
	snapshot.position = at_position
	snapshot.swarm_count = maxi(count, 1)
	snapshot.size_level = power_ups.size_level
	snapshot.tempo_level = power_ups.tempo_level
	for pickup: Pickup in pickups:
		if pickup.is_collected:
			snapshot.collected.append(pickup)
	return snapshot
