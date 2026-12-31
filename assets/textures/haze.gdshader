shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, fog_disabled;
uniform vec4 tint : source_color;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float halo = max(0.0, 1.0 - dot(p, p));
	ALBEDO = tint.rgb;
	ALPHA = halo * halo * halo * 0.085;
}
