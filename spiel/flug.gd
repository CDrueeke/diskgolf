class_name Flug extends RefCounted
## Berechnet einen kompletten Wurf im Voraus. Gleiche Eingaben ergeben immer denselben Flug,
## unabhaengig von der Bildrate. Laengen in Metern, Winkel im Bogenmass.
## Die Scheibe ist ein Kreisel im Luftstrom: Auftrieb, Widerstand und Kippmoment haengen vom Anstellwinkel ab.
## Das Kippmoment dreht die Kreiselachse zur Seite (Praezession), daraus entstehen Turn, Fade, Hyzer und Windeinfluss.
## Die Beiwerte sind auf uebliche Wurfweiten abgestimmt, nicht im Windkanal gemessen.
static var masse := .175
static var luftdichte := dichte(1000,15) # kg/m3
static var kraftfaktor := 1.0
static var drehfaktor := 1.0
static var kettenhalt := 17.5
static func dichte(hoehe:float,waerme:float)->float: return 1.225*exp(-hoehe/8400.0)*288.15/(273.15+waerme)
## Uebernimmt die Seite Simulation aus den Einstellungen.
static func setze(w:Dictionary)->void: masse=w.gewicht/1000.0; luftdichte=dichte(w.seehoehe,w.waerme); kraftfaktor=w.wurfkraft; drehfaktor=w.drehung; kettenhalt=[14.0,17.5,22.0][w.kette]
const TAKT := 120.0
const G := 9.81
const RADIUS := 0.106
const PUTT_WEITE := 12.0
const SCHEIBEN := [
 {name="Driver",zahlen=[12,5,-1,3],v=28.5,cl=[.13,2.1],cd=[.050,1.7],cm=[-.0040,.21]},
 {name="Midrange",zahlen=[5,5,-1,1],v=24.5,cl=[.15,2.2],cd=[.070,1.9],cm=[-.0055,.15]},
 {name="Putter",zahlen=[2,3,0,1],v=20.5,cl=[.20,2.5],cd=[.092,2.2],cm=[-.0035,.10]}]
static func tempo(art:int,kraft:float,putt:bool)->float:
 return 4.0+kraft*9.0 if putt else SCHEIBEN[art].v*(.42+.58*kraft)*kraftfaktor
## neigung: nach rechts positiv. nase: Bug der Scheibe ueber der Flugbahn. dreh: -1 im Uhrzeigersinn (Rueckhand rechts, Vorhand links), sonst 1.
## Ergebnis: orte, normalen, ereignisse [[bildnummer, art, staerke]], ende (liegt|korb|wasser|aus), ziel
static func rechne(w:Welt,start:Vector3,art:int,v0:float,richtung:float,hoehe:float,neigung:float,wind:Vector3,vorschau:=0.0,nase:=0.0,dreh:=-1.0)->Dictionary:
 var d:Dictionary=SCHEIBEN[art]; var dt := 1.0/TAKT if vorschau==0.0 else 1.0/60.0; var p := start; var flaeche := PI*RADIUS*RADIUS
 var v := Vector3(sin(richtung)*cos(hoehe),sin(hoehe),-cos(richtung)*cos(hoehe))*v0
 var bug := v/v0; var achse := bug.cross(Vector3.UP).normalized().cross(bug); achse=(achse*cos(nase)-bug*sin(nase)).rotated(bug,neigung).normalized()
 var drehzahl := .5*v0/RADIUS*drehfaktor; var U := drehzahl*60/TAU; var hoch := start.y
 var orte := PackedVector3Array([p]); var neig := PackedVector3Array([achse]); var er := []; var ende := "liegt"; var t := 0.0
 var am_boden := false; var letzter_stamm := []; var im_laub := false; var laub_wurf := 0.0; var K := w.korb_pos; var kette_frei := 0.0
 var zufall := RandomNumberGenerator.new(); zufall.seed=hash([snappedf(start.x,.01),snappedf(v0,.01),snappedf(richtung,.001),snappedf(neigung,.001)])
 while t<(20.0 if vorschau==0.0 else vorschau):
  t+=dt
  if not am_boden:
   var luft := v-wind; var s := maxf(luft.length(),.01); var e0 := luft/s; var c := e0.dot(achse); var an := asin(clampf(-c,-1,1)); var staudruck := .5*luftdichte*s*s*flaeche
   var auf := achse-e0*c; auf=auf.normalized() if auf.length()>1e-4 else Vector3.ZERO
   var a:Vector3 = (auf*clampf(d.cl[0]+d.cl[1]*an,-.9,1.1)-e0*(d.cd[0]+d.cd[1]*(an+.05)*(an+.05)))*staudruck/masse; a.y-=G; v+=a*dt
   var quer := e0.cross(achse); quer=quer.normalized() if quer.length()>1e-4 else Vector3.ZERO
   achse=(achse+quer*dt*dreh*staudruck*RADIUS*2*(d.cm[0]+d.cm[1]*an)/(masse*.00674*drehzahl)).normalized(); drehzahl*=exp(-.04*dt)
   var alt := p; p+=v*dt
   if vorschau==0.0:
    # --- Baeume
    var zelle := Vector2i(floori(p.x/8),floori(p.z/8)); var laub := false
    for cx in range(-1,2):
     for cz in range(-1,2):
      for b in w.baeume.get(zelle+Vector2i(cx,cz),[]):
       var dx:float=p.x-b[0]; var dz:float=p.z-b[1]; var h:float=p.y-b[2]; var e := sqrt(dx*dx+dz*dz)
       if h>b[3] or h<-1: continue
       var rs:float=b[4]*(1.0-.6*h/b[3])+RADIUS*.8
       # Naechster Punkt des Teilschritts zum Stamm, damit schnelle Scheiben nicht hindurchspringen
       var sx := p.x-alt.x; var sz := p.z-alt.z; var u := clampf(((b[0]-alt.x)*sx+(b[1]-alt.z)*sz)/maxf(sx*sx+sz*sz,1e-9),0,1)
       var n := Vector3(alt.x+sx*u-b[0],0,alt.z+sz*u-b[1])
       if n.length()<rs and letzter_stamm!=b:
        letzter_stamm=b; n=n.normalized() if n.length()>.001 else Vector3(-v.x,0,-v.z).normalized(); var vn := v.dot(n)
        if vn<0: er.append([orte.size(),"holz",clampf(-vn/15,.2,1)]); v=(v-n*vn*1.32)*.55; v.y=minf(v.y,1.0)
        p.x=b[0]+n.x*rs; p.z=b[1]+n.z*rs; drehzahl*=.6; achse=(achse+n*.25).normalized()
       elif b[6]:
        if h>b[3]*.12 and e<b[5]*pow(maxf(0,1.0-h/b[3]),.82)*1.1: laub=true
       elif Vector3(dx,(h-b[3]*.62)*.85,dz).length()<b[5]: laub=true
    if laub:
     if not im_laub: er.append([orte.size(),"laub",clampf(v.length()/20,.2,1)]); laub_wurf=zufall.randf_range(-1,1)
     v*=exp(-dt*3.2); v+=Vector3(-v.z,0,v.x)*laub_wurf*.35*dt; achse=achse.rotated(e0,laub_wurf*dt*.8)
    im_laub=laub
    # --- Korb, in feinen Teilschritten
    if p.distance_to(K+Vector3.UP)<2.5:
     var tr := _korb(alt,p,v,K,t<kette_frei)
     if tr:
      if tr.art=="kette":
       er.append([orte.size(),"kette",clampf(v.length()/12,.35,1)]); p=tr.ort
       if tr.fang: ende="korb"; orte.append(p); neig.append(achse); _fallen(orte,neig,K,er); break
       v=tr.v; kette_frei=t+.25
      elif tr.art=="rein": ende="korb"; er.append([orte.size(),"kette_leicht",.5]); orte.append(tr.ort); neig.append(achse); _fallen(orte,neig,K,er); break
      else: er.append([orte.size(),"band",clampf(v.length()/12,.3,1)]); p=tr.ort; v=tr.v
   if p.y<Welt.WL and w.wasser(p.x,p.z) and vorschau==0.0: ende="wasser"; p.y=Welt.WL; er.append([orte.size(),"platsch",1.0]); orte.append(p); neig.append(achse); break
   var g := w.boden(p.x,p.z)+.02
   if p.y<=g:
    p.y=g
    if vorschau>0.0: orte.append(p); neig.append(achse); break
    var n := w.steigung(p.x,p.z); var vn := v.dot(n); er.append([orte.size(),"boden",clampf(-vn/6,.15,1)])
    var tang := v-n*vn; v=tang*.62-n*vn*.24
    if v.dot(n)<.7: am_boden=true
  else:
   var n := w.steigung(p.x,p.z); v-=n*v.dot(n); v+=(Vector3.DOWN*G+n*G*n.y)*dt*.35; var s := v.length(); v=v.normalized()*maxf(0,s-5.5*dt); p+=v*dt
   if w.wasser(p.x,p.z) and w.boden(p.x,p.z)<Welt.WL-.05: ende="wasser"; er.append([orte.size(),"platsch",.7]); orte.append(p); neig.append(achse); break
   p.y=w.boden(p.x,p.z)+.02; achse=achse.lerp(n,dt*9).normalized()
   var e2 := Vector2(p.x-K.x,p.z-K.z); if e2.length()<.13: v=Vector3.ZERO
   if s<.15: orte.append(p); neig.append(achse); break
  orte.append(p); neig.append(achse); hoch=maxf(hoch,p.y)
 if absf(p.x)>150 or p.z<-215 or p.z>120: ende="aus"
 return {orte=orte,normalen=neig,ereignisse=er,ende=ende,ziel=p,takt=1.0/dt,v0=v0,umdrehungen=U,hoch=hoch-start.y,zeit=t}
## Trifft der Teilschritt a->b den Korb? Masse wie im sichtbaren Modell.
static func _korb(a:Vector3,b:Vector3,v:Vector3,K:Vector3,frei:bool)->Dictionary:
 for i in range(1,17):
  var p := a.lerp(b,i/16.0); var h := p.y-K.y; var q := Vector3(p.x-K.x,0,p.z-K.z); var r := q.length(); var n := q/maxf(r,1e-4); var vn := v.dot(n)
  if h>1.32 and h<1.48 and r<.305+RADIUS*.8 and r>.2 and vn<0: return {art="band",ort=p+n*.02,v=(v-n*vn*1.35)*.6}
  if h>.80 and h<=1.32 and not frei:
   var rk := lerpf(.06,.26,(h-.80)/.52)+RADIUS*.5
   if r<rk:
    # Zu schnell oder zu weit aussen: die Scheibe schlaegt durch
    var seite := absf(q.dot(Vector3(-v.z,0,v.x).normalized())); var wucht := v.length()*(1.0+seite*3.2)
    return {art="kette",ort=p,fang=wucht<kettenhalt,v=v.rotated(Vector3.UP,signf(q.dot(Vector3(-v.z,0,v.x)))*-.5)*.42}
  if h>.55 and h<=.80:
   if r<.30 and v.y<0 and a.y-K.y>.78: return {art="rein",ort=p}
   if r<.335+RADIUS*.8 and r>.28 and vn<0: return {art="kaefig",ort=p+n*.02,v=(v-n*vn*1.35)*.55}
 return {}
static func _fallen(orte:PackedVector3Array,neig:PackedVector3Array,K:Vector3,er:Array)->void:
 var p := orte[-1]; var r := neig[-1]; var q := Vector3(p.x-K.x,0,p.z-K.z); q=(q.normalized() if q.length()>.01 else Vector3.RIGHT)*.17; var vy := 0.0; var z := Vector3(K.x+q.x,K.y+.60,K.z+q.z)
 for i in 90:
  vy-=G/TAKT; p.x=lerpf(p.x,z.x,.07); p.z=lerpf(p.z,z.z,.07); p.y=maxf(z.y,p.y+vy/TAKT*.75); r=r.lerp(Vector3(.12,1,0),.05).normalized(); orte.append(p); neig.append(r)
  if p.y==z.y and vy<-1: er.append([orte.size(),"kette_leicht",.6]); vy=0
