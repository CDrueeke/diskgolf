extends Node3D
## Ablauf einer Runde: Menue, Ueberflug, Zielen, Flug, Wertung.
enum Z {MENUE,UEBERFLUG,ZIELEN,FLUG,PAUSE_NACH_FLUG,FERTIG}
const PAR := 3
var welt := Welt.new(); var hud := Hud.new(); var kam := Camera3D.new(); var scheiben:Array[MeshInstance3D] = []; var marke := MeshInstance3D.new()
var zustand := Z.MENUE; var lage := Vector3.ZERO; var wuerfe := 0; var strafen := 0; var art := 0
var richtung := 0.0; var hoehe := .14; var kraft := 0.0; var neigung := 0.0; var zieht := false; var zug := Vector2.ZERO
var wind := Vector3.ZERO; var wurf := {}; var bild := 0.0; var naechstes := 0; var tempo := 1.0; var uhr := 0.0; var drall := 0.0; var stoss := Vector3.ZERO; var versatz := Vector3.ZERO
var alte_vorschau := []; var linie := MeshInstance3D.new(); var toene := {}; var surren := AudioStreamPlayer3D.new(); 
var runde:Runde; var dran := 0; var nase := 0.0; var vorhand := false; var grundwind := Vector3.ZERO; var marken:Array[MeshInstance3D] = []
func _ready()->void:
 for n in ["Natur","Wurf"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,n)
 Einst.lade(); add_child(hud); hud.start.connect(neue_runde); hud.weiter.connect(func(): pause(false)); hud.menue.connect(zeige_menue); hud.geaendert.connect(func(): Einst.anwenden(get_window(),welt); _zeige_wind(); alte_vorschau=[]); hud.laden(true)
 await get_tree().process_frame; await get_tree().process_frame
 add_child(welt); welt.baue(); add_child(kam); kam.far=5000; kam.near=.05; kam.current=true
 for k in 3: var s := welt.scheibe(k); s.visible=false; scheiben.append(s)
 for f in Runde.FARBEN: var s := welt.scheibe(2); var m := StandardMaterial3D.new(); m.albedo_color=f; m.roughness=.4; s.material_override=m; s.visible=false; marken.append(s)
 var lm := StandardMaterial3D.new(); lm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; lm.albedo_color=Color(1,1,1,.85); lm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; lm.cull_mode=BaseMaterial3D.CULL_DISABLED; linie.material_override=lm; linie.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(linie)
 for n in ["kette","kette_leicht","band","boden","holz","laub","platsch","wurf"]:
  var a := AudioStreamPlayer3D.new(); a.stream=load("res://ton/%s.wav"%n); a.unit_size=14; a.max_db=3; a.bus="Wurf"; add_child(a); toene[n]=a
 surren.stream=_schleife("surren"); surren.unit_size=5; surren.bus="Wurf"; add_child(surren)
 var natur := AudioStreamPlayer.new(); natur.stream=_schleife("natur"); natur.volume_db=-9.5; natur.bus="Natur"; add_child(natur); natur.play()
 Einst.anwenden(get_window(),welt); kam.position=Vector3(-.5,welt.boden(-.5,5.6)+2.1,5.6)
 # Die Spiegelsonde braucht mehrere Bilder fuer ihre sechs Seiten, so lange bleibt der Ladebildschirm stehen
 if DisplayServer.get_name()!="headless": for i in 14: await RenderingServer.frame_post_draw
 hud.laden(false); zeige_menue()
 var A := OS.get_cmdline_user_args(); if A.size()>1 and A[0]=="--fotos": add_child(load("res://tests/fotos.gd").new())
func _schleife(n:String)->AudioStreamWAV:
 var s:AudioStreamWAV=load("res://ton/%s.wav"%n).duplicate(); s.loop_mode=AudioStreamWAV.LOOP_FORWARD; s.loop_end=int(s.get_length()*s.mix_rate); return s
func zeige_menue()->void:
 get_tree().paused=false; zustand=Z.MENUE; for s in scheiben+marken: s.visible=false
 linie.visible=false; surren.stop(); Input.mouse_mode=Input.MOUSE_MODE_VISIBLE; hud.zeige("menue"); uhr=0
func neue_runde()->void:
 # Den Abschlag hat, wer die letzte Runde gewonnen hat
 var namen := Einst.spieler.duplicate()
 if runde and runde.naechster(welt.korb_pos)<0 and runde.spieler.map(func(q): return q.name)==ehre_namen and ehre_namen.size()==namen.size(): namen=runde.rang().map(func(q): return {name=q[1].name,links=q[1].links})
 ehre_namen=namen.map(func(q): return q.name); art=0; runde=Runde.new(namen,Vector3(0,welt.boden(0,0)+.10,-1.2)); dran=0; _hole()
 if Einst.w.fahrt==0: zielen.call_deferred()
 # Blick vom Abschlag zum Korb, darauf bezieht sich die eingestellte Windrichtung
 var zum_korb := Vector3(welt.korb_pos.x-lage.x,0,welt.korb_pos.z-lage.z).normalized(); var a:float=[randf()*TAU,PI,0.0,-PI/2,PI/2][Einst.w.windher]
 grundwind=zum_korb.rotated(Vector3.UP,a)*(Einst.w.wind if Einst.w.windart==1 else randf_range(0,Einst.w.wind)); _boe(); uhr=0; zustand=Z.UEBERFLUG; hud.zeige("ueberflug"); Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
var ehre_namen := []
## Uebernimmt Lage und Wurfzahl des Spielers, der an der Reihe ist.
func _hole()->void:
 var q:Dictionary=runde.spieler[dran]; lage=q.lage; wuerfe=q.wuerfe; strafen=q.strafen; nase=0; vorhand=false
 for i in marken.size():
  marken[i].visible=i<runde.spieler.size() and i!=dran and runde.spieler[i].wuerfe>0 and not runde.spieler[i].fertig
  if marken[i].visible: var o:Vector3=runde.spieler[i].lage; marken[i].position=Vector3(o.x,welt.boden(o.x,o.z)+.03,o.z)
## Der Wind schwankt von Wurf zu Wurf leicht um die Grundrichtung.
func _boe()->void:
 var b:float=Einst.w.boeen; wind=grundwind.rotated(Vector3.UP,randfn(0,b*.5))*randf_range(1-b,1+b); _zeige_wind()
func _zeige_wind()->void:
 var v := Vector2(wind.x,wind.z); RenderingServer.global_shader_parameter_set("wind_staerke",(.25+v.length()*.45)*Einst.w.pflanzen); if v.length()>.05: RenderingServer.global_shader_parameter_set("wind_richtung",v.normalized())
func links()->bool: return runde.spieler[dran].links
func dreh()->float: return 1.0 if links()!=vorhand else -1.0
func abstand()->float: return Vector2(lage.x-welt.korb_pos.x,lage.z-welt.korb_pos.z).length()
func putt()->bool: return abstand()<=Flug.PUTT_WEITE
func zielen()->void:
 zustand=Z.ZIELEN; zieht=false; kraft=0; neigung=0; stoss=Vector3.ZERO; richtung=atan2(welt.korb_pos.x-lage.x,lage.z-welt.korb_pos.z); hoehe=.21 if putt() else .13
 if putt(): art=2
 for s in scheiben: s.visible=false
 surren.stop(); alte_vorschau=[]; Input.mouse_mode=Input.MOUSE_MODE_CAPTURED; hud.zeige("zielen")
func abwurf()->Vector3: return lage+Vector3(cos(richtung)*.28*(-1 if links() else 1),1.18,sin(richtung)*.28*(-1 if links() else 1))+Vector3(sin(richtung),0,-cos(richtung))*.5
func werfen()->void:
 var v := Flug.tempo(art,kraft,putt()); var h := hoehe; var r := richtung; var n := deg_to_rad(neigung); var na := deg_to_rad(nase)
 if Einst.w.hilfe==2: var st:float=Einst.w.streuung; r+=randfn(0,.008+.018*kraft)*st; n+=randfn(0,.03)*st; h+=randfn(0,.005+.010*kraft)*st; na+=randfn(0,.012)*st; v*=1+randfn(0,.015)*st # Die Hand ist nie ganz ruhig
 wurf=Flug.rechne(welt,abwurf(),art,v,r,h,n,wind,0.0,na,dreh()); wurf.richtung=r; bild=0; naechstes=0; tempo=1; versatz=kam.position-wurf.orte[0]; zustand=Z.FLUG; linie.visible=false; hud.zeige("flug"); toene.wurf.global_position=lage; toene.wurf.play(); surren.play(); for k in 3: scheiben[k].visible=k==art
func _unhandled_input(e:InputEvent)->void:
 if e.is_action_pressed("ui_cancel") and zustand!=Z.MENUE and zustand!=Z.FERTIG: pause(true); return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_F3: hud.bildrate=not hud.bildrate
  if e.keycode==KEY_F11: Einst.w.fenster=0 if Einst.w.fenster!=0 else 1; Einst.anwenden(get_window(),welt); Einst.sichere()
 match zustand:
  Z.UEBERFLUG:
   if (e is InputEventMouseButton and e.pressed and uhr>.3) or (e is InputEventKey and e.pressed and e.keycode==KEY_SPACE): zielen()
  Z.ZIELEN:
   if e is InputEventMouseMotion:
    var m:Vector2=e.relative
    if zieht:
     zug+=m*Einst.w.maus; kraft=clampf(zug.y/Einst.w.zugweg,0,1); neigung=clampf(zug.x*.09*Einst.w.kippen,-35,35); if absf(neigung)<2.5: neigung=0
    else: richtung+=m.x*.0011*Einst.w.maus; hoehe=clampf(hoehe-m.y*.0011*Einst.w.maus*(-1 if Einst.w.umkehr==1 else 1),-.25,.75)
   if e is InputEventMouseButton:
    if e.button_index==MOUSE_BUTTON_LEFT:
     if e.pressed: zieht=true; zug=Vector2.ZERO; kraft=0; neigung=0
     elif zieht:
      zieht=false
      if kraft>.06: werfen()
      else: kraft=0; neigung=0
    elif e.pressed:
     match e.button_index:
      MOUSE_BUTTON_RIGHT: zieht=false; kraft=0; neigung=0
      MOUSE_BUTTON_WHEEL_UP: if not zieht: art=posmod(art-1,3)
      MOUSE_BUTTON_WHEEL_DOWN: if not zieht: art=posmod(art+1,3)
      MOUSE_BUTTON_MIDDLE: if not zieht: uhr=0; zustand=Z.UEBERFLUG; hud.zeige("ueberflug")
   if e is InputEventKey and e.pressed and not zieht and e.keycode>=KEY_1 and e.keycode<=KEY_3: art=e.keycode-KEY_1
   if e is InputEventKey and e.pressed:
    match e.physical_keycode:
     KEY_W: nase=minf(nase+1,8)
     KEY_S: nase=maxf(nase-1,-6)
     KEY_F: if not e.echo: vorhand=not vorhand
  Z.FLUG:
   if e is InputEventKey and e.keycode==KEY_SPACE: tempo=4.0 if e.pressed else 1.0
func pause(an:bool)->void:
 get_tree().paused=an; zieht=false; kraft=0; neigung=0; Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if an else Input.MOUSE_MODE_CAPTURED; hud.pause(an)
func _notification(w:int)->void:
 if w==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and zustand==Z.ZIELEN and DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().is_empty(): pause(true)
func _process(dt:float)->void:
 if welt.umgebung==null: return
 uhr+=dt; stoss=stoss*exp(-dt*2.2); welt.ketten.set_shader_parameter("stoss",stoss); welt.ketten.set_shader_parameter("zeit",uhr)
 match zustand:
  Z.MENUE:
   var a := sin(uhr*.05)*.12; kam.fov=54; kam.position=Vector3(-.5,welt.boden(-.5,5.6)+2.1,5.6); kam.rotation=Vector3(-.09,a+.03,0)
  Z.UEBERFLUG:
   var t := clampf(uhr/9.0,0,1); var s := t*t*(3-2*t); var z := lerpf(-112,8,s); var x := welt.fair(z)
   kam.fov=55; kam.position=Vector3(x-3,lerpf(9,15,sin(s*PI))+welt.boden(x,z),z); var blick := Vector3(12,0,-96).lerp(Vector3(-4,1,-45),smoothstep(.0,.5,s)); if z<-90: blick=Vector3(12,1,-90).lerp(Vector3(-6,1,-60),smoothstep(-112,-90,z))
   kam.look_at(blick); if t>=1: zielen()
  Z.ZIELEN: _zielen(dt)
  Z.FLUG: _flug(dt)
  Z.PAUSE_NACH_FLUG:
   if uhr>(2.6 if wurf.ende=="korb" else 1.5): _landung()
func _zielen(dt:float)->void:
 var auge := lage+Vector3.UP*1.62; kam.fov=lerpf(kam.fov,Einst.w.sichtfeld-(10.0 if putt() else 0.0),1-exp(-dt*6)); kam.position=auge; kam.rotation=Vector3(clampf(hoehe*.45-.10,-.5,.4),-richtung,0)
 for k in 3: scheiben[k].visible=k==art
 var b := kam.global_basis; var o := b*Vector3((.20-kraft*.05)*(-1 if links() else 1),-.165+kraft*.01,-.90+kraft*.12); scheiben[art].global_transform=Transform3D(_schraeg(-b.z,deg_to_rad(neigung)+(-.10 if links() else .10),.8,.06+deg_to_rad(nase)),auge+o)
 var schl := [richtung,hoehe,kraft,neigung,art,nase,vorhand]
 if schl!=alte_vorschau: alte_vorschau=schl; _vorschau()
 hud.daten({nase=nase,hoehe=hoehe,technik=("Vorhand" if vorhand else "Rückhand")+(", links" if links() else ""),runde=runde,dran=dran,ziel=welt.korb_pos,abstand=abstand(),kraft=kraft,neigung=neigung,art=art,wurf=wuerfe+strafen+1,wind=wind,richtung=richtung,putt=putt(),zieht=zieht,korb=_korbmarke()})
func _korbmarke()->Vector2:
 var k := welt.korb_pos+Vector3.UP*1.75; return Vector2(-1,-1) if kam.is_position_behind(k) else kam.unproject_position(k)
func _vorschau()->void:
 linie.visible=Einst.w.hilfe<2; if not linie.visible: return
 var k := kraft if zieht else (.5 if putt() else .8)
 var f := Flug.rechne(welt,abwurf(),art,Flug.tempo(art,k,putt()),richtung,hoehe,deg_to_rad(neigung),wind,12.0,deg_to_rad(nase),dreh()); var o:PackedVector3Array=f.orte
 var bis := int(o.size()*(1.0 if Einst.w.hilfe==0 else .45)); var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var weg := 0.0; var auge := kam.position
 for i in range(1,bis):
  weg+=o[i].distance_to(o[i-1]); if fmod(weg,1.4)>.75 or weg<1.0: continue
  var br := .0016*auge.distance_to(o[i]); var s := (o[i]-o[i-1]).cross(o[i]-auge).normalized()*br
  for q in [o[i-1]-s,o[i-1]+s,o[i]+s,o[i-1]-s,o[i]+s,o[i]-s]: im.surface_add_vertex(q)
 im.surface_add_vertex(Vector3.DOWN*50); im.surface_add_vertex(Vector3.DOWN*50); im.surface_add_vertex(Vector3.DOWN*50); im.surface_end(); linie.mesh=im
## Lage der Scheibe: Flugrichtung, Neigung nach rechts und Eigendrehung.
func _schraeg(vor:Vector3,roll:float,dreh_:float,kipp:=.06)->Basis:
 var f := Vector3(vor.x,0,vor.z).normalized(); if f.length()<.5: f=Vector3.FORWARD
 var r := f.cross(Vector3.UP); return Basis(f,roll)*Basis(r,kipp)*Basis(Vector3.UP,dreh_)
func _nach_achse(n:Vector3,vor:Vector3,w:float)->Basis:
 var x := vor.cross(n); x=x.normalized() if x.length()>.01 else n.cross(Vector3(.3,.1,1)).normalized(); return Basis(x,n,x.cross(n))*Basis(Vector3.UP,w)
func _flug(dt:float)->void:
 var o:PackedVector3Array=wurf.orte; bild+=dt*wurf.takt*tempo; var i := mini(int(bild),o.size()-2); var f := clampf(bild-i,0,1); var p := o[i].lerp(o[i+1],f); var v:Vector3=(o[i+1]-o[i])*float(wurf.takt)
 drall+=dreh()*dt*minf(60.0,v.length()*3.2); scheiben[art].global_transform=Transform3D(_nach_achse(wurf.normalen[i].lerp(wurf.normalen[i+1],f).normalized(),v if v.length()>.3 else -kam.global_basis.z,drall),p)
 while naechstes<wurf.ereignisse.size() and wurf.ereignisse[naechstes][0]<=i+1:
  var e:Array=wurf.ereignisse[naechstes]; naechstes+=1; var a:AudioStreamPlayer3D=toene[e[1]]; a.global_position=p; a.volume_db=linear_to_db(e[2]); a.pitch_scale=randf_range(.95,1.05); a.play()
  if e[1].begins_with("kette"): stoss=v.normalized()*.05*e[2]
 surren.global_position=p; surren.pitch_scale=clampf(.5+v.length()/26,.5,1.6); surren.volume_db=linear_to_db(clampf(v.length()/28,.001,1))-6
 # Kamera folgt weich und bleibt ueber dem Boden
 var vor := Vector3(v.x,0,v.z); vor=vor.normalized() if vor.length()>1.5 else Vector3(-kam.global_basis.z.x,0,-kam.global_basis.z.z).normalized()
 var g := 1-exp(-dt*3.5*tempo); versatz=versatz.lerp((-vor*.967+Vector3.UP*.256)*Einst.w.abstand,g); kam.position=p+versatz; kam.position.y=maxf(kam.position.y,welt.boden(kam.position.x,kam.position.z)+.35); kam.fov=lerpf(kam.fov,50,g)
 var q := Quaternion(Basis.looking_at(p+vor*2.0-kam.position)); kam.quaternion=kam.quaternion.slerp(q,1-exp(-dt*9*tempo))
 hud.daten({weite=Vector2(p.x-lage.x,p.z-lage.z).length(),tempo=v.length()*3.6,hoch=p.y-welt.boden(p.x,p.z)})
 if bild>=o.size()-2: surren.stop(); uhr=0; zustand=Z.PAUSE_NACH_FLUG; _melden()
func _melden()->void:
 var w := Vector2(wurf.ziel.x-lage.x,wurf.ziel.z-lage.z).length(); var r := Vector2(wurf.ziel.x-welt.korb_pos.x,wurf.ziel.z-welt.korb_pos.z).length()
 match wurf.ende:
  "korb": hud.meldung("Eingelocht","%d. Wurf"%(Runde.zahl_wuerfe(runde.spieler[dran])+1))
  "wasser": hud.meldung("Im Wasser","Ein Strafwurf, noch einmal von hier")
  "aus": hud.meldung("Im Aus","Ein Strafwurf, noch einmal von hier")
  _: hud.meldung("%s weit"%Hud.strecke(w),"Noch %s bis zum Korb"%Hud.strecke(r,1 if r<20 else 0))
 # Seitliche Abweichung von der Abwurfrichtung, rechts positiv
 if wurf.ende!="korb" and Einst.w.daten==1: var q:Vector3=wurf.ziel-wurf.orte[0]; hud.wurfdaten(wurf,q.x*cos(wurf.richtung)+q.z*sin(wurf.richtung))
func _landung()->void:
 var z:Vector3=wurf.ziel; if wurf.ende=="liegt": z.y=welt.boden(z.x,z.z)
 runde.werte(dran,wurf.ende,z); var n := runde.naechster(welt.korb_pos)
 if n<0:
  zustand=Z.FERTIG; Input.mouse_mode=Input.MOUSE_MODE_VISIBLE; var s:int=Runde.zahl_wuerfe(runde.rang()[0][1]); var neu:bool=Einst.wertbar() and (Einst.w.bestwert==0 or s<Einst.w.bestwert)
  if neu: Einst.w.bestwert=s; Einst.sichere()
  hud.ergebnis(runde,PAR,Einst.w.bestwert,neu)
 else:
  var wechsel := n!=dran; dran=n; if wechsel: art=0
  _hole(); _boe(); zielen(); if wechsel: hud.wechsel(runde.spieler[dran])
