vec2 glomma_panorama_uv(vec2 uv) {
	// Comprime as árvores do primeiro plano para manter as cristas distantes.
	float trees = 1.0 - smoothstep(0.11, 0.25, abs(uv.x - 0.315));
	float elevation = max(0.0, 1.0 - uv.y * 2.0);
	float scale = 1.5 + 3.6 * trees;
	uv.y = 0.5 - 0.5 * elevation * scale / (1.0 + (scale - 1.0) * elevation);
	return uv;
}

vec3 glomma_sky_color(vec3 panorama_color, float height) {
	vec3 sky_light = panorama_color / (1.0 + panorama_color * 0.14);
	vec3 horizon = vec3(0.25, 0.31, 0.35);
	float air = 0.028 + 0.972 * smoothstep(0.0, 0.43, height);
	return mix(horizon, sky_light * vec3(1.22, 1.17, 1.13), air);
}
