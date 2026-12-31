shader_type canvas_item;

// Darkens the screen edges, so the eye stays on the swarm.
uniform float strength : hint_range(0.0, 1.0) = 0.55;

void fragment() {
	float edge = distance(UV, vec2(0.5)) * 1.35;
	COLOR = vec4(0.02, 0.03, 0.04, smoothstep(0.45, 1.05, edge) * strength);
}
