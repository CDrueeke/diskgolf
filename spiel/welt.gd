class_name Welt extends Node3D
## Baut Bahn 4 am Spiegelsee vollstaendig aus Code auf und liefert Hoehen, Baeume und Korb fuer die Flugphysik.
var fn := FastNoiseLite.new(); var rn := RandomNumberGenerator.new()
var wood := false; var basket := Vector2(12,-96); const WL := -1.35
const X0 := -300.0; const Z0 := -320.0; const N := 420; const SX := 600.0/N; const SZ := 520.0/N
var hoehen := PackedFloat32Array(); var korb_pos := Vector3.ZERO; var ketten:ShaderMaterial
## Baeume je 8-m-Zelle: [x, z, boden, hoehe, stammradius, kronenradius, nadelbaum]
var baeume := {}
var umgebung:Environment; var sonne:DirectionalLight3D; var gras:Array[MultiMeshInstance3D] = []
var leben:Leben; var spiegel:ReflectionProbe
var stufig := [] # [Knoten, ab, bis]
func tex(n:String)->Texture2D: return load("res://tex/"+n+".webp")
## Material aus einem gescannten Flaechenpaar (Farbe und Normalen).
func scan(n:String,rauh:=.9,ton:=Color.WHITE,tief:=1.0)->StandardMaterial3D:
 var m := std(ton,rauh); m.albedo_texture=tex(n); m.normal_enabled=true; m.normal_texture=tex(n+"_n"); m.normal_scale=tief; m.metallic_specular=.3; return m
func pflanze(n:String,ton:=Color.WHITE)->ShaderMaterial: return smat("leaf",{t=tex(n),tn=tex(n+"_n"),tint=ton,back=.6,ao_farbe=0.0,tiefe=.7,wind=.0})
func netz(n:String,k:int)->Mesh: return load("res://modelle/%s_%d.res"%[n,k])
func fair(z:float)->float: # Mittellinie der Bahn
 if wood: return sin(z*.05)*2.5
 var t := clampf(-z/96.0,-.3,1.4); return -7.0*sin(clampf(t,0,1)*PI)+12.0*t*t*(1.0 if t>0 else 0.0)
func fw(x:float,z:float)->float:
 var w := (3.6 if wood else 11.0)+fn.get_noise_2d(x*3,z*3)*3.0
 var d := absf(x-fair(z)); var f := 1.0-smoothstep(w-1.0,w+1.0,d)
 return f*(1.0-smoothstep(100,112,-z))*(1.0-smoothstep(8,14,z))
func lake(x:float,z:float)->float:
 if wood: return 0.0
 var p := Vector2((x+44)/27.0,(z+72)/43.0); return p.length()+fn.get_noise_2d(x*1.5,z*1.5)*.22
func ht(x:float,z:float)->float:
 var h := fn.get_noise_2d(x*.55,z*.55)*4.2+fn.get_noise_2d(x*2.5+90,z*2.5)*.7+.2
 h += smoothstep(45,190,x)*26.0+smoothstep(120,260,-z)*24.0+smoothstep(60,200,z)*12.0
 h += smoothstep(80,220,-x)*22.0
 var near := 1.0-smoothstep(3.5,13,Vector2(x,z).length())
 if not wood:
  var o := 1.0-smoothstep(12,34,absf(x-fair(z))); var bed := lerpf(6.5,.45,smoothstep(2,58,-z)); h=lerpf(h,bed+h*.12,o*(1.0-smoothstep(108,140,-z))*(1.0-smoothstep(12,40,z)))
  h=lerpf(h,minf(h,lerpf(4.0,-.5,smoothstep(12,42,-z))),1.0-smoothstep(1.1,1.7,lake(x,z)))
 h=lerpf(h,6.5 if not wood else 0.0,near)
 var nb := 1.0-smoothstep(3,14,Vector2(x,z).distance_to(basket)); h=lerpf(h,0.45,nb)
 if not wood:
  h=maxf(h,lerpf(-.6,h,.35)); var l := lake(x,z); h=lerpf(-3.4,h,smoothstep(.62,1.22,l)); 
 h += fn.get_noise_2d(x*14,z*14)*.12*(1.0-near)*(1.0-fw(x,z)*.7)
 return h
func smat(sh:String,p:Dictionary)->ShaderMaterial:
 var m := ShaderMaterial.new(); m.shader=load("res://"+sh+".gdshader")
 for k in p: m.set_shader_parameter(k,p[k])
 return m
func std(c:Color,r:=.6,me:=0.0)->StandardMaterial3D:
 var m := StandardMaterial3D.new(); m.albedo_color=c; m.roughness=r; m.metallic=me; return m
func add(mesh:Mesh,mat:Material,t:=Transform3D(),par:Node=null)->MeshInstance3D:
 var i := MeshInstance3D.new(); i.mesh=mesh; i.material_override=mat; i.transform=t; (par if par else self).add_child(i); return i
func grid(x0:float,x1:float,z0:float,z1:float,n:int,f:Callable,c:Callable)->ArrayMesh:
 var v := PackedVector3Array(); var nn := PackedVector3Array(); var co := PackedColorArray(); var ix := PackedInt32Array(); var tg := PackedFloat32Array(); var uv := PackedVector2Array()
 var sx := (x1-x0)/n; var sz := (z1-z0)/n
 for j in n+1:
  for i in n+1:
   var x := x0+i*sx; var z := z0+j*sz; v.append(Vector3(x,f.call(x,z),z)); co.append(c.call(x,z)); uv.append(Vector2(x,z))
 var w := n+1
 for j in w:
  for i in w:
   var a := v[j*w+maxi(i-1,0)]; var b := v[j*w+mini(i+1,n)]; var d := v[maxi(j-1,0)*w+i]; var e := v[mini(j+1,n)*w+i]
   nn.append((e-d).cross(b-a).normalized()); tg.append_array([1,0,0,1])
 for j in n:
  for i in n:
   var a := j*w+i; ix.append_array([a,a+1,a+w,a+1,a+w+1,a+w])
 var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX]=v; ar[Mesh.ARRAY_NORMAL]=nn; ar[Mesh.ARRAY_COLOR]=co; ar[Mesh.ARRAY_INDEX]=ix; ar[Mesh.ARRAY_TANGENT]=tg; ar[Mesh.ARRAY_TEX_UV]=uv
 var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar); return m
func tube(st:SurfaceTool,a:Vector3,b:Vector3,r0:float,r1:float,n:int,v0:float)->void:
 var d := (b-a).normalized(); var s := d.cross(Vector3(.31,.2,.93)).normalized(); var u := s.cross(d)
 for i in n:
  var p := []
  for k in [i,i+1]:
   var an = TAU*k/n; var nn := s*cos(an)+u*sin(an); p.append([nn,Vector2(float(k)/n*maxf(1,round(r0*8)),v0)])
  var L := a.distance_to(b)*.5
  var q := [[p[0],a,r0,0.0],[p[1],a,r0,0.0],[p[1],b,r1,L],[p[0],a,r0,0.0],[p[1],b,r1,L],[p[0],b,r1,L]]
  for e in q:
   st.set_normal(e[0][0]); st.set_tangent(Plane(d.cross(e[0][0]),1)); st.set_uv(e[0][1]+Vector2(0,e[3])); st.set_color(Color.WHITE); st.add_vertex(e[1]+e[0][0]*e[2])
func card(st:SurfaceTool,o:Vector3,dir:Vector3,side:Vector3,L:float,W:float,droop:float,nc:Vector3,ao:float,segs:=2)->void:
 var pts := []
 for i in segs+1:
  var t := float(i)/segs; pts.append(o+dir*L*t+Vector3.DOWN*droop*L*t*t)
 for i in segs:
  var t0 := 1.0-float(i)/segs; var t1 := 1.0-float(i+1)/segs; var w := side*W*.5
  for e in [[pts[i]-w,0,t0],[pts[i]+w,1,t0],[pts[i+1]+w,1,t1],[pts[i]-w,0,t0],[pts[i+1]+w,1,t1],[pts[i+1]-w,0,t1]]:
   st.set_normal(((e[0]-nc).normalized()+Vector3.UP*.25).normalized()); st.set_color(Color(ao+(1.0-ao)*(1.0-e[2]),0,0)); st.set_uv(Vector2(e[1],e[2])); st.add_vertex(e[0])
func rv()->Vector3: return Vector3(rn.randfn(),rn.randfn(),rn.randfn()).normalized()
func broad(sd:int,H:float,birch:bool,cs:float)->Array:
 rn.seed=sd; var b := SurfaceTool.new(); b.begin(Mesh.PRIMITIVE_TRIANGLES); var l := SurfaceTool.new(); l.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cc := Vector3(0,H*.62,0)
 _br(b,l,Vector3(0,-.3,0),Vector3(rn.randf_range(-.06,.06),1,rn.randf_range(-.06,.06)),H*(.62 if birch else .5),H*(.013 if birch else .021),0,H,birch,cs,cc)
 return [b.commit(),l.commit()]
func _br(b:SurfaceTool,l:SurfaceTool,o:Vector3,d:Vector3,L:float,r:float,dep:int,H:float,birch:bool,cs:float,cc:Vector3)->void:
 var n = [7,5,4,3][dep]; var p := o; var v := 0.0
 for i in n:
  var t = float(i)/n; var r0 = r*(1-t*.62); var r1 = r*(1-(t+1.0/n)*.62)
  if dep==0 and i==0: r0*=1.35
  var q = p+d*L/n; tube(b,p,q,r0,r1,[12,7,5,3][dep],v); v+=L/n*.5; p=q
  var dn:Vector3 = (d+rv()*[.07,.16,.22,.25][dep]+Vector3.UP*[.03,.09,.05,.0][dep]-(Vector3.UP*.08*dep if birch else Vector3.ZERO)).normalized()
  if dep>0 or i>0: d=dn # der Stammfuss geht gerade in den Stamm ueber
  if dep<3 and (dep>0 or t>.32):
   for k in [3,2,2][dep]:
    var s := d.cross(rv()).normalized(); var nd = (d*[.55,.6,.6][dep]+s*1.0+Vector3.UP*.1).normalized()
    _br(b,l,p,nd,L*[.62,.52,.5][dep]*rn.randf_range(.75,1.15)*(1-t*.3),r1*.52,dep+1,H,birch,cs,cc)
  if dep>=2:
   for k in (2 if dep==3 else 1):
    var dd := (d+rv()*.8).normalized(); var ao := clampf(.22+.85*(p-cc).length()/(H*.36),.3,1); var z := cs*rn.randf_range(.8,1.2)
    card(l,p,dd,dd.cross(rv()).normalized(),z,z,.15 if not birch else .45,cc-Vector3(0,H*.1,0),ao,1)
func broad_far(sd:int,H:float)->Array:
 rn.seed=sd; var b := SurfaceTool.new(); b.begin(Mesh.PRIMITIVE_TRIANGLES); var l := SurfaceTool.new(); l.begin(Mesh.PRIMITIVE_TRIANGLES)
 tube(b,Vector3(0,-.3,0),Vector3(0,H*.6,0),H*.02,H*.008,4,0); var cc := Vector3(0,H*.62,0)
 for i in 70:
  var v := rv(); var p := cc+Vector3(v.x*.27,v.y*.34,v.z*.27)*H*pow(rn.randf(),.4); var d := (v+rv()*.6).normalized(); card(l,p-d*1.3,d,d.cross(rv()).normalized(),2.9,2.9,.1,cc-Vector3(0,H*.1,0),clampf(.35+(p-cc).length()/(H*.36)*.65,.3,1),1)
 return [b.commit(),l.commit()]
func spruce(sd:int,H:float,far:bool)->Array:
 rn.seed=sd; var b := SurfaceTool.new(); b.begin(Mesh.PRIMITIVE_TRIANGLES); var l := SurfaceTool.new(); l.begin(Mesh.PRIMITIVE_TRIANGLES)
 var r := H*.0145; var n := 10
 for i in n: tube(b,Vector3(0,H*i/n-.2,0),Vector3(0,H*(i+1)/n-.2,0),r*(1.35 if i==0 else 1.0)*(1.0-float(i)/n),r*(1.0-float(i+1)/n)+.004,12,H*i/n*.5)
 var y := H*((.10 if not wood else .36) if not far else (.05 if not wood else .3)); var a := 0.0
 while y<H*.985:
  var t := y/H; var R := H*.215*pow(1-t,.82)+.18; var k := (9 if not far else 5)
  for i in k:
   a+=TAU/k+rn.randf_range(-.25,.25); var L := R*rn.randf_range(.72,1.18); var d := Vector3(cos(a),lerpf(-.12,.75,t*t),sin(a)).normalized(); var s := d.cross(Vector3.UP).normalized()
   var o := Vector3(0,y+rn.randf_range(-.2,.2),0); var ao := .28
   if not far: tube(b,o,o+d*L*.7+Vector3.DOWN*.12*L,.012+.012*L*.4,.004,4,0)
   card(l,o,d,s.rotated(d,rn.randf_range(-.35,.35)),L,L*.92,.26*(1-t),Vector3(0,y-R*.5,0),ao,3 if not far else 1)
   if not far: card(l,o+d*L*.12,(d+Vector3.DOWN*.22).normalized(),(s+Vector3.UP*rn.randf_range(-1.1,1.1)).normalized(),L*.82,L*.62,.3,Vector3(0,y-R*.5,0),ao,2)
  y+=lerpf(.42,.2,t)*(H/17.0)*(1.0 if not far else 2.4)
 return [b.commit(),l.commit()]
func clump(n:int,h:float,sp:float,w:float)->ArrayMesh:
 var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in n:
  var a := rn.randf()*TAU; var o := Vector3(cos(a),0,sin(a))*sp*sqrt(rn.randf()); var f := rn.randf()*TAU; var d := Vector3(cos(f),0,sin(f)); var s := d.cross(Vector3.UP); var H := h*rn.randf_range(.55,1.15); var bend := rn.randf_range(.1,.65)*H
  for k in 3:
   var t0 := k/3.0; var t1 := (k+1)/3.0; var p0 := o+Vector3.UP*H*t0*(1-.18*t0)+d*bend*t0*t0; var p1 := o+Vector3.UP*H*t1*(1-.18*t1)+d*bend*t1*t1; var w0 := s*w*(1-t0*.9); var w1 := s*w*(1-t1*.9)
   for e in [[p0-w0,t0],[p0+w0,t0],[p1+w1,t1],[p0-w0,t0],[p1+w1,t1],[p1-w1,t1]]: st.set_normal(d); st.set_uv(Vector2(0,e[1])); st.add_vertex(e[0])
 return st.commit()
func disc_mesh(kind:int)->ArrayMesh:
 # Profil [Radius, Hoehe] in m: Driver, Midrange, Putter (Durchmesser 21-21,7 cm)
 var P:Array = [
  [[0,.0165],[.03,.0164],[.06,.0156],[.078,.0138],[.084,.0122],[.092,.0098],[.101,.0068],[.1055,.0048],[.1062,.0038],[.1050,.0026],[.099,.0008],[.094,0.0],[.086,0.0],[.0845,.0010],[.0842,.0095],[.082,.0115],[.06,.0134],[0,.0144]],
  [[0,.0195],[.04,.0193],[.07,.0180],[.086,.0152],[.094,.0122],[.1035,.0086],[.1072,.0065],[.1078,.0052],[.1065,.0036],[.102,.0010],[.098,0.0],[.0935,0.0],[.0925,.0010],[.0922,.0120],[.088,.0146],[.06,.0168],[0,.0174]],
  [[0,.0212],[.05,.0210],[.08,.0198],[.092,.0176],[.099,.0145],[.1040,.0110],[.1056,.0080],[.1055,.0055],[.1048,.0020],[.1025,0.0],[.0955,0.0],[.0945,.0010],[.0942,.0145],[.090,.0172],[.06,.0186],[0,.0190]]][kind]
 # Kanten abrunden (Chaikin)
 for k in 3:
  var q := [P[0]]
  for i in P.size()-1: var a:Array=P[i]; var b:Array=P[i+1]; q.append([a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25]); q.append([a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75])
  q.append(P[-1]); P=q
 var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 160
 var top := true; var idx := 0
 for i in P.size():
  if i>0 and P[i][0]<P[i-1][0]: top=false
  for j in n+1:
   var a := TAU*j/n; var u = Vector2(cos(a),sin(a))*(P[i][0]/.1085*.5 if top else .499)+Vector2(.5,.5); st.set_uv(u); st.set_smooth_group(0); st.add_vertex(Vector3(cos(a)*P[i][0],P[i][1],sin(a)*P[i][0]))
 for i in P.size()-1:
  for j in n: var a := i*(n+1)+j; for q in [a,a+n+1,a+1,a+1,a+n+1,a+n+2]: st.add_index(q)
 st.generate_normals(); st.generate_tangents(); return st.commit()
func rod(pts:Array,r:float,mat:Material,par:Node,n:=8)->void:
 var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in pts.size()-1: tube(st,pts[i],pts[i+1],r,r,n,0)
 add(st.commit(),mat,Transform3D(),par)
func ring(y:float,R:float,r:float)->Array:
 var p := []; for i in 65: p.append(Vector3(cos(TAU*i/64)*R,y,sin(TAU*i/64)*R))
 return p
func mkbasket(at:Vector3)->void:
 korb_pos=at
 var b := Node3D.new(); b.position=at; add_child(b)
 var zn := std(Color(.62,.64,.65),.36,.95); var ye := std(Color(.80,.50,.02),.5); ye.clearcoat_enabled=false
 var po := CylinderMesh.new(); po.top_radius=.024; po.bottom_radius=.024; po.height=1.5; add(po,zn,Transform3D(Basis(),Vector3(0,.72,0)),b)
 var bd := CylinderMesh.new(); bd.top_radius=.305; bd.bottom_radius=.305; bd.height=.115; bd.cap_top=false; bd.cap_bottom=false; bd.radial_segments=96; var y2:=ye.duplicate(); y2.cull_mode=BaseMaterial3D.CULL_DISABLED; add(bd,y2,Transform3D(Basis(),Vector3(0,1.40,0)),b)
 for y in [1.343,1.457]: rod(ring(y,.305,0),.005,ye,b)
 for i in 6: var a := TAU*i/6; rod([Vector3(0,1.455,0),Vector3(cos(a)*.305,1.455,sin(a)*.305)],.006,ye,b)
 for y in [.60,.70,.80]: rod(ring(y,.335,0),.0055 if y<.75 else .0075,zn,b)
 for R in [.10,.2,.335]: rod(ring(.575,R,0),.0045,zn,b)
 for i in 36: var a := TAU*i/36; var c := Vector3(cos(a),0,sin(a)); rod([c*.03+Vector3(0,.575,0),c*.315+Vector3(0,.575,0),c*.335+Vector3(0,.6,0),c*.335+Vector3(0,.80,0)],.0032,zn,b,6)
 rod(ring(.90,.045,0),.005,zn,b)
 # Ketten: aeussere und innere Lage aus einzelnen Gliedern
 var to := TorusMesh.new(); to.inner_radius=.0052; to.outer_radius=.0088; to.rings=14; to.ring_segments=7; var xs := []
 for lay in 2:
  var n := 12; var R0 := .275 if lay==0 else .16; var sag := .10 if lay==0 else .045
  for i in n:
   var a := TAU*(i+lay*.5)/n; var c := Vector3(cos(a),0,sin(a)); var P := []
   for k in 121: var t := k/120.0; P.append(c*lerpf(R0,.05,pow(t,1.35))+Vector3(0,lerpf(1.345,.90,t)-sag*sin(t*PI)*.55,0))
   var acc := 0.0; var idx := 0
   for k in 120:
    acc+=P[k].distance_to(P[k+1])
    if acc>.0128:
     acc=0; idx+=1; var d:Vector3=(P[k+1]-P[k]).normalized(); var s := d.cross(c.rotated(Vector3.UP,.3)).normalized(); var u := s.cross(d)
     var B := Basis(s*.8,u,d*1.25) if idx%2==0 else Basis(u*.8,s,d*1.25); xs.append(Transform3D(B,at+P[k]))
 ketten = smat("kette",{}); scatter(to,ketten,xs,0,0,true,self)
func mktee()->void:
 var c := scan("beton",.9,Color(1.1,1.1,1.1)); c.uv1_triplanar=true; c.uv1_scale=Vector3.ONE*.5
 var b := BoxMesh.new(); b.size=Vector3(1.8,.24,4.0); add(b,c,Transform3D(Basis(),Vector3(0,ht(0,0)-.02,0)))
 var w := scan("holz",.85); w.uv1_triplanar=true; w.uv1_scale=Vector3.ONE*1.1
 var s := Node3D.new(); s.position=Vector3(2.55,ht(2.55,-.6),-.6); s.rotation.y=-.42; add_child(s)
 for x in [-.40,.40]: var p := BoxMesh.new(); p.size=Vector3(.09,1.75,.09); add(p,w,Transform3D(Basis(),Vector3(x,.85,0)),s)
 var f := BoxMesh.new(); f.size=Vector3(.68,.92,.03); add(f,std(Color(.12,.2,.16),.5),Transform3D(Basis(),Vector3(0,1.2,0)),s)
 var q := QuadMesh.new(); q.size=Vector2(.64,.88); var sm := std(Color.WHITE,.45); sm.albedo_texture=tex("sign"); add(q,sm,Transform3D(Basis(),Vector3(0,1.2,.017)),s)
 var r := BoxMesh.new(); r.size=Vector3(1.1,.05,.26); add(r,w,Transform3D(Basis(Vector3.RIGHT,.12),Vector3(0,1.74,0)),s)
## Bodenhoehe passend zum sichtbaren Dreiecksnetz.
func boden(x:float,z:float)->float:
 var u := clampf((x-X0)/SX,0,N-1.001); var v := clampf((z-Z0)/SZ,0,N-1.001); var i := int(u); var j := int(v); u-=i; v-=j; var w := N+1
 var a := hoehen[j*w+i]; var b := hoehen[j*w+i+1]; var c := hoehen[(j+1)*w+i]; var d := hoehen[(j+1)*w+i+1]
 return a+(b-a)*u+(c-a)*v if u+v<=1.0 else d+(c-d)*(1.0-u)+(b-d)*(1.0-v)
func wasser(x:float,z:float)->bool: return boden(x,z)<WL and absf(x+50)<45 and absf(z+72)<60
func steigung(x:float,z:float)->Vector3: return Vector3(boden(x-.6,z)-boden(x+.6,z),1.2,boden(x,z-.6)-boden(x,z+.6)).normalized()
func scatter(mesh:Mesh,mat:Material,xf:Array,ab:=0.0,bis:=0.0,shadow:=true,par:Node=null)->MultiMeshInstance3D:
 if xf.is_empty(): return null
 var mitte := Vector3.ZERO; for t in xf: mitte+=t.origin
 mitte/=xf.size()
 var mm := MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=mesh; mm.instance_count=xf.size()
 for i in xf.size(): var t:Transform3D=xf[i]; t.origin-=mitte; mm.set_instance_transform(i,t); mm.set_instance_custom_data(i,Color(rn.randf(),rn.randf(),rn.randf(),rn.randf()))
 var n := MultiMeshInstance3D.new(); n.position=mitte; n.multimesh=mm; n.material_override=mat; n.visibility_range_begin=ab; n.visibility_range_end=bis; if ab+bis>0: stufig.append([n,ab,bis])
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; (par if par else self).add_child(n); return n
func forest()->void:
 var bark := scan("rinde_fichte",.95,Color(1.25,1.2,1.15),1.4); var bl := scan("rinde_laub",.92,Color.WHITE,1.3); var bb := scan("rinde_moos",.92,Color(1.1,1.1,1.05),1.2)
 var lg := smat("leaf",{t=tex("laub_a"),tn=tex("laub_a_n"),tint=Color(1.05,1.06,1.2),back=.85,wind=.012}); var lb := smat("leaf",{t=tex("laub_b"),tn=tex("laub_b_n"),tint=Color(1.15,1.12,1.25),back=.9,wind=.018}); var ls := smat("leaf",{t=tex("ast_fichte"),tn=tex("ast_fichte_n"),back=.3,wind=.006})
 # Art: [nah, fern, rinde, laub, hoehe, stammradius, kronenradius, nadelbaum]
 var A := [[spruce(1,19,false),spruce(7,19,true),bark,ls,19.0,.0145,.17,true],[spruce(2,15,false),spruce(7,15,true),bark,ls,15.0,.0145,.17,true],[spruce(3,23,false),spruce(8,23,true),bark,ls,23.0,.0145,.17,true],
  [broad(4,15,false,1.05),broad_far(9,15),bl,lg,15.0,.021,.29,false],[broad(5,17,false,1.1),broad_far(9,17),bl,lg,17.0,.021,.29,false],[broad(6,14,true,.8),broad_far(9,14),bb,lb,14.0,.013,.26,false]]
 rn.seed=77; var nah := {}; var fern := {}; var weit := {}
 var setze := func(k:int,x:float,z:float,s:float,sy:float)->void:
  var y := boden(x,z); var t := Transform3D(Basis(Vector3.UP,rn.randf()*TAU).scaled(Vector3(s,sy,s)),Vector3(x,y,z)); var off := absf(x-fair(z))
  if off<60 and z>-185 and z<60:
   var c := [k,floori(x/20),floori(z/20)]; nah.get_or_add(c,[]).append(t); fern.get_or_add(c,[]).append(t)
  else: weit.get_or_add([k,floori(x/65),floori(z/65)],[]).append(t)
  if off<75: baeume.get_or_add(Vector2i(floori(x/8),floori(z/8)),[]).append([x,z,y,A[k][4]*sy,A[k][4]*A[k][5]*s,A[k][4]*A[k][6]*s,A[k][7]])
 var step := 4.6; var R := 260
 for gx in range(int(-R/step),int(R/step)):
  for gz in range(int(-R/step)-8,int(150/step)):
   var x := gx*step+rn.randf_range(-1.9,1.9); var z := gz*step+rn.randf_range(-1.9,1.9); var off := absf(x-fair(z))
   if z<16 and z>-122 and off<18.0+fn.get_noise_2d(x*2,z*2)*9.0: continue
   if Vector2(x,z).distance_to(basket)<13 or lake(x,z)<1.24 or Vector2(x,z).length()<7: continue
   if off>140 and rn.randf()<.4: continue
   var k := rn.randi_range(3,5) if rn.randf()<.28+fn.get_noise_2d(x*1.3+300,z*1.3)*.7 else rn.randi_range(0,2)
   var s := rn.randf_range(.72,1.18); setze.call(k,x,z,s,s*rn.randf_range(.92,1.12))
 for e in [[-17,-14,5,.95],[12.5,-30,4,.8],[13.5,-58,5,.9],[21,-84,0,.8],[2.5,-108,4,.9],[20,-107,1,1.0],[-13,-3,1,.7]]: setze.call(e[2],float(e[0]),float(e[1]),float(e[3]),float(e[3]))
 for c in nah: for i in 2: scatter(A[c[0]][0][i],A[c[0]][2+i],nah[c],0,55)
 for c in fern: for i in 2: scatter(A[c[0]][1][i],A[c[0]][2+i],fern[c],55,0)
 for c in weit: for i in 2: scatter(A[c[0]][1][i],A[c[0]][2+i],weit[c],0,0,false)
 unterholz()
func unterholz()->void:
 rn.seed=31; var X := {}
 var setz := func(art:String,k:int,x:float,z:float,g:float,tief:float,feld:float,kipp:=0.0)->void:
  var B := Basis(Vector3.UP,rn.randf()*TAU).scaled(Vector3.ONE*g); if kipp>0: B=Basis(rv(),rn.randf()*kipp)*B
  X.get_or_add([art,k,floori(x/feld),floori(z/feld)],[]).append(Transform3D(B,Vector3(x,boden(x,z)-tief*g,z)))
 for i in 15000:
  var z := rn.randf_range(-140,20); var x := fair(z)+rn.randf_range(-50,50); var off := absf(x-fair(z)); var l := lake(x,z)
  if l<1.15 or Vector2(x,z).distance_to(basket)<8 or Vector2(x,z).length()<5: continue
  if off>16 and fn.get_noise_2d(x*5,z*5)>.08: setz.call("farn",rn.randi_range(0,3),x,z,rn.randf_range(.9,1.7),0.0,18.0)
  elif off>12 and off<24 and fn.get_noise_2d(x*4+70,z*4)>.12: setz.call("staude",rn.randi_range(0,3),x,z,rn.randf_range(1.2,2.4),0.0,14.0)
 for i in 9000:
  var z := rn.randf_range(-122,14); var x := fair(z)+rn.randf_range(-24,24); if fw(x,z)>.4 or lake(x,z)<1.12: continue
  if fn.get_noise_2d(x*4,z*4)>.14: setz.call("loewenzahn",rn.randi_range(0,2),x,z,rn.randf_range(1.0,1.6),0.0,12.0)
  elif fn.get_noise_2d(x*4+200,z*4)>.16: setz.call("scharbockskraut",rn.randi_range(0,2),x,z,rn.randf_range(1.0,1.6),0.0,12.0)
 # Moosfelsen am Ufer und im Wald
 for i in 620:
  var a := rn.randf()*TAU; var x := -44+cos(a)*rn.randf_range(23,33); var z := -72+sin(a)*rn.randf_range(38,50); if lake(x,z)>1.15 or lake(x,z)<.9: continue
  setz.call("moosfels_b",rn.randi_range(0,6),x,z,.12+pow(rn.randf(),3)*.75,.16,60.0,.35)
 for i in 420:
  var z := rn.randf_range(-150,30); var x := fair(z)+rn.randf_range(-60,60); if absf(x-fair(z))<17 or lake(x,z)<1.2: continue
  if rn.randf()<.5: setz.call("moosfels_a",rn.randi_range(0,5),x,z,.15+pow(rn.randf(),2)*.6,.3,45.0,.2)
  elif rn.randf()<.35: setz.call("stumpf",0,x,z,rn.randf_range(.5,.9),.05,45.0)
  else: setz.call("totholz",0,x,z,rn.randf_range(.8,1.7),.03,45.0)
 var M := {farn=pflanze("farn",Color(1.05,1.05,.9)),staude=pflanze("staude",Color(.8,.9,.7)),loewenzahn=pflanze("loewenzahn"),scharbockskraut=pflanze("scharbockskraut"),moosfels_a=scan("moosfels_a"),moosfels_b=scan("moosfels_b"),stumpf=scan("stumpf"),totholz=scan("totholz")}
 var weit := {farn=60.0,staude=40.0,loewenzahn=28.0,scharbockskraut=28.0,moosfels_a=0.0,moosfels_b=0.0,stumpf=80.0,totholz=60.0}
 for c in X:
  var m := netz(c[0],c[1]); var fest:bool=c[0] in ["moosfels_a","moosfels_b","stumpf","totholz"]; var n := scatter(m,M[c[0]],X[c],0,weit[c[0]],fest)
  if not fest: gras.append(n)
func grass()->void:
 rn.seed=5; var m := smat("grass",{base=Color(.18,.27,.085),tip=Color(.30,.43,.15),dryc=Color(.46,.47,.22),ao_unten=.7}); var ms := smat("grass",{biegung=.004,ao_unten=.85,base=Color(.19,.29,.085),tip=Color(.29,.42,.14),dryc=Color(.40,.46,.19)}); var L := {}; var K := {}
 for i in 100000:
  var z := rn.randf_range(-124,16); var x := fair(z)+rn.randf_range(-27,27)
  if (absf(x)<1.0 and absf(z)<2.2) or lake(x,z)<1.0: continue
  var f := fw(x,z); var c := [floori(x/9),floori(z/9)]; var B := Basis(Vector3.UP,rn.randf()*TAU)
  if f>.5: K.get_or_add(c,[]).append(Transform3D(B.scaled(Vector3(1.7,rn.randf_range(.8,1.2),1.7)),Vector3(x,boden(x,z),z)))
  else:
   if absf(x-fair(z))>19 and rn.randf()<.6: continue
   var s := rn.randf_range(.45,1.1)*(1.0+fn.get_noise_2d(x*6,z*6)*.9)*(1.0-f)
   if s>.12: L.get_or_add(c,[]).append(Transform3D(B.scaled(Vector3(1.4,s,1.4)),Vector3(x,boden(x,z)-.01,z)))
 var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 3:
  var a := i*PI/3; var si := Vector3(cos(a),0,sin(a))*.29; var o := Vector3(-sin(a),0,cos(a))*.05
  for q in [[-1,0],[1,0],[1,1],[-1,0],[1,1],[-1,1]]: st.set_normal((Vector3.UP*1.6+o*4).normalized()); st.set_color(Color(.7+.3*q[1],0,0)); st.set_uv(Vector2((q[0]+1)*.5,1.0-q[1])); st.add_vertex(si*q[0]+o*(1.0-q[1]*.5)+Vector3.UP*.56*q[1])
 var foto := st.commit(); var mf := smat("leaf",{t=tex("grasbueschel"),tn=tex("grasbueschel_n"),tint=Color(1.3,1.5,1.05),back=.7,felder=4.0,tiefe=.35,wind=.02}); var FO := {}
 for c in L:
  for t in L[c]: if rn.randf()<.62: FO.get_or_add(c,[]).append(Transform3D(t.basis*rn.randf_range(.8,1.15),t.origin+Vector3(rn.randf_range(-.15,.15),-.015,rn.randf_range(-.15,.15))))
 for c in FO: gras.append(scatter(foto,mf,FO[c],0,60,false))
 var lang := clump(9,.38,.16,.0026); var kurz := clump(26,.055,.13,.0026)
 for c in L: gras.append(scatter(lang,m,L[c],0,55,false))
 for c in K: gras.append(scatter(kurz,ms,K[c],0,38,false))
## Anteil der Grasbueschel, 0 bis 1.
func grasdichte(a:float)->void:
 for g in gras: g.multimesh.visible_instance_count=int(g.multimesh.instance_count*a)
## Faktor auf die Entfernung, bis zu der Gras, Unterholz und die feinen Baumnetze zu sehen sind.
func sichtweite(a:float)->void:
 for e in stufig: e[0].visibility_range_begin=e[1]*a; e[0].visibility_range_end=e[2]*a
func baue()->void:
 fn.seed=11; fn.frequency=.012; fn.fractal_octaves=4; rn.seed=1
 for j in N+1: for i in N+1: hoehen.append(ht(X0+i*SX,Z0+j*SZ))
 var mask := func(x:float,z:float)->Color:
  var o := absf(x-fair(z)); var fo := smoothstep(13,20,o)
  if z<-114 or z>16: fo=1
  fo=clampf(fo,0,1)*smoothstep(1.1,1.35,lake(x,z))
  var gr := maxf(1.0-smoothstep(.98,1.08,lake(x,z)),1.0-smoothstep(1.3,2.1,Vector2(x*1.1,z*.75).length())); return Color(fw(x,z),fo,gr)
 var hh := func(x:float,z:float)->float: return hoehen[roundi((z-Z0)/SZ)*(N+1)+roundi((x-X0)/SX)]
 add(grid(X0,300,Z0,200,N,hh,mask),smat("terrain",{g=tex("ground"),a_d=tex("gras_a"),a_n=tex("gras_a_n"),b_d=tex("gras_b"),b_n=tex("gras_b_n"),w_d=tex("wald_a"),w_n=tex("wald_a_n"),v_d=tex("wald_b"),v_n=tex("wald_b_n"),k_d=tex("kies"),k_n=tex("kies_n"),f_d=tex("fels")}))
 var mt := func(x:float,z:float)->float:
  var r := Vector2(x,z).length(); var a := fn.get_noise_2d(x*.12+500,z*.12); var rid := pow(1.0-absf(fn.get_noise_2d(x*.09+50,z*.09))*1.6,2.0)
  return -40.0+smoothstep(260,1500,r)*(170+rid*330+a*190)*(.55+.45*smoothstep(-1200,900,-z))+fn.get_noise_2d(x*.7,z*.7)*34*smoothstep(400,900,r)
 add(grid(-2600,2600,-2600,2600,240,mt,func(_x,_z): return Color.WHITE),smat("mountain",{g=tex("ground"),rk=tex("gebirge"),rn=tex("gebirge_n"),snow=300.0,wood=Color(.09,.15,.07)})).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var wp := PlaneMesh.new(); wp.size=Vector2(90,120); var wn := add(wp,smat("water",{n=tex("water_n"),amp=.2}),Transform3D(Basis(),Vector3(-50,WL,-72))); wn.layers=2
 # Einmal aufgenommene Rundumsicht, nur fuer den See (Ebene 2)
 spiegel=ReflectionProbe.new(); spiegel.size=Vector3(110,120,130); spiegel.origin_offset=Vector3(0,-58,0); spiegel.position=Vector3(-46,WL+59.5,-72); spiegel.box_projection=true; spiegel.max_distance=900; spiegel.update_mode=ReflectionProbe.UPDATE_ONCE; spiegel.reflection_mask=2; spiegel.cull_mask=1; spiegel.enable_shadows=true; spiegel.mesh_lod_threshold=4; spiegel.blend_distance=0; add_child(spiegel)
 forest(); grass(); leben=Leben.new(); add_child(leben); mkbasket(Vector3(basket.x,boden(basket.x,basket.y),basket.y)); mktee(); licht()
func licht()->void:
 sonne=DirectionalLight3D.new(); sonne.rotation_degrees=Vector3(-48,-42,0); sonne.light_color=Color(1,.94,.84); sonne.light_energy=2.6; sonne.shadow_enabled=true; sonne.light_angular_distance=.5; sonne.directional_shadow_max_distance=150; sonne.directional_shadow_split_1=.06; sonne.directional_shadow_split_2=.17; sonne.directional_shadow_split_3=.42; sonne.shadow_bias=.04; sonne.shadow_normal_bias=1.2; add_child(sonne)
 var e := Environment.new(); var sk := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama=load("res://tex/himmel.hdr"); pm.energy_multiplier=1.15; sk.sky_material=pm; sk.radiance_size=Sky.RADIANCE_SIZE_256; sk.process_mode=Sky.PROCESS_MODE_QUALITY
 e.background_mode=Environment.BG_SKY; e.sky=sk; e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 e.tonemap_mode=Environment.TONE_MAPPER_AGX; e.tonemap_exposure=1.32; e.ssao_radius=1.6; e.ssao_intensity=2.4; e.ssr_max_steps=64; e.ssr_depth_tolerance=.8
 e.fog_enabled=true; e.fog_density=.0009; e.fog_light_color=Color(.56,.62,.70); e.fog_sun_scatter=.18; e.fog_aerial_perspective=.35; e.fog_sky_affect=0
 e.adjustment_enabled=true; e.adjustment_contrast=1.09; e.adjustment_saturation=1.13; umgebung=e; var we := WorldEnvironment.new(); we.environment=e; add_child(we)
## Sichtbare Scheibe der Art 0 Driver, 1 Midrange, 2 Putter.
func scheibe(k:int)->MeshInstance3D:
 var m := std(Color(.72,.72,.72),.32); m.albedo_texture=tex("disc%d"%k); m.clearcoat_enabled=true; m.clearcoat=.6; m.clearcoat_roughness=.12; m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return add(disc_mesh(k),m)
