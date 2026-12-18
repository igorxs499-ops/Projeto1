shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D veins : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D rough_map : repeat_disable, filter_linear_mipmap;
uniform sampler2D pressure_map : repeat_disable, filter_linear;
uniform vec2 pressure_origin;
uniform vec2 pressure_extent;
uniform vec2 walker = vec2(200.0);
uniform bool grass = true;
varying float pressed;
varying float tint;

void vertex() {
	vec2 root = MODEL_MATRIX[3].xz;
	vec2 p = (root - pressure_origin) / pressure_extent;
	float used = 0.0;
	if (grass && all(greaterThan(p, vec2(0.0))) && all(lessThan(p, vec2(1.0)))) {
		used = textureLod(pressure_map, p, 0.0).g;
	}
	vec2 delta = root - walker;
	float shock = 1.0 - smoothstep(0.10, 0.62, length(delta));
	float pos = root.x * 0.23 + root.y * 0.31;
	float breeze = sin(TIME * 2.15 + pos) * 0.59 + sin(TIME * 3.8 - pos * 2.1) * 0.20;
	float h = max(VERTEX.y, 0.0);
	VERTEX.x += breeze * h * h * (grass ? 0.43 : 0.12);
	VERTEX.z += breeze * h * h * 0.09;
	if (grass) {
		float bend = max(used, shock * 0.76);
		vec2 away = transpose(mat2(MODEL_MATRIX[0].xz, MODEL_MATRIX[2].xz)) * normalize(delta + vec2(0.001));
		VERTEX.xz += away * h * bend * 0.46;
		VERTEX.y -= h * bend * 0.72;
	}
	pressed = used;
	tint = fract(sin(root.x * 19.732 + root.y * 42.63) * 4378.4);
}
void fragment() {
	vec3 leaf = texture(veins, UV).rgb;
	ALBEDO = leaf * mix(vec3(0.77,0.86,0.74),vec3(1.07,1.02,0.84),tint) * (1.0 - pressed * 0.28);
	ROUGHNESS = texture(rough_map, UV).r;
	BACKLIGHT = leaf * (grass ? 0.17 : 0.09);
	SPECULAR = 0.22;
}
