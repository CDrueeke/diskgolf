class_name Leben extends Node3D
## Bewegung im Hintergrund: kreisende Greifvoegel, ein Schwarm ueber dem See und ab und zu ein Flugzeug.
var voegel := []; var flieger := Node3D.new(); var streifen:ShaderMaterial; var zeit := 0.0; var flug_ab := 12.0; var rn := RandomNumberGenerator.new()
const FLUGZEIT := 75.0
var pause_ := [60.0,180.0]; var fliegt := true
## voegel: 0 keine, 1 nur Greifvoegel, 2 alle. flugzeuge: 0 keine, 1 selten, 2 haeufig.
func stelle(v:int,f:int)->void:
 for i in voegel.size(): voegel[i][0].visible=i<[0,3,99][v]
 var neu:Array=[60.0,180.0] if f<2 else [5.0,30.0]; if neu!=pause_ and not flieger.visible: flug_ab=zeit+5
 pause_=neu; fliegt=f>0; if not fliegt: flieger.visible=false
func _init()->void:
 rn.seed=9
 for i in 3: _vogel(1.25,Vector3([-30,45,-10][i],[42,55,70][i],[-95,-60,-170][i]),[16.0,22.0,30.0][i],9.0,1.2,i*2.1,true)
 for i in 11: _vogel(.42,Vector3(-44+rn.randf_range(-5,5),9+rn.randf_range(-2.0,2.5),-74+rn.randf_range(-5,5)),27.0,8.5,8.0+rn.randf(),rn.randf_range(0,.55),false)
 # Verkehrsflugzeug in Reiseflughoehe, massstaeblich verkleinert und naeher gerueckt
 var m := StandardMaterial3D.new(); m.albedo_color=Color(.85,.87,.9); m.roughness=.35; m.disable_fog=true
 var rumpf := CapsuleMesh.new(); rumpf.radius=1.1; rumpf.height=22; _teil(rumpf,m,Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3.ZERO))
 for q in [[Vector3(22,.25,3.2),Vector3(0,-.3,0)],[Vector3(8,.2,1.8),Vector3(0,.5,9.6)],[Vector3(.25,4,2.4),Vector3(0,2.4,9.4)]]: var b := BoxMesh.new(); b.size=q[0]; _teil(b,m,Transform3D(Basis(),q[1]))
 streifen=ShaderMaterial.new(); var sh := Shader.new(); sh.code="shader_type spatial; render_mode unshaded,cull_disabled,fog_disabled,shadows_disabled; uniform float laenge=0.0; void fragment(){ float q=1.0-abs(UV.x*2.0-1.0); ALBEDO=vec3(1.0); ALPHA=.62*smoothstep(0.0,.8,q)*smoothstep(1.0,.35,UV.y/max(laenge,.001)); }"; streifen.shader=sh
 for x in [-3.2,3.2]: var p := PlaneMesh.new(); p.size=Vector2(2.6,700); _teil(p,streifen,Transform3D(Basis(),Vector3(x,-.4,362)))
 flieger.visible=false; add_child(flieger)
func _teil(me:Mesh,m:Material,t:Transform3D)->void: var n := MeshInstance3D.new(); n.mesh=me; n.material_override=m; n.transform=t; n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin=50; flieger.add_child(n)
## spann: Fluegelspannweite, segelt: schlaegt nur selten mit den Fluegeln.
func _vogel(spann:float,mitte:Vector3,radius:float,tempo:float,schlag:float,phase:float,segelt:bool)->void:
 var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var h := spann*.5; var t := spann*.16
 for s in [-1.0,1.0]: # Fluegel aus zwei Abschnitten, Rumpf und Schwanz
  var a := Vector3(0,0,-t); var b := Vector3(0,0,t*.9); var c := Vector3(s*h*.5,0,-t*1.35); var d := Vector3(s*h*.5,0,t*.5); var e := Vector3(s*h,0,-t*.35)
  for v in [a,c,b,b,c,d,c,e,d]: st.set_color(Color(absf(v.x)/h,0,0)); st.add_vertex(v)
 for v in [Vector3(-t*.3,0,-t),Vector3(0,0,-t*2.3),Vector3(t*.3,0,-t),Vector3(-t*.3,0,-t),Vector3(t*.3,0,-t),Vector3(0,-t*.3,t*2),Vector3(0,0,t*.8),Vector3(t*.6,0,t*2.7),Vector3(-t*.6,0,t*2.7)]: st.set_color(Color(0,0,0)); st.add_vertex(v)
 st.generate_normals(); var n := MeshInstance3D.new(); n.mesh=st.commit(); n.extra_cull_margin=1; var m := ShaderMaterial.new(); m.shader=load("res://vogel.gdshader"); m.set_shader_parameter("schlag",schlag); m.set_shader_parameter("spann",h); m.set_shader_parameter("segelt",1.0 if segelt else 0.0); m.set_shader_parameter("phase",phase*7.0); n.material_override=m; add_child(n)
 voegel.append([n,mitte,radius,tempo/radius,phase])
func _process(dt:float)->void:
 zeit+=dt
 for v in voegel:
  var a:float=zeit*v[3]+v[4]; var r:float=v[2]*(1.0+.12*sin(a*.37+v[4]*3)); var p:Vector3=v[1]+Vector3(cos(a)*r,sin(a*.6+v[4]*5)*1.4,sin(a)*r*.8); var q:Vector3=Vector3(-sin(a),0,cos(a)*.8).normalized()
  v[0].transform=Transform3D(Basis.looking_at(q)*Basis(Vector3.BACK,-.32),p)
 if fliegt and zeit>flug_ab:
  var u := (zeit-flug_ab)/FLUGZEIT; flieger.visible=u<1
  if u>=1: flug_ab=zeit+rn.randf_range(pause_[0],pause_[1])
  else: var von := Vector3(-1500,820,-1500); var bis := Vector3(1700,820,-900); flieger.transform=Transform3D(Basis.looking_at(bis-von),von.lerp(bis,u)); streifen.set_shader_parameter("laenge",clampf(u*6,0,1))
