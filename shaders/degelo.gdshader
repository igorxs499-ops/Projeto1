shader_type spatial;
render_mode cull_disabled;
uniform sampler2D dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D snow : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grit : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool cliff=false;
varying vec3 pos;
varying vec3 face;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv=pos.xz;
	vec2 wall=vec2(pos.x+pos.z*.57,pos.y+pos.z*.23);
	float large=texture(stone,uv*.032).r;
	vec3 rock=texture(stone,mix(wall,uv,smoothstep(.3,.82,face.y))*.155).rgb;
	vec3 road=texture(dirt,uv*.286).rgb;
	vec3 frost=texture(snow,uv*.195).rgb;
	float path=abs(pos.x-sin(pos.z*.32)*.65);
	float drift=smoothstep(1.6,4.5,path+large*3.5+road.r*2.0-.6);
	float cover=cliff?smoothstep(.42,.86,face.y+large*.46+rock.r*.32-.13+pos.y*.002):drift;
	vec3 soil=cliff?rock*vec3(.64,.72,.83):road*vec3(.67,.64,.63);
	ALBEDO=mix(soil,frost*vec3(.87,.94,1.0),cover)*(.75+large*.85);
	ROUGHNESS=cliff?.84:mix(.49,.87,cover);
	if (!cliff){
		NORMAL_MAP=texture(grit,uv*.286).rgb;
		NORMAL_MAP_DEPTH=mix(1.0,.21,cover);
	}
}
