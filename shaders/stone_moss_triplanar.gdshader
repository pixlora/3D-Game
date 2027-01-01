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


#include "res://shaders/vale_surface.gdshaderinc"

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = normalize(v_world_normal);
	vec3 w = pow(abs(n), vec3(triplanar_sharpness));
	w /= dot(w, vec3(1.0));
	vec3 p = v_world_pos * triplanar_scale;
	float streak = tri_sample(surface_detail, p * vec3(1.32, 0.26, 1.32), w).a;
	vec4 grain = tri_sample(surface_detail, p * 3.73, w);
	float mineral = grain.a * 0.7 + grain.b * 0.3;
	// Small changes in joint width follow edge erosion without bending the masonry courses.
	p += vec3(streak - 0.5, mineral - 0.5, grain.a - 0.5) * 0.013;
	vec3 stone = tri_sample(stone_albedo, p, w).rgb;
	vec3 slope = tri_slope(stone_normal, p, w);
	vec2 surface = tri_sample(stone_orm, p, w).rg;
	vec3 moss = tri_sample(moss_albedo, p * 1.45, w).rgb;
	vec3 moss_slope = tri_slope(moss_normal, p * 1.45, w);
	vec2 moss_surface = tri_sample(moss_orm, p * 1.45, w).rg;

	float pores = smoothstep(0.21, 0.63, mineral);
	float moisture = mix(streak, mineral, 0.43);
	float growth = max(n.y, 0.0) * 0.29 + (moisture - 0.39) * moss_variation * 5.6;
	growth += 0.35 * (1.0 - surface.r) + (grain.a - 0.5) * 0.28;
	float mask = smoothstep(moss_threshold - 0.6 / moss_sharpness, moss_threshold + 0.10, growth);
	stone *= mix(vec3(0.32, 0.34, 0.33), vec3(1.24, 1.13, 0.96), streak);
	stone *= 0.40 + 0.81 * pores + 0.25 * grain.b;
	moss = mix(moss * moss_tint, vec3(0.045, 0.064, 0.017), 0.52) * (0.41 + 1.19 * grain.a);
	// Fine pitting stays in world space even on meshes without a tangent stream.
	vec3 grit = tri_slope(surface_detail, p * 3.73, w);
	vec3 world_slope = mix(slope, moss_slope, mask) + grit * (0.55 - mask * 0.24);
	ALBEDO = mix(stone, moss, mask);
	NORMAL = mat3(VIEW_MATRIX) * relief(n, world_slope, normal_depth);
	AO = mix(surface.r, moss_surface.r, mask) * (0.70 + 0.30 * pores);
	AO_LIGHT_AFFECT = ao_light_affect;
	float rough = surface.g + 0.22 * (grain.a - streak) + 0.06 * (1.0 - pores);
	ROUGHNESS = mix(clamp(rough, 0.68, 0.96), clamp(moss_surface.g, 0.89, 0.99), mask);
	SPECULAR = mix(0.31, 0.20, mask);
	METALLIC = 0.0;
}
