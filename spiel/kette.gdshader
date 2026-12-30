shader_type spatial;
render_mode world_vertex_coords;
// Ausschlag der Ketten nach einem Treffer: Richtung und Staerke in Metern.
uniform vec3 stoss = vec3(0.0);
uniform float zeit = 0.0;
void vertex(){
 float ph=dot(NODE_POSITION_WORLD-VERTEX,vec3(31.,0.,47.));
 VERTEX.xyz+=stoss*sin(zeit*21.+ph*.35)+vec3(sin(ph),0.,cos(ph))*length(stoss)*.35*sin(zeit*33.+ph);
}
void fragment(){ ALBEDO=vec3(.72,.73,.74); METALLIC=1.; ROUGHNESS=.28; }
