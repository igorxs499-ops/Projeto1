shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wave : hint_normal, repeat_enable, filter_linear_mipmap;
uniform int level = 1;
uniform bool reflection = true;
varying vec2 water_position;
void vertex() {
	water_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}
void fragment() {
	vec2 p = water_position * vec2(0.10,0.22);
	float t = level == 0 ? 0.0 : TIME * 0.10;
	vec3 n = texture(wave, p + vec2(t, 0.07*t)).rgb;
	if (level == 2) {
		n = mix(n, texture(wave, p.yx*1.6 + vec2(-0.08*t,t*0.48)).rgb, 0.42);
	}
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.42;
	ALBEDO = vec3(0.053,0.123,0.15) * (0.88+n.g*0.24);
	ROUGHNESS = reflection ? 0.29 : 0.90;
	SPECULAR = reflection ? 0.47 : 0.10;
}
