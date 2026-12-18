shader_type spatial;
render_mode cull_back;

uniform sampler2D soil_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D stone_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D detail_mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float uv_scale_soil : hint_range(0.05, 2.0) = 0.28;
uniform float uv_scale_rock : hint_range(0.05, 2.0) = 0.24;
uniform float uv_scale_road : hint_range(0.05, 2.0) = 0.36;
uniform float normal_depth : hint_range(0.0, 2.5) = 1.25;
uniform float wet_level_y = -3.2;

varying vec3 v_world_pos;
varying vec3 v_world_normal;


float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}


float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}


vec3 sample_triplanar_rock(sampler2D tex, vec3 pos, vec3 w_norm, float scale) {
	vec3 w = pow(abs(w_norm), vec3(4.0));
	w /= max(w.x + w.y + w.z, 1e-5);
	vec3 cx = texture(tex, pos.zy * scale).rgb;
	vec3 cy = texture(tex, pos.xz * scale).rgb;
	vec3 cz = texture(tex, pos.xy * scale).rgb;
	return cx * w.x + cy * w.y + cz * w.z;
}


void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {
	vec4 w = max(COLOR, vec4(0.0001));
	w /= (w.r + w.g + w.b + w.a);

	vec2 ground = v_world_pos.xz;
	float drift = texture(detail_mask, ground * 0.053).a;
	float litter = texture(detail_mask, ground * 0.49).a;
	vec4 grit = texture(detail_mask, ground * 1.37);
	vec2 uv_s = ground * uv_scale_soil + vec2(drift, litter) * vec2(0.12, 0.025);
	// The alpha channel also covers flat woodland. Keep exposed granite on banks and slopes.
	float woodland = smoothstep(0.78, 0.97, v_world_normal.y) * smoothstep(wet_level_y, 0.8, v_world_pos.y);
	float topsoil = w.a * woodland * smoothstep(0.12, 0.56, drift + 0.18 * litter);
	w.a -= topsoil;
	w.rg += topsoil * vec2(0.42, 0.58);
	w *= clamp(vec4(1.4 - litter, drift + litter, 1.5 - grit.a, 1.0) + (grit.a - 0.5), 0.2, 1.8);
	w /= dot(w, vec4(1.0));
	vec2 uv_r = v_world_pos.xz * uv_scale_road;
	float macro = value_noise(v_world_pos.xz * 0.075) * 0.35 + value_noise(v_world_pos.xz * 0.23) * 0.15 + 0.72;

	// R: dark forest loam
	vec3 alb_soil = texture(soil_albedo, uv_s).rgb * macro;
	vec3 nrm_soil = texture(soil_normal, uv_s).rgb;
	vec3 orm_soil = texture(soil_orm, uv_s).rgb;

	// G: mossy woodland grass-earth blend
	float cover = smoothstep(0.34, 0.68, 0.48 * drift + 0.32 * litter + 0.2 * grit.a + w.g * 0.16);
	vec3 turf = mix(vec3(0.032, 0.048, 0.016), vec3(0.123, 0.156, 0.048), grit.a);
	vec3 alb_moss = mix(alb_soil, turf * macro, cover);
	alb_soil *= mix(vec3(0.58, 0.51, 0.4), vec3(1.62, 1.37, 1.04), grit.a);
	alb_soil = mix(alb_soil, turf * macro, cover * 0.58);
	vec3 nrm_moss = nrm_soil;
	vec3 orm_moss = mix(orm_soil, vec3(0.86, 0.96, 0.0), cover);

	// B: ancient road stone/cobble
	vec3 alb_road = texture(stone_albedo, uv_r).rgb * vec3(0.78, 0.76, 0.70) * macro;
	vec3 nrm_road = texture(stone_normal, uv_r).rgb;
	vec3 orm_road = texture(stone_orm, uv_r).rgb;

	// A: cliff granite & wet riverbank mud/rock
	vec3 alb_cliff = sample_triplanar_rock(rock_albedo, v_world_pos, v_world_normal, uv_scale_rock) * macro;
	vec3 nrm_cliff = sample_triplanar_rock(rock_normal, v_world_pos, v_world_normal, uv_scale_rock);
	vec3 orm_cliff = sample_triplanar_rock(rock_orm, v_world_pos, v_world_normal, uv_scale_rock);

	vec3 final_alb = alb_soil * w.r + alb_moss * w.g + alb_road * w.b + alb_cliff * w.a;
	vec3 final_nrm = nrm_soil * w.r + nrm_moss * w.g + nrm_road * w.b + nrm_cliff * w.a;
	final_nrm.xy += (grit.rg - 0.5) * (w.r + w.g) * 0.48;
	vec3 final_orm = orm_soil * w.r + orm_moss * w.g + orm_road * w.b + orm_cliff * w.a;

	// Natural wetness transition down into the river gorge
	float wetness = clamp((wet_level_y - v_world_pos.y) / 2.2, 0.0, 1.0);
	final_alb *= mix(1.0, 0.62, wetness);
	float rough = mix(clamp(final_orm.g, 0.55, 0.98), 0.26, wetness * 0.75);

	ALBEDO = final_alb * mix(0.61, 1.36, grit.a);
	NORMAL_MAP = final_nrm;
	NORMAL_MAP_DEPTH = normal_depth;
	AO = final_orm.r;
	AO_LIGHT_AFFECT = 0.42;
	ROUGHNESS = clamp(rough + (litter - 0.5) * 0.29, 0.22, 1.0);
	METALLIC = 0.0;
}
