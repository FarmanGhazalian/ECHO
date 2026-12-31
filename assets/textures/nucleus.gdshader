shader_type spatial;
render_mode unshaded;

void fragment() {
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float phase = UV.y * 68.0 + TIME * 2.2 + 3.0 * sin(UV.x * 12.5664 + TIME);
	float arc = pow(0.5 + 0.5 * sin(phase), 6.0);
	float core = pow(1.0 - rim, 7.0);
	vec3 plasma = mix(vec3(0.003,0.035,0.31), vec3(0.08,0.71,1.0), arc);
	ALBEDO = mix(plasma,vec3(0.87,1.0,1.0),clamp(core + rim * rim,0.0,1.0));
}
