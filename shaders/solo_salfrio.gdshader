shader_type spatial;
render_mode cull_back, diffuse_burley;

uniform sampler2D turf : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D clay : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D turf_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D clay_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D pressure_map : repeat_disable, filter_linear;
uniform vec2 pressure_origin;
uniform vec2 pressure_extent;
uniform bool deform = false;
varying vec2 pressure_uv;

void vertex() {
	vec2 world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	pressure_uv = (world_xz - pressure_origin) / pressure_extent;
	if (deform && all(greaterThan(pressure_uv, vec2(0.0))) && all(lessThan(pressure_uv, vec2(1.0)))) {
		VERTEX.y -= textureLod(pressure_map, pressure_uv, 0.0).g * 0.072;
	}
}
void fragment() {
	vec2 pressure = vec2(0.0);
	if (all(greaterThan(pressure_uv, vec2(0.0))) && all(lessThan(pressure_uv, vec2(1.0)))) {
		pressure = texture(pressure_map, pressure_uv).rg;
	}
	float wear = clamp(COLOR.r, 0.0, 1.0);
	float track = max(wear, pressure.r * 0.76);
	vec3 meadow = texture(turf, UV).rgb * vec3(0.63, 0.77, 0.57);
	vec3 soil = texture(clay, UV).rgb * vec3(0.69, 0.63, 0.55);
	float broad = texture(turf, UV * 0.14).g;
	ALBEDO = mix(meadow, soil, track) * mix(0.86,1.08,broad) * (1.0 - pressure.r * 0.52 - pressure.g * 0.14);
	NORMAL_MAP = mix(texture(turf_normal, UV).rgb, texture(clay_normal, UV).rgb, track);
	NORMAL_MAP_DEPTH = 0.64 + pressure.r * 0.13;
	ROUGHNESS = 0.90 - pressure.r * 0.22;
	SPECULAR = 0.25 + pressure.r * 0.14;
}
