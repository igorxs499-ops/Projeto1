shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D details : hint_normal, filter_linear_mipmap, repeat_disable;
uniform bool relief = true;

void fragment() {
	float material_index = floor(UV2.x * 16.0);
	vec2 tile = vec2(mod(material_index, 4.0), floor(material_index / 4.0));
	vec2 atlas_size = vec2(4.0, 3.0);
	vec2 interior = vec2(488.0/512.0);
	vec2 offset = vec2(12.0/512.0);
	vec2 mapped = (tile + offset + interior * fract(UV)) / atlas_size;
	vec2 dx = dFdx(UV) * interior / atlas_size;
	vec2 dy = dFdy(UV) * interior / atlas_size;
	ALBEDO = textureGrad(atlas, mapped, dx, dy).rgb * COLOR.rgb;
	if (relief) {
		NORMAL_MAP = textureGrad(details, mapped, dx, dy).rgb;
		NORMAL_MAP_DEPTH = 0.57;
	}
	ROUGHNESS = 0.85;
	SPECULAR = 0.23;
}
