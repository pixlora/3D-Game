shader_type spatial;
render_mode cull_back, depth_draw_opaque;
// Low-end runtime fallback for water_river_pbr.gdshader.
// Eliminates hint_screen_texture and hint_depth_texture full-screen copy passes.

uniform sampler2D normal_tex_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 shallow_color : source_color = vec3(0.14, 0.28, 0.23);
uniform vec3 deep_color : source_color = vec3(0.035, 0.09, 0.085);
uniform vec3 foam_color : source_color = vec3(0.76, 0.80, 0.78);
uniform float flow_speed = 0.09;
uniform float normal_scale : hint_range(0.0, 1.5) = 0.55;

varying vec3 v_world_pos;


void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	vec2 uv_a = v_world_pos.xz * 0.16 + vec2(-TIME * flow_speed, -TIME * flow_speed * 0.25);
	vec3 n_a = texture(normal_tex_a, uv_a).rgb;
	float ripple = sin(v_world_pos.x * 1.9 + v_world_pos.z * 1.4 - TIME * 2.2) * 0.5 + 0.5;
	float foam_mask = smoothstep(0.82, 0.98, ripple) * 0.22;
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);

	vec3 base_col = mix(deep_color, shallow_color, 0.35 + fresnel * 0.55);
	ALBEDO = mix(base_col, foam_color, foam_mask);
	NORMAL_MAP = n_a;
	NORMAL_MAP_DEPTH = normal_scale * 0.85;
	ROUGHNESS = mix(0.10, 0.42, foam_mask);
	SPECULAR = 0.58 + fresnel * 0.25;
	METALLIC = 0.05;
	ALPHA = clamp(0.84 + fresnel * 0.12, 0.0, 0.96);
}
