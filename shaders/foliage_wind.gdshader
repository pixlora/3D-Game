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


void vertex() {
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	float phase = COLOR.b * 6.28318 + world_origin.x * 0.37 + world_origin.z * 0.53;
	float primary = sin(TIME * wind_speed + phase) * wind_strength * COLOR.r;
	float gust = sin(TIME * (wind_speed * 2.1) + VERTEX.x * 1.8 + VERTEX.z * 1.4 + phase) * (wind_strength * 0.35) * COLOR.r;
	float flutter = sin(TIME * (wind_speed * 3.4) + VERTEX.x * 6.0 + VERTEX.y * 5.0 + phase) * flutter_strength * COLOR.g;

	VERTEX.x += primary + gust + flutter;
	VERTEX.z += (primary * 0.65) - flutter * 0.5;
}


void fragment() {
	vec4 albedo_sample = texture(albedo_tex, UV);
	vec3 normal_sample = texture(normal_tex, UV).rgb;
	vec3 orm_sample = texture(orm_tex, UV).rgb;

	ALBEDO = albedo_sample.rgb;
	ALPHA = albedo_sample.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

	NORMAL_MAP = normal_sample;
	NORMAL_MAP_DEPTH = normal_scale;

	AO = orm_sample.r;
	AO_LIGHT_AFFECT = ao_light_affect;
	ROUGHNESS = orm_sample.g;
	METALLIC = orm_sample.b;
	BACKLIGHT = backlight_color * backlight_strength;
}
