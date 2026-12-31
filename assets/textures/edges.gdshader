shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge = smoothstep(0.28, 2.0, dot(p,p));
	COLOR = vec4(0.005, 0.024, 0.062, edge * 0.42);
}
