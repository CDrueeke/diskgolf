shader_type spatial;
// Boden aus gescannten Flaechen. COLOR: r gemaeht, g Waldboden, b Kies.
uniform sampler2D g : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D a_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D a_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D b_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D b_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D w_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D w_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D v_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D v_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D k_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D k_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D f_d : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 gruen : source_color = vec3(0.17,0.32,0.08);
uniform vec3 trocken : source_color = vec3(0.45,0.42,0.2);
varying vec3 wp; varying vec4 m;
void vertex(){ wp=VERTEX; m=COLOR; }
void fragment(){
 // Zwei verdrehte Massstaebe je Flaeche, damit sich kein Muster wiederholt
 vec2 p=wp.xz*.5, q=mat2(vec2(.83,.56),vec2(-.56,.83))*wp.xz*.19+.37;
 vec3 r=texture(g,wp.xz*.013).rgb, b=texture(g,wp.xz*.11).rgb; float wahl=smoothstep(.42,.58,b.r*.6+r.g*.4);
 vec3 ga=mix(texture(a_d,p).rgb,texture(a_d,q*1.7).rgb,wahl), gb=texture(b_d,p*.9+.2).rgb;
 float fern=smoothstep(15.,70.,-VERTEX.z); ga=mix(ga,texture(a_d,q).rgb,fern*.6);
 vec3 scan=mix(ga,gb*1.7,smoothstep(.5,.66,r.g*.5+b.g*.5)*.55*(1.-m.r)); float hell=dot(scan,vec3(.3,.5,.2));
 float streifen=smoothstep(-.15,.15,sin((wp.x+wp.z*.25)*1.6))*.13*m.r;
 vec3 ton=mix(gruen,trocken,clamp((r.r-.42)*1.5+(b.g-.5)*.8,0.,.7));
 vec3 c=mix(scan*vec3(.66,.95,.48),ton*hell*3.1,.62)*(.93+streifen);
 vec3 n=mix(texture(a_n,p).rgb,texture(a_n,q*1.7).rgb,wahl);
 float w=clamp(m.g*1.5+(b.g-.5)*1.6+(hell-.25)*.8-.25,0.,1.);
 if(w>.01){ float x=smoothstep(.4,.6,r.b*.3+b.r*.7); vec3 wc=mix(texture(w_d,p*1.0).rgb*.62,texture(v_d,p*1.25).rgb*1.1,x); vec3 wn=mix(texture(w_n,p).rgb,texture(v_n,p*1.25).rgb,x); c=mix(c,wc,w); n=mix(n,wn,w); }
 float ki=smoothstep(.35,.65,m.b+(b.g-.5)*.4+(hell-.25)*.6);
 if(ki>.01){ c=mix(c,texture(k_d,p*1.4).rgb*.95,ki); n=mix(n,texture(k_n,p*1.4).rgb,ki); }
 vec3 nw=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); float f=smoothstep(.36,.5,(1.-nw.y)+(b.g-.5)*.25);
 c=mix(c,texture(f_d,wp.xz*.3+wp.y*.2).rgb*.8,f);
 ALBEDO=c; ROUGHNESS=.93; SPECULAR=.2; NORMAL_MAP=n; NORMAL_MAP_DEPTH=1.1;
}
