shader_type spatial;
render_mode depth_draw_always, cull_back;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D normal_tex_a : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 shallow_color : source_color = vec3(0.14, 0.28, 0.23);
uniform vec3 deep_color : source_color = vec3(0.035, 0.09, 0.085);
uniform vec3 foam_color : source_color = vec3(0.76, 0.80, 0.78);
uniform float flow_speed = 0.09;
uniform float normal_scale : hint_range(0.0, 1.5) = 0.55;
uniform float absorption_depth : hint_range(0.2, 8.0) = 2.4;
uniform float foam_depth : hint_range(0.05, 1.5) = 0.36;

varying vec3 v_world_pos;


void vertex() {
	float wave = sin(VERTEX.x * 1.3 + TIME * 2.2) * 0.025 + cos(VERTEX.z * 1.7 + TIME * 1.7) * 0.02;
	VERTEX.y += wave;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	vec2 uv_a = v_world_pos.xz * 0.16 + vec2(-TIME * flow_speed, -TIME * flow_speed * 0.25);
	vec2 uv_b = v_world_pos.xz * 0.27 + vec2(-TIME * (flow_speed * 0.7), TIME * (flow_speed * 0.35));

	vec3 n_a = texture(normal_tex_a, uv_a).rgb * 2.0 - 1.0;
	vec3 n_b = texture(normal_tex_b, uv_b).rgb * 2.0 - 1.0;
	vec3 combined_nrm = normalize(n_a + n_b);

	float raw_depth = texture(depth_tex, SCREEN_UV).x;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_depth);
	vec4 view_pos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view_pos.xyz /= max(view_pos.w, 1e-5);
	float water_depth = max(0.0, (-view_pos.z) - (-VERTEX.z));

	float depth_factor = clamp(1.0 - exp(-water_depth / absorption_depth), 0.0, 1.0);
	vec3 base_col = mix(shallow_color, deep_color, depth_factor);

	vec2 refract_uv = clamp(SCREEN_UV + combined_nrm.xy * 0.018 * depth_factor, vec2(0.002), vec2(0.998));
	vec3 bg_col = texture(screen_tex, refract_uv).rgb;
	vec3 water_col = mix(bg_col * shallow_color * 2.1, base_col, clamp(depth_factor * 0.78 + 0.18, 0.0, 0.94));

	float edge_foam = 1.0 - smoothstep(0.02, foam_depth, water_depth);
	float ripple = sin(v_world_pos.x * 2.5 + v_world_pos.z * 1.8 - TIME * 2.6) * 0.5 + 0.5;
	float foam_mask = clamp(edge_foam * (0.55 + 0.45 * ripple), 0.0, 0.85);

	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);
	ALBEDO = mix(water_col, foam_color, foam_mask);
	NORMAL_MAP = combined_nrm * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = mix(0.06, 0.48, foam_mask);
	SPECULAR = mix(0.62, 0.25, foam_mask) + fresnel * 0.3;
	METALLIC = 0.04;
	ALPHA = clamp(0.68 + depth_factor * 0.28 + foam_mask * 0.2, 0.0, 0.98);
}
