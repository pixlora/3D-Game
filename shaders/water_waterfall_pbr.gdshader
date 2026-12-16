shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D streak_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 water_tint : source_color = vec3(0.24, 0.36, 0.34);
uniform vec3 foam_tint : source_color = vec3(0.84, 0.88, 0.86);
uniform float fall_speed = 1.35;


void vertex() {
	VERTEX.z += sin(UV.y * 12.0 - TIME * 7.5 + UV.x * 4.0) * 0.09;
}


void fragment() {
	vec2 uv1 = vec2(UV.x * 3.5, UV.y * 2.2 - TIME * fall_speed);
	vec2 uv2 = vec2(UV.x * 6.0 + 0.3, UV.y * 3.6 - TIME * (fall_speed * 1.35));
	vec3 n1 = texture(streak_normal, uv1).rgb;
	vec3 n2 = texture(streak_normal, uv2).rgb;

	float streak = sin(UV.x * 28.0 + n1.r * 5.0 - TIME * 6.0) * 0.5 + 0.5;
	float base_foam = smoothstep(0.68, 0.98, UV.y) + smoothstep(0.24, 0.0, UV.y) * 0.85;
	float foam = clamp(streak * 0.52 + base_foam, 0.0, 1.0);

	float side_fade = smoothstep(0.0, 0.14, UV.x) * smoothstep(1.0, 0.86, UV.x);
	ALBEDO = mix(water_tint, foam_tint, foam);
	NORMAL_MAP = mix(n1, n2, 0.5);
	NORMAL_MAP_DEPTH = 0.85;
	ROUGHNESS = mix(0.14, 0.55, foam);
	ALPHA = clamp((0.68 + foam * 0.28) * side_fade, 0.0, 0.95);
}
