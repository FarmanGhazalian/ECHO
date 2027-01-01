shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 outward;
void vertex() {
	outward = MODELVIEW_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	vec3 n = normalize(outward);
	float fibers = 0.68 + 0.32*sin(UV.x*34.0+3.0*UV.y);
	float edge = pow(1.0 - clamp(abs(dot(n,VIEW)),0.0,1.0),3.0);
	float sheen = pow(max(0.0,dot(n,normalize(vec3(-0.45,0.84,0.32)))),6.0);
	ALBEDO = vec3(0.045,0.046,0.062) + COLOR.r * vec3(0.041,0.043,0.05)
		+ vec3(0.21,0.32,0.48) * (edge*0.53 + sheen*COLOR.r*0.58)*fibers;
}
