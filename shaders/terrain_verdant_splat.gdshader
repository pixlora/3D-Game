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


#include "res://shaders/vale_surface.gdshaderinc"

// Linear RG OpenGL normal, B cavity-shaded grain, A separates gravel, earth and leaf litter.
uniform sampler2D floor_detail : filter_linear_mipmap_anisotropic, repeat_enable;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = normalize(v_world_normal);
	vec2 ground = v_world_pos.xz;
	vec3 weights = pow(abs(n), vec3(4.0));
	weights /= dot(weights, vec3(1.0));

	float drift = texture(detail_mask, ground * 0.041).a;
	float litter = texture(detail_mask, ground * 0.193).a;
	float weather = texture(detail_mask, ground * 0.67).a;
	vec2 warp = vec2(drift, litter) - 0.5;
	vec2 uv_s = ground * uv_scale_soil + warp * vec2(0.18, 0.035);
	vec2 uv_r = ground * uv_scale_road + warp * 0.018;

	// The authored blue road channel peaks near 0.22 on the pilgrim trail.
	// Alpha also encodes flat woodland. Keep exposed granite on the steep banks.
	float woodland = smoothstep(0.72, 0.97, n.y) * smoothstep(wet_level_y, 0.5, v_world_pos.y);
	float cliff = COLOR.a * (1.0 - woodland);
	float trail = smoothstep(0.065, 0.225, COLOR.b + (litter - 0.5) * 0.09);
	float macro = drift * 0.46 + litter * 0.34 + weather * 0.2;
	float paving = trail * smoothstep(0.38, 0.69, macro + (weather - 0.5) * 0.42);
	float moss = smoothstep(0.28, 0.63, macro + 0.17 * COLOR.g - 0.21 * trail);

	// Cross-fade two incommensurate scales to break repeating leaf and pebble clusters.
	vec4 bed = texture(floor_detail, ground * 0.294 + warp * 0.032);
	vec4 fine = texture(floor_detail, ground * 0.467 + vec2(0.21, 0.64));
	vec4 grain = mix(bed, fine, smoothstep(0.31, 0.67, 0.75 * drift + 0.25 * litter));
	float gravel = 1.0 - smoothstep(0.18, 0.49, grain.a);
	float leaves = smoothstep(0.58, 0.91, grain.a);
	float cavities = smoothstep(0.05, 0.44, grain.b);

	vec3 soil = texture(soil_albedo, uv_s).rgb;
	vec2 soil_slope = texture(soil_normal, uv_s).rg * 2.0 - 1.0;
	vec2 soil_surface = texture(soil_orm, uv_s).rg;
	vec3 loam = mix(soil * vec3(1.35, 1.22, 1.09), vec3(0.098, 0.072, 0.046), 0.35 + trail * 0.45);
	loam = mix(loam, vec3(0.053, 0.078, 0.026), moss);
	loam = mix(loam, vec3(0.108, 0.099, 0.083), gravel * (0.84 - 0.55 * moss));
	loam = mix(loam, mix(vec3(0.135, 0.055, 0.016), vec3(0.24, 0.135, 0.042), weather), leaves);
	loam *= 0.26 + 3.9 * grain.b * grain.b;
	soil_slope = soil_slope * 0.48 + (grain.rg * 2.0 - 1.0) * 0.81;

	vec3 road = texture(stone_albedo, uv_r).rgb * vec3(0.67, 0.61, 0.51);
	vec2 stone_slope = texture(stone_normal, uv_r).rg * 2.0 - 1.0;
	vec2 road_surface = texture(stone_orm, uv_r).rg;
	// Dust accumulates in recessed mortar while worn edges expose dry stone.
	paving *= smoothstep(0.35, 0.86, road_surface.r + (grain.b - 0.45) * 0.35) * (1.0 - leaves);
	vec3 ground_color = mix(loam, road * (0.63 + 0.79 * fine.b), paving);
	vec2 slope = mix(soil_slope, stone_slope + (fine.rg - 0.5) * 0.68, paving);
	vec2 ground_orm = mix(soil_surface, road_surface, paving);

	vec3 p = v_world_pos * uv_scale_rock;
	vec3 rock = tri_sample(rock_albedo, p, weights).rgb;
	vec3 rock_slope = tri_slope(rock_normal, p, weights);
	vec2 rock_surface = tri_sample(rock_orm, p, weights).rg;
	vec2 surface = mix(ground_orm, rock_surface, cliff);
	vec3 world_slope = mix(vec3(slope.x, 0.0, -slope.y), rock_slope, cliff);
	float wetness = 1.0 - smoothstep(wet_level_y - 1.3, wet_level_y + 0.65, v_world_pos.y + (weather - 0.5) * 0.55);
	ALBEDO = mix(ground_color, rock, cliff) * (0.59 + macro * 0.85) * (1.0 - 0.4 * wetness);
	NORMAL = mat3(VIEW_MATRIX) * relief(n, world_slope, normal_depth);
	AO = surface.r * mix(0.62 + 0.38 * cavities, 1.0, max(cliff, paving));
	AO_LIGHT_AFFECT = 0.38;
	float rough = surface.g + 0.17 * (weather - grain.b) + 0.12 * moss - 0.09 * gravel;
	ROUGHNESS = mix(clamp(rough, 0.71, 0.98), 0.46 + weather * 0.16, wetness);
	SPECULAR = mix(0.28, 0.47, wetness);
	METALLIC = 0.0;
}
