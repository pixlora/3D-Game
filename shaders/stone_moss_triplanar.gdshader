shader_type spatial;
render_mode cull_back;

uniform sampler2D stone_albedo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D stone_normal : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D stone_orm : hint_default_white, filter_linear_mipmap_anisotropic;

uniform sampler2D moss_albedo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D moss_normal : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D moss_orm : hint_default_white, filter_linear_mipmap_anisotropic;

uniform float triplanar_scale : hint_range(0.05, 4.0) = 0.38;
uniform float triplanar_sharpness : hint_range(1.0, 16.0) = 5.0;
uniform float normal_depth : hint_range(0.0, 2.5) = 1.15;
uniform float ao_light_affect : hint_range(0.0, 1.0) = 0.4;

uniform sampler2D surface_detail : filter_linear_mipmap_anisotropic;
uniform float moss_threshold : hint_range(-0.5, 0.95) = 0.36;
uniform float moss_sharpness : hint_range(1.0, 16.0) = 5.5;
uniform float moss_variation : hint_range(0.0, 0.8) = 0.28;
uniform vec3 moss_tint = vec3(0.75, 0.86, 0.65);

varying vec3 v_world_pos;
varying vec3 v_world_normal;


vec4 sample_triplanar(sampler2D tex, vec3 pos, vec3 weights) {
	vec4 cx = texture(tex, pos.zy * triplanar_scale);
	vec4 cy = texture(tex, pos.xz * triplanar_scale);
	vec4 cz = texture(tex, pos.xy * triplanar_scale);
	return cx * weights.x + cy * weights.y + cz * weights.z;
}


void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {
	vec3 w_norm = normalize(v_world_normal);
	vec3 tri_weights = pow(abs(w_norm), vec3(triplanar_sharpness));
	tri_weights /= max(tri_weights.x + tri_weights.y + tri_weights.z, 1e-5);

	vec3 s_alb = sample_triplanar(stone_albedo, v_world_pos, tri_weights).rgb;
	vec3 s_nrm = sample_triplanar(stone_normal, v_world_pos, tri_weights).rgb;
	vec3 s_orm = sample_triplanar(stone_orm, v_world_pos, tri_weights).rgb;

	vec3 m_alb = sample_triplanar(moss_albedo, v_world_pos * 1.45, tri_weights).rgb;
	vec3 m_nrm = sample_triplanar(moss_normal, v_world_pos * 1.45, tri_weights).rgb;
	vec3 m_orm = sample_triplanar(moss_orm, v_world_pos * 1.45, tri_weights).rgb;

	float up_factor = dot(w_norm, vec3(0.0, 1.0, 0.0));
	// Water runs down the faces. Fine mineral grain breaks up the edges of each damp patch.
	vec3 p = v_world_pos;
	float streak = sample_triplanar(surface_detail, p * vec3(1.4, 0.32, 1.4), tri_weights).a;
	vec4 grain = sample_triplanar(surface_detail, p * 3.7, tri_weights);
	float patch_noise = 0.65 * streak + 0.35 * grain.a;
	float growth = up_factor * 0.52 + (patch_noise - 0.41) * moss_variation * 8.0;
	float moss_mask = smoothstep(moss_threshold - 1.0 / moss_sharpness, moss_threshold + 0.1, growth);
	s_alb *= mix(vec3(0.18, 0.23, 0.22), vec3(1.2, 1.16, 1.02), patch_noise);
	s_alb *= mix(0.55, 1.35, grain.a);

	ALBEDO = mix(s_alb, m_alb * moss_tint, moss_mask);
	NORMAL_MAP = mix(s_nrm, m_nrm, moss_mask);
	NORMAL_MAP.xy += (grain.rg - 0.5) * 0.72;
	NORMAL_MAP_DEPTH = normal_depth;

	float combined_ao = mix(s_orm.r, m_orm.r, moss_mask);
	float combined_rough = mix(s_orm.g, max(m_orm.g, 0.86), moss_mask);

	AO = combined_ao;
	AO_LIGHT_AFFECT = ao_light_affect;
	ROUGHNESS = clamp(combined_rough + 0.28 * (grain.a - streak), 0.42, 1.0);
	METALLIC = 0.0;
}
