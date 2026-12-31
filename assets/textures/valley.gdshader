shader_type sky;
uniform sampler2D valley : source_color, filter_linear;
uniform vec2 framing = vec2(0.34,1.32);
uniform vec2 upper_fade = vec2(0.18,0.25);
void sky() {
	float yaw = atan(EYEDIR.x,-EYEDIR.z);
	// Use the central ridgeline on the return arc to keep a single moon.
	float u = clamp(0.5 + yaw * 0.54,0.005,0.995);
	float height = EYEDIR.y;
	float v = clamp(framing.x - height*framing.y,0.005,0.995);
	float back = smoothstep(0.8,0.96,abs(yaw));
	float ridge = 0.49 + 0.13*sin(yaw*3.0);
	vec3 front = texture(valley,vec2(u,v)).rgb;
	vec3 rear = texture(valley,vec2(ridge,v)).rgb;
	vec3 horizon = mix(front,rear,back);
	float fade = max(smoothstep(upper_fade.x,upper_fade.y,height),smoothstep(0.32,0.49,-height));
	COLOR = mix(horizon,vec3(0.005,0.012,0.032),fade);
}
