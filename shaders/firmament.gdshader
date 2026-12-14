shader_type sky;
uniform vec3 horizon : source_color = vec3(0.6,0.55,0.46);
uniform vec3 zenith : source_color = vec3(0.12,0.22,0.30);
uniform vec3 glow : source_color = vec3(1.0,0.65,0.32);
uniform float daylight=1.0;
float hash(vec2 p){
    vec3 p3 = fract(vec3(p.xyx)*.1031);
    p3 += dot(p3,p3.yzx+33.33);
    return fract((p3.x + p3.y)*p3.z);
}
float fog(vec2 p){
    vec2 i=floor(p);
    vec2 f=fract(p);
    f=f*f*(3.0-2.0*f);
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);
}
void sky(){
    vec3 d=EYEDIR;
    float h=max(0.0,d.y);
    vec2 uv=d.xz/(h+.16)*1.25+vec2(TIME*.006,0.0);
    float cloud=fog(uv)*.5+fog(uv*2.2)*.25+fog(uv*4.8)*.14+fog(uv*10.)*.075+fog(uv*26.)*.035;
    vec3 base=mix(horizon,zenith,smoothstep(0.,.68,h));
    vec3 sun=normalize(vec3(-.345,.36,-1.0));
    float dist=length(d-sun);
    float rim=abs(dist-.103);
    base+=glow*(.24*exp(-dist*3.8)+.35*exp(-rim*13.));
    base=mix(base,zenith*.36,smoothstep(.44,.83,cloud)*.8);
    base=mix(base,vec3(.032,.025,.06),1.-smoothstep(.098,.104,dist));
    base+=glow*(2.1*exp(-rim*280.)+.38*exp(-rim*44.))*(1.-.63*cloud);
    COLOR=base*daylight;
}
