shader_type spatial;
render_mode cull_back;
// Low-end runtime fallback for terrain_verdant_splat.gdshader.
// Reduces 18 anisotropic texture fetches down to 1-3 bilinear fetches with conditional skips.

uniform sampler2D soil_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stone_albedo : source_color, filter_linear_mipmap, repeat_enable;

uniform float uv_scale_soil : hint_range(0.05, 2.0) = 0.28;
uniform float uv_scale_rock : hint_range(0.05, 2.0) = 0.24;
uniform float uv_scale_road : hint_range(0.05, 2.0) = 0.36;
uniform float wet_level_y = -3.2;

varying vec3 v_world_pos;
varying vec3 v_world_normal;


void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {
	vec4 w = max(COLOR, vec4(0.0001));
	w /= (w.r + w.g + w.b + w.a);

	vec2 ground = v_world_pos.xz;
	// Match original woodland topsoil remap on flat ground without detail_mask fetches.
	float woodland = smoothstep(0.78, 0.97, v_world_normal.y) * smoothstep(wet_level_y, 0.8, v_world_pos.y);
	float topsoil = w.a * woodland * 0.65;
	w.a -= topsoil;
	w.rg += topsoil * vec2(0.42, 0.58);
	w /= max(dot(w, vec4(1.0)), 1e-4);

	float soil_w = w.r + w.g;
	vec3 alb_soil = vec3(0.0);
	if (soil_w > 0.03) {
		vec3 raw_soil = texture(soil_albedo, ground * uv_scale_soil).rgb;
		vec3 turf = vec3(0.075, 0.102, 0.032);
		float moss_mix = clamp(w.g / max(soil_w, 1e-4), 0.0, 1.0) * 0.58;
		alb_soil = mix(raw_soil, turf, moss_mix);
	}

	vec3 alb_road = vec3(0.0);
	if (w.b > 0.03) {
		alb_road = texture(stone_albedo, ground * uv_scale_road).rgb * vec3(0.78, 0.76, 0.70);
	}

	vec3 alb_cliff = vec3(0.0);
	if (w.a > 0.03) {
		// Single dominant-axis fetch replaces 3-tap triplanar sampling.
		vec3 an = abs(v_world_normal);
		vec2 rock_uv = (an.y >= an.x && an.y >= an.z) ? v_world_pos.xz : ((an.x >= an.z) ? v_world_pos.zy : v_world_pos.xy);
		alb_cliff = texture(rock_albedo, rock_uv * uv_scale_rock).rgb;
	}

	vec3 final_alb = alb_soil * soil_w + alb_road * w.b + alb_cliff * w.a;
	float wetness = clamp((wet_level_y - v_world_pos.y) / 2.2, 0.0, 1.0);
	final_alb *= mix(1.0, 0.62, wetness);

	ALBEDO = final_alb;
	ROUGHNESS = mix(0.86, 0.30, wetness * 0.75);
	METALLIC = 0.0;
}
