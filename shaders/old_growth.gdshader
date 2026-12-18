shader_type spatial;

uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm : filter_linear_mipmap_anisotropic, repeat_enable;
// Linear RG tangent normal, B ridge height, A isotropic lichen mask.
uniform sampler2D fissures : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float moss_height : hint_range(0.0, 4.0) = 1.65;
varying vec3 local;

void vertex() {
	local = VERTEX;

}

void fragment() {
	vec2 offset = fract(MODEL_MATRIX[3].xz * vec2(0.113, 0.271));
	vec2 uv = UV + offset;
	vec4 ridge = texture(fissures, uv * vec2(2.0, 1.0));
	vec4 fine = texture(fissures, uv * 4.0);
	vec3 base = texture(bark, uv).rgb;
	vec2 grain_xy = texture(grain, uv).rg - 0.5;
	vec2 surface = texture(orm, uv).rg;
	float patchiness = texture(fissures, uv * 0.5 + ridge.a * 0.09).a;
	float moisture = 1.0 - smoothstep(0.0, moss_height + 0.001, local.y);
	float moss = smoothstep(0.64, 0.84, patchiness + moisture * 0.32 + (fine.a - 0.5) * 0.5);
	float ridge_light = smoothstep(0.12, 0.78, ridge.b);
	vec3 wood = base * mix(vec3(0.24, 0.22, 0.2), vec3(1.55, 1.68, 1.78), ridge_light);
	wood *= (0.67 + fine.b * 0.59) * (1.0 - moisture * 0.38);
	vec3 velvet = mix(vec3(0.018, 0.029, 0.008), vec3(0.079, 0.113, 0.028), fine.a);
	ALBEDO = mix(wood, velvet, moss);
	NORMAL_MAP = vec3(0.5 + (ridge.rg - 0.5) * (1.0 - moss * 0.6) + (fine.rg - 0.5) * 0.38 + grain_xy * 0.45, 1.0);
	AO = surface.r * mix(0.42, 1.0, ridge_light) * smoothstep(-0.5, 0.45, local.y);
	AO_LIGHT_AFFECT = 0.32;
	ROUGHNESS = mix(clamp(surface.g + 0.15 - ridge.b * 0.25 - moisture * 0.13, 0.48, 0.97), 0.95, moss);
}
