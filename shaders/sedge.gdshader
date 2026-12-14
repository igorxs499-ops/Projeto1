shader_type spatial;
render_mode cull_disabled;
uniform vec3 hue:source_color=vec3(.45,.45,.27);
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.x+=sin(p.x+TIME*1.81+p.z*.24)*VERTEX.y*.27;
    COLOR.rgb=hue*(.47+VERTEX.y*1.2);
}
void fragment(){ALBEDO=COLOR.rgb; ROUGHNESS=.94;}
