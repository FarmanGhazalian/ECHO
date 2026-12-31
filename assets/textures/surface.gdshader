shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 tile;
uniform vec2 repeats;
uniform float brightness = 1.0;
void fragment() {
	vec2 uv = UV * vec2(3.0, 2.0) * repeats;
	vec2 coord = tile * 0.5 + 0.003 + fract(uv) * 0.494;
	ALBEDO = textureGrad(atlas, coord, dFdx(uv)*0.494, dFdy(uv)*0.494).rgb * brightness;
	ROUGHNESS = 0.58;
	METALLIC = 0.18;
}
