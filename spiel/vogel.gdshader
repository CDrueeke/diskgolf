shader_type spatial;
render_mode cull_disabled;
uniform float schlag=6.; uniform float spann=.3; uniform float segelt=0.; uniform float phase=0.;
void vertex(){ float t=TIME*schlag+phase; float an=mix(1.,smoothstep(.75,1.,sin(TIME*.31+phase)),segelt);
 float a=COLOR.r; VERTEX.y+=spann*(a*sin(t*6.283*.5)*.6*an+a*a*(.16+.2*(1.-an))); }
void fragment(){ ALBEDO=mix(vec3(.05,.045,.04),vec3(.11,.1,.09),COLOR.r); ROUGHNESS=.9; SPECULAR=.1; }
