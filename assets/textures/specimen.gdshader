shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 tile;
uniform bool frontal;
uniform vec3 tint : source_color;
varying vec3 local;
void vertex() {
	local = VERTEX;
	if (frontal && tile.x == 0.0) {
		VERTEX.x *= 0.84 + VERTEX.y * 0.9;
		VERTEX.z += max(0.0,-VERTEX.y)*0.3;
	}
}
void fragment() {
	vec2 uv = UV;
	vec2 cell = tile;
	if (frontal) {
		uv = local.xy * vec2(-0.5,0.5) * -1.0 + 0.5;
		if (local.z < 0.0) {
			cell = vec2(1.0,0.0);
		}
	}
	vec3 shell = texture(atlas,cell*0.5+0.004+clamp(uv,0.0,1.0)*0.492).rgb;
	ALBEDO = shell*tint*1.55;
	ROUGHNESS = 0.46;
	EMISSION = shell * (0.19 + smoothstep(0.18,0.65,shell.r-shell.b)*2.6);
}
