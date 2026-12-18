shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wave : hint_normal, repeat_enable, filter_linear_mipmap;
uniform int level=1;
uniform bool reflection=true;
void fragment(){
	vec2 p=UV*vec2(8.,2.);
	float t=level==0?0.:TIME*.12;
	vec3 n=texture(wave,p+vec2(t,.06*t)).rgb;
	if(level==2){n=mix(n,texture(wave,p.yx*1.4+vec2(-.05*t,t*.43)).rgb,.46);}
	NORMAL_MAP=n;
	NORMAL_MAP_DEPTH=.51;
	ALBEDO=mix(vec3(.018,.071,.087),vec3(.18,.32,.37),smoothstep(.27,.46,abs(UV.y-.5)+n.g*.07));
	ROUGHNESS=reflection?.16:.93;
	SPECULAR=reflection?.71:0.;
}
