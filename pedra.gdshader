shader_type spatial;

varying vec2 position_xz;
void vertex() {
    position_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
float hash(vec2 v) {
    vec3 p = fract(vec3(v.xyx) * .1031);
    p += dot(p, p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float n(vec2 v) {
    vec2 i=floor(v);
    vec2 f=fract(v);
    f=f*f*(3.0-2.0*f);
    return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),f.x),mix(hash(i+vec2(0.0,1.0)),hash(i+1.0),f.x),f.y);
}
void fragment() {
    vec2 uv=position_xz;
    float color=n(uv*.4)*.52+n(uv*2.8)*.34+n(uv*31.0)*.14;
    float broken=n(uv*.83+n(uv*5.0)*.31);
    float crack=smoothstep(.035, .051, abs(broken-.49));
    ALBEDO=mix(vec3(.024,.039,.035),vec3(.080,.087,.067),color)*mix(.57,1.0,crack);
    ROUGHNESS=.67+n(uv*11.0)*.21;
    SPECULAR=.28;
}
