shader_type spatial;
render_mode cull_back, ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://shaders/serra_glomma.gdshaderinc"

uniform sampler2D wave : repeat_enable, filter_linear_mipmap;
uniform sampler2D panorama : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D bed : source_color, repeat_enable, filter_linear_mipmap;
uniform mat3 sky_orientation;
uniform int level = 1;
uniform bool reflection = true;

varying vec2 world_xz;
varying vec2 flow;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	flow = UV2;
}

void fragment() {
	// UV.x guarda a profundidade e UV.y a distância até a margem, em metros.
	float depth = max(UV.x, 0.0);
	float bank = max(UV.y, 0.0);
	float time = level > 0 ? TIME : 0.0;
	float current = mix(0.22, 0.83, smoothstep(0.2, 6.0, depth));
	vec2 water_xz = world_xz - flow * (time * current);
	vec2 swell = texture(wave, water_xz * 0.049 - vec2(0.011, 0.014) * time).rg - 0.5;
	vec2 slope = swell * 0.30;
	if (level > 0) {
		mat2 rotation = mat2(vec2(0.819, 0.574), vec2(-0.574, 0.819));
		vec2 ripple = texture(wave, rotation * water_xz * 0.116 + vec2(0.013, -0.038) * time).ba - 0.5;
		slope += transpose(rotation) * ripple * 0.22;
		if (level == 2) {
			vec2 wavelet = texture(wave, world_xz * 0.237 - vec2(0.053, 0.024) * time).ba - 0.5;
			slope += wavelet * 0.13;
		}
	}
	slope *= mix(0.66, 1.0, smoothstep(0.0, 2.4, depth));
	vec3 normal = normalize(vec3(slope.x, 1.0, slope.y));
	NORMAL = mat3(VIEW_MATRIX) * normal;
	vec3 view = mat3(INV_VIEW_MATRIX) * VIEW;

	// Extinção por canal no volume. O padrão das ondas nunca modula a cor difusa.
	vec3 deep = vec3(0.016, 0.047, 0.041);
	vec3 bottom = vec3(0.17, 0.145, 0.103);
	if (depth < 2.2 && level > 0) {
		vec2 bed_uv = (world_xz + slope * min(depth, 1.3) * 0.65) * 0.65;
		bottom *= mix(0.58, 1.10, texture(bed, bed_uv).r);
	}
	vec3 loss = exp2(-vec3(3.7, 2.15, 1.61) * depth);
	vec3 body = mix(deep, bottom, loss);
	float fresnel = 0.0204 + 0.9796 * pow(1.0 - clamp(dot(normal, view), 0.0, 1.0), 5.0);
	float reflected_weight = reflection ? fresnel : fresnel * 0.25;
	vec3 reflected_light = vec3(0.21, 0.29, 0.34);
	if (reflection) {
		vec3 ray = reflect(-view, normal);
		vec3 sky_ray = sky_orientation * ray;
		vec2 uv = vec2(atan(sky_ray.x, -sky_ray.z) / TAU + 1.0,
				acos(clamp(sky_ray.y, 0.0, 1.0)) / PI);
		uv.x = fract(uv.x);
		vec3 hdr = textureLod(panorama, glomma_panorama_uv(uv), 2.4).rgb;
		// Aproxima a oclusão das margens em reflexos rasantes, preservando o céu aberto.
		float cross_stream = abs(dot(ray.xz, vec2(-flow.y, flow.x)));
		float bank_angle = cross_stream * 12.0 / (bank + 25.0);
		float open_sky = smoothstep(-0.06, 0.10, ray.y - bank_angle);
		vec3 sky = glomma_sky_color(hdr, ray.y);
		reflected_light = mix(vec3(0.024, 0.046, 0.039), sky, 0.18 + 0.82 * open_sky);
	}

	// A parcela difusa recebe as sombras do cais. A radiância refletida usa Fresnel.
	ALBEDO = body * (1.0 - reflected_weight) * 0.38;
	EMISSION = body * (1.0 - reflected_weight) * 0.66 + reflected_light * reflected_weight;
	ROUGHNESS = reflection ? 0.11 : 0.72;
	SPECULAR = reflection ? 0.29 : 0.04;
}
