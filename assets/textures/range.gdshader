shader_type spatial;
void fragment() {
	vec2 q = fract(UV * vec2(3.0,2.0)) - vec2(0.5);
	float d = length(q * vec2(1.0,1.5));
	float rings = step(0.92, cos(d * 48.0)) * step(d,0.45);
	ALBEDO = vec3(0.045,0.066,0.088);
	EMISSION = vec3(1.0,0.25,0.025) * max(rings, step(d,0.09));
}
