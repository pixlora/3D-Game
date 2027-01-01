shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;

uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.45;
uniform float normal_scale : hint_range(0.0, 2.5) = 0.9;
uniform float ao_light_affect : hint_range(0.0, 1.0) = 0.35;
uniform vec3 backlight_color : source_color = vec3(0.28, 0.36, 0.14);
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.45;

uniform float wind_strength : hint_range(0.0, 0.5) = 0.085;
uniform float wind_speed : hint_range(0.0, 6.0) = 1.65;
uniform float flutter_strength : hint_range(0.0, 0.2) = 0.024;


#include "res://shaders/grove_wind.gdshaderinc"

uniform float canopy : hint_range(0.0, 1.0) = 0.0;
varying vec3 leaf_tint;
varying float exposure;

void vertex() {
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float time = TIME * wind_speed;
	float phase = dot(pos.xz, vec2(0.32, 0.19));
	float wave = sin(time - phase) + 0.38 * sin(time * 2.17 - phase * 1.6);
	float flutter = sin(time * 4.1 + dot(pos, vec3(2.8, 3.3, 1.9)) + COLOR.b * 6.28);
	float flex = mix(COLOR.r, 1.0 - UV.y, canopy);
	vec3 motion = vec3(0.84, -0.13, 0.54) * wave * wind_strength * flex * grove_gust(pos, TIME);
	motion += vec3(0.42, 0.72, -0.5) * flutter * flutter_strength * COLOR.g * flex;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * motion;
	float season = fract(sin(dot(world_origin.xz, vec2(1.75, 2.63))) * 71.37);
	exposure = mix(1.0, smoothstep(1.0, 10.0, VERTEX.y), canopy);
	leaf_tint = mix(vec3(0.83, 0.91, 1.05), vec3(1.26, 1.09, 0.82), season);
	leaf_tint *= mix(0.71, 1.11, exposure) * (1.0 + 0.12 * sin(phase * 3.0));
}


void fragment() {
	vec4 albedo_sample = texture(albedo_tex, UV);
	vec3 normal_sample = texture(normal_tex, UV).rgb;
	vec3 orm_sample = texture(orm_tex, UV).rgb;

	ALBEDO = albedo_sample.rgb * leaf_tint;
	ALPHA = albedo_sample.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

	// Keep back faces on the same lighting hemisphere as the visible side.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	NORMAL_MAP = normal_sample;
	NORMAL_MAP_DEPTH = normal_scale;

	AO = orm_sample.r;
	AO_LIGHT_AFFECT = ao_light_affect;
	ROUGHNESS = clamp(orm_sample.g + 0.07 * (1.0 - exposure), 0.64, 0.95);
	SPECULAR = 0.26;
	METALLIC = 0.0;
	BACKLIGHT = backlight_color * backlight_strength * (0.38 + exposure) * orm_sample.r * albedo_sample.a;
}
