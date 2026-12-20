shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D turf : source_color, repeat_enable, filter_linear_mipmap;
varying float elevation;
varying float slope;

void vertex() {
	elevation = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	slope = NORMAL.y;
}

void fragment() {
	vec3 stone = texture(rock, UV).rgb;
	vec3 pasture = texture(turf, UV * 0.48).rgb;
	float meadow = smoothstep(0.58, 0.90, slope) * smoothstep(0.38, 2.4, elevation + pasture.g);
	vec3 base = mix(stone * vec3(0.64, 0.66, 0.67), pasture * vec3(0.38, 0.49, 0.34), meadow);
	float snow = smoothstep(48.0, 74.0, elevation + stone.r * 6.0) * smoothstep(0.6, 1.0, slope);
	ALBEDO = mix(base * mix(0.46, 1.0, smoothstep(0.25, 1.1, elevation)), vec3(0.73, 0.77, 0.8), snow);
	ROUGHNESS = 0.94;
}
