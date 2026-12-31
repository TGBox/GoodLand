shader_type canvas_item;

// Hides everything outside a soft circle of light around the swarm.
uniform vec2 light_position = vec2(0.5);
uniform float light_radius = 0.36;
uniform float aspect = 1.7778;

void fragment() {
	float distance_to_light = distance(UV * vec2(aspect, 1.0), light_position * vec2(aspect, 1.0));
	COLOR = vec4(0.01, 0.015, 0.03, smoothstep(light_radius * 0.55, light_radius * 1.5, distance_to_light) * 0.93);
}
