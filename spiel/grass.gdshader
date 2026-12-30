shader_type spatial;
render_mode cull_disabled;
uniform vec3 base : source_color = vec3(0.10,0.15,0.04);
uniform vec3 tip : source_color = vec3(0.34,0.47,0.15);
uniform vec3 dryc : source_color = vec3(0.66,0.58,0.32);
uniform float biegung = 0.03;
uniform float ao_unten = 0.35;
global uniform float wind_staerke;
global uniform vec2 wind_richtung;
varying float h_v; varying vec4 ic_v; varying vec3 up;
void vertex(){ h_v=UV.y; ic_v=INSTANCE_CUSTOM;
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=sin(w.x*.7+w.z*.4)*.10*h_v*h_v*ic_v.y; float boe=.5+.5*sin(TIME*1.1-dot(w.xz,wind_richtung)*.45); vec2 ri=(transpose(mat3(MODEL_MATRIX))*vec3(wind_richtung.x,0.,wind_richtung.y)).xz; VERTEX.xz+=normalize(ri+1e-5)*h_v*h_v*wind_staerke*biegung*(.4+boe+.3*sin(TIME*4.+w.x*3.+w.z*2.));  up=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz; }
void fragment(){
 float h=clamp(h_v,0.,1.); vec4 ic=clamp(ic_v,0.,1.);
 vec3 c=mix(base,mix(tip,dryc,ic.x),h)*(.75+.5*ic.z);
 ALBEDO=c; ROUGHNESS=.95; SPECULAR=.08; NORMAL=normalize(mix(NORMAL,up,.75));
 BACKLIGHT=c*.55; AO=mix(ao_unten,1.,h); AO_LIGHT_AFFECT=.6;
}
