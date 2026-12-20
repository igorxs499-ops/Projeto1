shader_type sky;

uniform sampler2D panorama : source_color, filter_linear, repeat_enable;

void sky() {
	float height = max(EYEDIR.y, 0.0);
	vec2 uv = SKY_COORDS;
	// Mantém a copa em primeiro plano da captura abaixo das cristas distantes.
	float trees = 1.0 - smoothstep(0.11, 0.25, abs(uv.x - 0.315));
	float elevation = max(0.0, 1.0 - uv.y * 2.0);
	float scale = 1.5 + 3.6 * trees;
	uv.y = 0.5 - 0.5 * elevation * scale / (1.0 + (scale - 1.0) * elevation);
	vec3 sky_light = texture(panorama, uv).rgb;
	// O sol direto é calculado pela luz da cena. Evita realce duplicado no mapa de ambiente.
	sky_light = sky_light / (1.0 + sky_light * 0.14);
	vec3 horizon = vec3(0.25, 0.31, 0.35);
	float air = 0.028 + 0.972 * smoothstep(0.0, 0.43, height);
	COLOR = mix(horizon, sky_light * vec3(1.22, 1.17, 1.13), air);
}
