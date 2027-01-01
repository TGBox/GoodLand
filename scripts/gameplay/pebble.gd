class_name Pebble
extends RigidBody2D

## Little round stone that the swarm kicks around. It only collides with solid shapes, so it never blocks anyone.

const COLOR: Color = Color(0.16, 0.19, 0.23)
const LIGHT_COLOR: Color = Color(0.3, 0.34, 0.39)
## Share of a flyer's speed that a kick passes on.
const KICK: float = 1.1

var radius: float = 10.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	mass = 0.1
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = 0.45
	physics_material_override.friction = 0.5
	angular_damp = 2.0
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = circle
	add_child(shape)


## Hops away from a round body that moves into the pebble. Returns true on a hit.
func kick(center: Vector2, body_radius: float, velocity: Vector2) -> bool:
	var away: Vector2 = position - center
	if away.length() > body_radius + radius:
		return false
	var direction: Vector2 = away.normalized()
	# Only a body that comes closer kicks, so each contact counts once.
	var approach: float = (velocity - linear_velocity).dot(direction)
	if approach <= 0.0:
		return false
	apply_central_impulse((direction * approach * KICK + Vector2(0.0, -approach * 0.25)) * mass)
	return true


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, COLOR)
	draw_circle(Vector2(-0.3, -0.3) * radius, radius * 0.4, LIGHT_COLOR)
