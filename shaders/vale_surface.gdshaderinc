// Project the OpenGL tangent slopes into the same world axes as each UV projection.
// Blending the RGB normals themselves would rotate the relief across UV islands.
vec3 tri_slope(sampler2D tex, vec3 p, vec3 weights) {
	vec2 x = texture(tex, p.zy).rg * 2.0 - 1.0;
	vec2 y = texture(tex, p.xz).rg * 2.0 - 1.0;
	vec2 z = texture(tex, p.xy).rg * 2.0 - 1.0;
	return vec3(0.0, -x.y, x.x) * weights.x
		+ vec3(y.x, 0.0, -y.y) * weights.y
		+ vec3(z.x, -z.y, 0.0) * weights.z;
}

vec4 tri_sample(sampler2D tex, vec3 p, vec3 weights) {
	return texture(tex, p.zy) * weights.x + texture(tex, p.xz) * weights.y + texture(tex, p.xy) * weights.z;
}

vec3 relief(vec3 geometric, vec3 slope, float depth) {
	vec3 tangent_slope = slope - geometric * dot(geometric, slope);
	return normalize(geometric + tangent_slope * depth);
}
