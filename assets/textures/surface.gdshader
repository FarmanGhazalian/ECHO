shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 tile;
uniform vec2 repeats;
uniform float brightness = 1.0;
void vertex() {
	if (tile == vec2(1.0)) {
		VERTEX.x *= 0.76 + VERTEX.y * 0.85;
	}
}
void fragment() {
	vec2 uv = UV * vec2(3.0, 2.0) * repeats;
	vec2 coord = tile * 0.5 + 0.003 + fract(uv) * 0.494;
	ALBEDO = textureGrad(atlas, coord, dFdx(uv)*0.494, dFdy(uv)*0.494).rgb * brightness;
	EMISSION = ALBEDO * smoothstep(0.38, 0.9, max(ALBEDO.b, ALBEDO.r)) * 0.72;
	// Grazing light picks up the brushed edges. Keep dark panel seams matte.
	float edge = 1.0 - clamp(dot(NORMAL,VIEW),0.0,1.0);
	float finish = smoothstep(0.055,0.38, ALBEDO.b);
	EMISSION += vec3(0.047,0.103,0.165) * edge * edge * finish;
	ROUGHNESS = (tile == vec2(0.0) ? 0.39 : 0.57) - 0.17 * finish;
	METALLIC = 0.18 + finish * 0.13;
}
