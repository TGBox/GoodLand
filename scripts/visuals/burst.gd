class_name Burst
extends CPUParticles2D

## One-shot puff of particles that removes itself.


static func spawn(parent: Node, at_position: Vector2, burst_color: Color, count: int = 14) -> void:
	var burst: Burst = Burst.new()
	burst.position = at_position
	burst.color = burst_color
	burst.amount = count
	parent.add_child(burst)


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	one_shot = true
	explosiveness = 0.95
	lifetime = 0.7
	spread = 180.0
	gravity = Vector2(0.0, 300.0)
	initial_velocity_min = 60.0
	initial_velocity_max = 260.0
	scale_amount_min = 2.0
	scale_amount_max = 7.0
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	color_ramp = fade
	finished.connect(queue_free)
	emitting = true
