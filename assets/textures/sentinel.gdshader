shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 tile;
uniform vec3 extents;
void vertex() {
	float bevel = min(0.075,min(extents.x,min(extents.y,extents.z))*0.42);
	vec3 core = clamp(VERTEX, -extents + bevel, extents - bevel);
	vec3 outward = normalize(VERTEX - core);
	VERTEX = core + outward * bevel;
	NORMAL = outward;
}
void fragment() {
	vec2 uv = fract(UV * vec2(3.,2.));
	vec3 c = texture(atlas, tile * 0.5 + 0.004 + uv * 0.492).rgb;
	ALBEDO = c;
	METALLIC = 0.44;
	ROUGHNESS = 0.39;
	EMISSION = c * (0.13 + 1.6 * smoothstep(0.2,0.68,c.r - c.b));
}
