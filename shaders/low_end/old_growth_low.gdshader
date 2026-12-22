shader_type spatial;
render_mode cull_back;
// Low-end runtime fallback for old_growth.gdshader.
// Replaces 7 anisotropic fetches with 1 bilinear bark albedo fetch.

uniform sampler2D bark : source_color, filter_linear_mipmap, repeat_enable;
uniform float moss_height : hint_range(0.0, 4.0) = 1.65;
varying float v_local_y;
varying vec2 v_offset;


void vertex() {
	v_local_y = VERTEX.y;
	v_offset = fract(MODEL_MATRIX[3].xz * vec2(0.113, 0.271));
}


void fragment() {
	vec3 base = texture(bark, UV + v_offset).rgb;
	float moisture = 1.0 - smoothstep(0.0, moss_height + 0.001, v_local_y);
	vec3 wood = base * (1.0 - moisture * 0.35);
	vec3 velvet = vec3(0.045, 0.068, 0.018);
	float moss = clamp(moisture * 0.42, 0.0, 0.55);
	ALBEDO = mix(wood, velvet, moss);
	ROUGHNESS = mix(0.84, 0.95, moss);
	METALLIC = 0.0;
}
