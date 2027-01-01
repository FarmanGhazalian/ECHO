shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float shade = max(0.0, 1.0 - dot(p,p));
	ALBEDO = vec3(0.0, 0.004, 0.013);
	ALPHA = shade * shade * 0.68;
}
