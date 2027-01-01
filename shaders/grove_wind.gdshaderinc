// A slow gust front travels from the canopy through the ground cover.
float grove_gust(vec3 p, float time) {
	float front = sin(time * 0.62 - dot(p.xz, vec2(0.12, 0.075)) - p.y * 0.11);
	return 0.52 + 1.24 * smoothstep(-0.4, 0.93, front);
}
