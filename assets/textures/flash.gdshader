shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, fog_disabled, cull_disabled;
void fragment() {
	vec2 q = UV*2.0-1.0;
	float reach = max(0.0,1.0-UV.y);
	float tongue = exp(-q.x*q.x*14.0) * smoothstep(0.0,0.18,UV.y)*reach;
	float star = exp(-abs(q.y+0.54)*12.0) * (1.0-abs(q.x));
	float heat = tongue + star * 0.7;
	ALBEDO = mix(vec3(1.0,0.29,0.045),vec3(1.0,0.98,0.67),smoothstep(0.1,0.8,heat));
	ALPHA = clamp(heat*2.25,0.0,1.0);
}
