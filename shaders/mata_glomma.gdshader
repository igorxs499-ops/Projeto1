shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D crown : source_color, repeat_disable, filter_linear_mipmap;
varying float tint;

void vertex() {
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	VERTEX += (right - vec3(1.0, 0.0, 0.0)) * UV2.x;
	tint = UV2.y;
}

void fragment() {
	vec4 leaf = texture(crown, UV);
	ALBEDO = leaf.rgb * tint * mix(0.9, 0.45, UV.y);
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = 0.26;
}
