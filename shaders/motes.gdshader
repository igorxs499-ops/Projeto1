shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec4 tint:source_color=vec4(1.,.7,.28,.92);
void vertex(){
    MODELVIEW_MATRIX=VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
    float a=1.-smoothstep(.0,.5,length(UV-.5));
    ALBEDO=tint.rgb;
    ALPHA=tint.a*a;
}
