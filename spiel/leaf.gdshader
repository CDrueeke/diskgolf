shader_type spatial;
render_mode cull_disabled;
// Laub, Nadeln und Pflanzen. ballig=1: Kronennormale vom Netz, 0: Normale des Blatts.
uniform sampler2D t : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D tn : repeat_disable, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec3 tint : source_color = vec3(1.0);
uniform float back = 0.6;
uniform float tiefe = 0.8;
uniform float ao_farbe = 1.0;
uniform float felder = 1.0; // Grasbueschel: Anzahl der Bilder nebeneinander
uniform float wind = 0.0;
global uniform float wind_staerke;
global uniform vec2 wind_richtung;
varying flat vec4 ic; varying vec3 n0;
void vertex(){ ic=INSTANCE_CUSTOM; n0=(MODELVIEW_MATRIX*vec4(NORMAL,0.)).xyz; if(felder>1.) UV.x=(UV.x*.98+.01+floor(ic.w*felder*.999))/felder;
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float boe=.65+.35*sin(TIME*.55-dot(w.xz,wind_richtung)*.09); float s=wind*wind_staerke*boe*(.8+sin(TIME*1.3+w.x*.35+w.z*.2)+.5*sin(TIME*3.1+w.x*1.7+w.y)); vec2 ri=(transpose(mat3(MODEL_MATRIX))*vec3(wind_richtung.x,0.,wind_richtung.y)).xz; VERTEX.xz+=normalize(ri+1e-5)*s*(felder>1.?(1.-UV.y):clamp(VERTEX.y*.1,0.,1.)); }
void fragment(){
 vec4 c=texture(t,UV); vec2 sz=vec2(textureSize(t,0)); vec2 dx=dFdx(UV*sz),dy=dFdy(UV*sz); float mip=max(0.,.5*log2(max(dot(dx,dx),dot(dy,dy))));
 ALPHA=clamp(c.a*(1.+mip*.2),0.,1.); ALPHA_SCISSOR_THRESHOLD=.4; ALPHA_ANTIALIASING_EDGE=.3; ALPHA_TEXTURE_COORDINATE=UV*sz;
 float ao=mix(1.,clamp(COLOR.r,0.,1.),ao_farbe);
 vec3 a=c.rgb*tint*mix(vec3(.82,.9,.82),vec3(1.16,1.06,.9),ic.x)*mix(.42,1.,ao);
 // Tangentenraum aus den Ableitungen, die Astkarten bringen keine Tangenten mit
 vec3 px=dFdx(VERTEX),py=dFdy(VERTEX); vec2 ux=dFdx(UV),uy=dFdy(UV); float de=ux.x*uy.y-ux.y*uy.x; vec3 T=(px*uy.y-py*ux.y)*sign(de),B=(py*ux.x-px*uy.x)*sign(de);
 T/=max(length(T),1e-6); B/=max(length(B),1e-6); vec2 nm=texture(tn,UV).xy*2.-1.; float nah=clamp(1.-mip*.3,0.,1.);
 vec3 N=normalize(n0)*(ao_farbe<.5&&!FRONT_FACING?-1.:1.);
 ALBEDO=a; ROUGHNESS=.68; SPECULAR=.16; NORMAL=normalize(N+(T*nm.x-B*nm.y)*tiefe*nah); BACKLIGHT=a*back; AO=ao; AO_LIGHT_AFFECT=.5;
}
