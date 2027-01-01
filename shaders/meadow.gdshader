shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/grove_wind.gdshaderinc"

varying vec3 blade_color;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float distance_fade = smoothstep(22.0, 36.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	VERTEX.y -= distance_fade * 0.55;
	float wave = sin(TIME * 1.75 - dot(p.xz, vec2(0.32, 0.19)));
	float patch = 0.5 + 0.25 * (sin(p.z * 1.9 + p.x) + sin(p.x * 0.71 - p.z * 0.42));
	blade_color = mix(vec3(0.036, 0.066, 0.019), vec3(0.127, 0.151, 0.042), patch);
	blade_color *= (0.26 + COLOR.r * 0.89) * (0.66 + COLOR.b * 0.64);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.057, -0.014, 0.036) * COLOR.g * wave * grove_gust(p, TIME);
}

void fragment() {
	ALBEDO = blade_color;
	ROUGHNESS = mix(0.94, 0.76, COLOR.r);
	SPECULAR = 0.22;
	AO = mix(0.52, 1.0, COLOR.r);
	BACKLIGHT = blade_color * (0.21 + 0.21 * COLOR.r);
}
