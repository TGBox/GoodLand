class_name Burst
extends CPUParticles2D

## One-shot particle burst that removes itself when done.


static func create(at_position: Vector2, burst_color: Color, particle_count: int) -> Burst:
	var burst: Burst = Burst.new()
	burst.position = at_position
	burst.color = burst_color
	burst.amount = particle_count
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.lifetime = 0.7
	burst.spread = 180.0
	burst.gravity = Vector2(0.0, 500.0)
	burst.initial_velocity_min = 80.0
	burst.initial_velocity_max = 320.0
	burst.scale_amount_min = 3.0
	burst.scale_amount_max = 8.0
	burst.finished.connect(burst.queue_free)
	return burst


func _ready() -> void:
	emitting = true
