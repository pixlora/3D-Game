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

	vec2 uv_s = v_world_pos.xz * uv_scale_soil;
	vec2 uv_r = v_world_pos.xz * uv_scale_road;
	float macro = value_noise(v_world_pos.xz * 0.075) * 0.35 + value_noise(v_world_pos.xz * 0.23) * 0.15 + 0.72;

	// R: dark forest loam
	vec3 alb_soil = texture(soil_albedo, uv_s).rgb * macro;
	vec3 nrm_soil = texture(soil_normal, uv_s).rgb;
	vec3 orm_soil = texture(soil_orm, uv_s).rgb;

	// G: mossy woodland grass-earth blend (reuse soil detail + rich forest moss tint + rock micro)
	vec3 rock_grass_alb = sample_triplanar_rock(rock_albedo, v_world_pos, v_world_normal, uv_scale_rock * 1.4);
	vec3 alb_moss = mix(alb_soil, rock_grass_alb * vec3(0.72, 0.92, 0.56), 0.68) * macro;
	vec3 nrm_moss = mix(nrm_soil, sample_triplanar_rock(rock_normal, v_world_pos, v_world_normal, uv_scale_rock * 1.4), 0.55);
	vec3 orm_moss = mix(orm_soil, sample_triplanar_rock(rock_orm, v_world_pos, v_world_normal, uv_scale_rock * 1.4), 0.5);

	// B: ancient road stone/cobble
	vec3 alb_road = texture(stone_albedo, uv_r).rgb * vec3(0.78, 0.76, 0.70) * macro;
	vec3 nrm_road = texture(stone_normal, uv_r).rgb;
	vec3 orm_road = texture(stone_orm, uv_r).rgb;

	// A: cliff granite & wet riverbank mud/rock
	vec3 alb_cliff = sample_triplanar_rock(rock_albedo, v_world_pos, v_world_normal, uv_scale_rock) * macro;
	vec3 nrm_cliff = sample_triplanar_rock(rock_normal, v_world_pos, v_world_normal, uv_scale_rock);
	vec3 orm_cliff = sample_triplanar_rock(rock_orm, v_world_pos, v_world_normal, uv_scale_rock);

	vec3 final_alb = alb_soil * w.r + alb_moss * w.g + alb_road * w.b + alb_cliff * w.a;
	vec3 final_nrm = normalize(nrm_soil * w.r + nrm_moss * w.g + nrm_road * w.b + nrm_cliff * w.a);
	vec3 final_orm = orm_soil * w.r + orm_moss * w.g + orm_road * w.b + orm_cliff * w.a;

	// Natural wetness transition down into the river gorge
	float wetness = clamp((wet_level_y - v_world_pos.y) / 2.2, 0.0, 1.0);
	final_alb *= mix(1.0, 0.62, wetness);
	float rough = mix(clamp(final_orm.g, 0.55, 0.98), 0.26, wetness * 0.75);

	ALBEDO = final_alb;
	NORMAL_MAP = final_nrm;
	NORMAL_MAP_DEPTH = normal_depth;
	AO = final_orm.r;
	AO_LIGHT_AFFECT = 0.42;
	ROUGHNESS = rough;
	METALLIC = 0.0;
}
