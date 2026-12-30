shader_type spatial;
uniform sampler2D n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 deep : source_color = vec3(0.02,0.05,0.05);
global uniform float wind_staerke;
global uniform vec2 wind_richtung;
uniform float rough=.04; uniform float amp=.22;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
 vec3 a=texture(n,w.xz*.05-wind_richtung*TIME*.012).rgb*.5+texture(n,w.zx*.13+.3+wind_richtung.yx*TIME*-.021).rgb*.35+texture(n,w.xz*.012).rgb*.15;
 ALBEDO=deep; float f=smoothstep(8.,70.,length(VERTEX)); ROUGHNESS=mix(rough,.16,f); SPECULAR=.6; METALLIC=0.; NORMAL_MAP=a; NORMAL_MAP_DEPTH=amp*(1.-.75*f)*(.6+.4*wind_staerke);
}
