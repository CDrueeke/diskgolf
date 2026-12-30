shader_type spatial;
uniform sampler2D g : repeat_enable, filter_linear_mipmap;
uniform sampler2D rk : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float snow=210.;
uniform vec3 wood : source_color = vec3(.10,.15,.08);
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 nw=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
 float s=texture(g,p.xz*.004).g, f=texture(g,p.xz*.02).b; vec2 u=abs(nw.x)>abs(nw.z)?p.zy:p.xy; u=mix(u,p.xz,smoothstep(.75,.85,nw.y));
 vec3 r=texture(rk,u*.0065).rgb*.6+texture(rk,u*.0017+.3).rgb*.5;
 vec3 c=mix(wood*(.45+f*1.0),r*.85,smoothstep(100.,170.,p.y+(s-.5)*90.));
 float sn=smoothstep(-15.,15.,p.y-snow+(s-.5)*110.)*smoothstep(.45,.62,nw.y+(f-.5)*.1+(dot(r,vec3(.33))-.3)*.5);
 ALBEDO=mix(c,vec3(.86,.89,.93),sn); ROUGHNESS=.92; SPECULAR=.15; NORMAL_MAP=mix(texture(rn,u*.0065).rgb,vec3(.5,.5,1.),sn*.7); NORMAL_MAP_DEPTH=1.4;
}
