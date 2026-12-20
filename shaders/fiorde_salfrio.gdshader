shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx;

uniform sampler2D wave : repeat_enable, filter_linear_mipmap;
uniform int level = 1;
uniform bool reflection = true;
varying vec2 world_xz;
varying vec2 flow;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	flow = UV2;
	// UV contém profundidade e distância até terra firme, ambas em metros.
	if (level >= 2) {
		float swell = sin(dot(world_xz, vec2(0.49, 0.25)) + TIME * 1.38);
		swell += 0.57 * sin(dot(world_xz, vec2(-0.23, 0.63)) - TIME * 1.72);
		VERTEX.y += swell * 0.032 * smoothstep(0.1, 2.0, UV.x);
	}
}

void fragment() {
	float depth = max(0.0, UV.x);
	float bank = max(0.0, UV.y);
	float offshore = smoothstep(0.0, 6.0, depth);
	float time = level == 0 ? 0.0 : TIME;
	// Duas fases de advecção evitam esticar a textura nas curvas.
	vec2 drift = flow * mix(0.27, 0.94, offshore);
	float phase = fract(time * 0.19);
	float other = fract(phase + 0.5);
	vec2 p = world_xz * 0.077;
	vec3 ripples = texture(wave, p - phase * drift * 0.48).rgb;
	if (level > 0) {
		vec3 next = texture(wave, p - other * drift * 0.48 + vec2(0.27, 0.51)).rgb;
		ripples = mix(next, ripples, 1.0 - abs(phase * 2.0 - 1.0));
	}
	// Vento em escala maior quebra a repetição das marolas entre faixas de corrente.
	vec3 wind_field = texture(wave, world_xz * 0.006 + vec2(time * 0.005, 0.0)).rgb;
	float wind_band = wind_field.b;
	vec2 slope = (ripples.rg - 0.5) * vec2(0.36, 0.29);
	if (level >= 2) {
		vec2 wind = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * world_xz;
		vec3 capillary = texture(wave, wind * 0.264 + vec2(time * 0.13, time * 0.024)).rgb;
		slope += (capillary.rg - 0.5) * vec2(0.18, 0.13);
	}
	float distance_fade = 1.0 - 0.47 * smoothstep(25.0, 145.0, -VERTEX.z);
	slope *= (0.69 + 0.68 * wind_band) * distance_fade * mix(0.56, 1.0, smoothstep(0.0, 2.6, bank));
	slope += (wind_field.rg - 0.5) * vec2(0.143, 0.114);
	vec3 normal = normalize(vec3(slope.x, 1.0, slope.y));
	NORMAL = mat3(VIEW_MATRIX) * normal;
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float grazing = pow(1.0 - facing, 4.0);
	vec3 sediment = vec3(0.123, 0.119, 0.077);
	vec3 shallows = vec3(0.041, 0.087, 0.075);
	vec3 deep = vec3(0.012, 0.044, 0.048);
	vec3 base = mix(mix(sediment, shallows, smoothstep(0.0, 0.86, depth)), deep, offshore);
	float wash = 1.0 - smoothstep(0.03, 0.25, depth + 0.14 * (ripples.b - 0.5));
	float foam = wash * smoothstep(0.57, 0.84, ripples.b);
	base *= (0.91 + 0.18 * ripples.b) * mix(0.72, 1.0, smoothstep(0.0, 10.0, bank));
	ALBEDO = mix(base, vec3(0.44, 0.48, 0.43), foam * 0.68);
	ROUGHNESS = reflection ? mix(0.205, 0.082, offshore) + 0.065 * ripples.b : 0.83;
	// A silhueta das margens escurece os reflexos rasantes.
	vec3 reflected = reflect(mat3(INV_VIEW_MATRIX) * (-VIEW), normal);
	float across = abs(dot(reflected.xz, vec2(-flow.y, flow.x)));
	float bank_angle = across * 14.0 / (bank + 40.0);
	float sky = smoothstep(bank_angle - 0.055, bank_angle + 0.045, reflected.y);
	SPECULAR = reflection ? mix(0.13, 0.38, sky) : 0.06;
	ROUGHNESS += (1.0 - sky) * 0.21;
	// Componente difusa da luz do céu encoberto, reduzida à sombra das margens.
	EMISSION = vec3(0.16, 0.21, 0.24) * grazing * (reflection ? 0.29 + sky * 0.65 : 0.23)
		* smoothstep(0.0, 4.0, bank);
}
