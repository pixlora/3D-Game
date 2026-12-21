shader_type spatial;
render_mode cull_back;
// Low-end runtime fallback for stone_moss_triplanar.gdshader.
// Replaces 24 anisotropic triplanar fetches with 1-2 dominant-axis bilinear fetches.

uniform sampler2D stone_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D moss_albedo : source_color, filter_linear_mipmap, repeat_enable;

uniform float triplanar_scale : hint_range(0.05, 4.0) = 0.38;
uniform float moss_threshold : hint_range(-0.5, 0.95) = 0.36;
uniform float moss_sharpness : hint_range(1.0, 16.0) = 5.5;
uniform vec3 moss_tint = vec3(0.75, 0.86, 0.65);

varying vec3 v_world_pos;
varying vec3 v_world_normal;


void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {
	vec3 w_norm = normalize(v_world_normal);
	vec3 an = abs(w_norm);
	vec2 uv = ((an.y >= an.x && an.y >= an.z) ? v_world_pos.xz : ((an.x >= an.z) ? v_world_pos.zy : v_world_pos.xy)) * triplanar_scale;

	vec3 s_alb = texture(stone_albedo, uv).rgb * 0.88;
	float up_factor = w_norm.y;
	float moss_mask = smoothstep(moss_threshold - 1.0 / max(moss_sharpness, 1.0), moss_threshold + 0.1, up_factor * 0.58);

	if (moss_mask > 0.03) {
		vec3 m_alb = texture(moss_albedo, uv * 1.45).rgb * moss_tint;
		ALBEDO = mix(s_alb, m_alb, moss_mask);
		ROUGHNESS = mix(0.76, 0.90, moss_mask);
	} else {
		ALBEDO = s_alb;
		ROUGHNESS = 0.76;
	}
	METALLIC = 0.0;
}
