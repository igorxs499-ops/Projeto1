shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform bool interpolate_frames = true;
varying float phase;

void vertex() {
	phase = INSTANCE_CUSTOM.x;
	vec3 height = normalize(MODEL_MATRIX[1].xyz);
	vec3 toward = normalize(CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	vec3 right = normalize(cross(height, toward));
	vec3 forward = normalize(cross(right, height));
	mat4 facing = mat4(vec4(right * length(MODEL_MATRIX[0].xyz),0.0),
			vec4(height * length(MODEL_MATRIX[1].xyz),0.0),
			vec4(forward,0.0),MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
}

vec4 frame_at(float frame, vec2 uv) {
	vec2 cell=vec2(mod(frame,6.0),floor(frame/6.0));
	return texture(sheet,(cell+mix(vec2(0.009),vec2(0.991),uv))/vec2(6.0,4.0));
}

void fragment() {
	float f=mod((TIME+phase)*6.0,24.0);
	vec4 s=frame_at(floor(f),UV);
	if(interpolate_frames) {
		vec4 next=frame_at(mod(floor(f)+1.0,24.0),UV);
		s=mix(vec4(s.rgb*s.a,s.a),vec4(next.rgb*next.a,next.a),fract(f));
		s.rgb/=max(s.a,.002);
	}
	ALBEDO=s.rgb;
	ALPHA=s.a;
}
