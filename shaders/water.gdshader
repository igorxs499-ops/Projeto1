shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform vec3 tint: source_color=vec3(.16,.31,.29);
varying vec3 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
    VERTEX.y+=.014*sin(world.x*3.+TIME*1.2)*cos(world.z*3.+TIME*.8);
}
void fragment(){
    float wave=sin(world.x*4.6+TIME)*cos(world.z*5.23-TIME*.72);
    NORMAL=normalize(NORMAL+vec3(.065*wave,0.,.035*sin(world.z*14.+TIME)));
    float fres=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
    ALBEDO=tint*(.62+.18*wave)+vec3(.29,.42,.38)*fres;
    ROUGHNESS=.16;
    METALLIC=.35;
    ALPHA=.67+.32*fres;
}
