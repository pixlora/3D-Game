shader_type spatial;
render_mode cull_disabled;

varying vec3 blade_color;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float distance_fade = smoothstep(22.0, 36.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	VERTEX.y -= distance_fade * 0.55;
	float wave = sin(TIME * 1.75 - dot(p.xz, vec2(0.32, 0.19)));
	float patch = 0.5 + 0.25 * (sin(p.z * 1.9 + p.x) + sin(p.x * 0.71 - p.z * 0.42));
	blade_color = mix(vec3(0.043, 0.086, 0.024), vec3(0.185, 0.211, 0.056), patch);
	blade_color *= (0.26 + COLOR.r * 0.89) * (0.66 + COLOR.b * 0.64);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.057, -0.014, 0.036) * COLOR.g * wave;
}

void fragment() {
	ALBEDO = blade_color;
	ROUGHNESS = 0.84;
	BACKLIGHT = blade_color * 0.47;
}
