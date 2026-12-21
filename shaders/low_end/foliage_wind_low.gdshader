shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Low-end runtime fallback for foliage_wind.gdshader.
// Uses a single bilinear albedo+alpha fetch and cheap local-space wind without inverse(mat3) or BACKLIGHT.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.45;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.085;
uniform float wind_speed : hint_range(0.0, 6.0) = 1.65;
uniform float canopy : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_leaf_tint;


void vertex() {
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	float phase = dot(world_origin.xz + VERTEX.xz, vec2(0.32, 0.19));
	float wave = sin(TIME * wind_speed - phase);
	float flex = mix(COLOR.r, 1.0 - UV.y, canopy);
	VERTEX.x += wave * wind_strength * flex;
	VERTEX.z += wave * wind_strength * 0.6 * flex;
	float season = fract(sin(dot(world_origin.xz, vec2(1.75, 2.63))) * 71.37);
	float exposure = mix(1.0, smoothstep(1.0, 10.0, VERTEX.y), canopy);
	v_leaf_tint = mix(vec3(0.81, 0.95, 1.04), vec3(1.42, 1.18, 0.78), season) * mix(0.80, 1.20, exposure);
}


void fragment() {
	vec4 albedo_sample = texture(albedo_tex, UV);
	ALBEDO = albedo_sample.rgb * v_leaf_tint;
	ALPHA = albedo_sample.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
}
