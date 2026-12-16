shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;

uniform vec3 mist_color : source_color = vec3(0.22, 0.38, 0.30);
uniform vec3 core_glow : source_color = vec3(0.55, 0.68, 0.38);
uniform float swirl_speed = 0.45;


void fragment() {
	vec2 uv_a = UV * vec2(2.0, 3.0) + vec2(TIME * swirl_speed * 0.4, -TIME * swirl_speed);
	vec2 uv_b = UV * vec2(3.5, 2.0) + vec2(-TIME * swirl_speed * 0.3, -TIME * swirl_speed * 0.7);
	float w1 = sin(uv_a.x * 6.283 + sin(uv_b.y * 5.0)) * 0.5 + 0.5;
	float w2 = cos(uv_b.x * 4.5 - uv_a.y * 4.0) * 0.5 + 0.5;
	float swirl = clamp(w1 * 0.55 + w2 * 0.45, 0.0, 1.0);

	float edge_x = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);
	float edge_y = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.72, UV.y);
	float fresnel = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);

	ALBEDO = mix(mist_color, core_glow, swirl * 0.45 + fresnel * 0.35);
	EMISSION = core_glow * (swirl * 0.35 + fresnel * 0.45);
	ALPHA = clamp((0.38 + swirl * 0.42 + fresnel * 0.25) * edge_x * edge_y, 0.0, 0.88);
}
