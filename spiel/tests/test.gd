extends SceneTree
## godot --headless --path . --script tests/test.gd
var fehler := 0
func pr(n:String,ok:bool,i:="")->void: print("ok     " if ok else "FEHLER ",n,"  ",i); if not ok: fehler+=1
func _init()->void:
 var w := Welt.new(); root.add_child(w); w.baue(); var K := w.korb_pos; var T := Vector3(0,w.boden(0,0)+1.28,-1.7); var null_wind := Vector3.ZERO
 var frei := Welt.new(); frei.hoehen=w.hoehen; frei.fn=w.fn; frei.korb_pos=K # ohne Baeume
 var weite := func(a:int,k:float,wi:Vector3)->float: var f := Flug.rechne(frei,T,a,Flug.tempo(a,k,false),0,.12,0,wi); return Vector2(f.ziel.x,f.ziel.z).length()
 var D:float=weite.call(0,1.0,null_wind); var M:float=weite.call(1,1.0,null_wind); var P:float=weite.call(2,1.0,null_wind)
 pr("Weiten Driver > Midrange > Putter",D>M and M>P and D>100 and D<190 and P>45,"%.0f %.0f %.0f"%[D,M,P])
 pr("Gegenwind verkuerzt",weite.call(0,.8,Vector3(0,0,4))<weite.call(0,.8,Vector3(0,0,-4)))
 var f0 := Flug.rechne(w,T,0,24,.1,.12,.1,null_wind); var f1 := Flug.rechne(w,T,0,24,.1,.12,.1,null_wind); pr("Gleicher Wurf, gleicher Flug",f0.orte==f1.orte)
 var li := Flug.rechne(frei,T,0,24,0,.12,-.3,null_wind); var re := Flug.rechne(frei,T,0,24,0,.12,.3,null_wind); pr("Neigung lenkt",li.ziel.x<re.ziel.x-10,"%.0f %.0f"%[li.ziel.x,re.ziel.x])
 for m in [3.0,6.0,10.0]:
  var S := Vector3(K.x+m*.2,0,K.z+m*.98); S.y=w.boden(S.x,S.z)+1.18; var r := atan2(K.x-S.x,S.z-K.z); var rein := 0; var raus := 0; var n := 0
  for k in range(2,20):
   for h in range(-2,12): n+=1; var f := Flug.rechne(w,S,2,Flug.tempo(2,k/20.0,true),r,h*.05,0,null_wind); if f.ende=="korb": rein+=1
  pr("Putt aus %d m moeglich, aber nicht sicher"%m,rein>4 and rein<n*.7,"%d von %d"%[rein,n])
 var S2 := Vector3(K.x,w.boden(K.x,K.z+4)+1.12,K.z+4); var hart := Flug.rechne(w,S2,2,24.0,0,.0,0,null_wind); pr("Zu harter Wurf bleibt nicht haengen",hart.ende!="korb",hart.ende)
 var S3 := Vector3(-14,w.boden(-14,-50)+1.2,-50); var na := Flug.rechne(w,S3,2,16.0,-1.1,.05,0,null_wind); pr("Wasser wird erkannt",na.ende=="wasser",str(na.ziel))
 # Gezielt auf 40 Staemme werfen, jeweils aus 6 m in Brusthoehe
 var holz := 0; var ziele := 0
 for c in w.baeume:
  for b in w.baeume[c]:
   if ziele>=40 or absf(b[0])>40 or b[1]>10: continue
   var S4 := Vector3(b[0],0,b[1]+6); S4.y=w.boden(S4.x,S4.z)+1.3
   if w.boden(S4.x,S4.z)<Welt.WL or absf(b[2]-S4.y)>2: continue
   ziele+=1; var f := Flug.rechne(w,S4,2,18.0,0,.03,0,null_wind)
   for e in f.ereignisse:
    if e[1]=="holz": holz+=1; break
 pr("Staemme halten die Scheibe auf",holz>=ziele*.9 and ziele==40,"%d von %d"%[holz,ziele])
 for k in [.5,.8,1.0]: print("  Wind, Kraft ",k,": Gegenwind %.0f, still %.0f, Rueckenwind %.0f"%[weite.call(0,k,Vector3(0,0,4)),weite.call(0,k,null_wind),weite.call(0,k,Vector3(0,0,-4))])
 var ass := 1e9; var n2 := 0; var gut := 0
 for a in 2:
  for k in range(12,21,2):
   for r in range(-4,12):
    for q in range(-2,4): n2+=1; var f := Flug.rechne(w,T,a,Flug.tempo(a,k/20.0,false),r*.035,.13,q*.12,null_wind); var e := Vector2(f.ziel.x-K.x,f.ziel.z-K.z).length(); ass=minf(ass,e); if e<12 and f.ende=="liegt": gut+=1
 pr("Bahn ist mit einem Wurf in Puttweite erreichbar",gut>5,"%d von %d, bester %.1f m"%[gut,n2,ass])
 var unter := 0; for p in f0.orte: if p.y<w.boden(p.x,p.z)-.05: unter+=1
 pr("Scheibe bleibt ueber dem Boden",unter==0)
 var t := Time.get_ticks_usec()
 for i in 5: Flug.rechne(w,T,0,26,.1,.13,0,null_wind)
 var ms := (Time.get_ticks_usec()-t)/5000.0; t=Time.get_ticks_usec()
 for i in 5: Flug.rechne(w,T,0,26,.1,.13,0,null_wind,12.0)
 print("Rechenzeit Wurf %.1f ms, Vorschau %.1f ms"%[ms,(Time.get_ticks_usec()-t)/5000.0])
 # Flugverhalten der Simulation
 var ende := func(a:int,v:float,ho:float,ne:float,wi:Vector3,na:float,dr:float)->Vector3: return Flug.rechne(frei,Vector3(0,w.boden(0,0)+1.28,-1.7),a,v,0,ho,ne,wi,0.0,na,dr).ziel
 pr("Langsamer Driver fadet nach links",ende.call(0,18.0,.12,0,null_wind,0,-1.0).x<-3); pr("Vorhand spiegelt die Kurve",ende.call(0,18.0,.12,0,null_wind,0,1.0).x>3)
 var fx := func(wi:Vector3)->float:
  var m := -99.0
  for p in Flug.rechne(frei,T,0,28.5,0,.12,0,wi).orte: m=maxf(m,p.x)
  return m
 pr("Gegenwind verstaerkt den Turn",fx.call(Vector3(0,0,5))>fx.call(null_wind)+3,"%.1f gegen %.1f m"%[fx.call(Vector3(0,0,5)),fx.call(null_wind)])
 pr("Hohe Nase steigt",Flug.rechne(frei,T,0,28.5,0,.12,0,null_wind,0.0,.087).hoch>Flug.rechne(frei,T,0,28.5,0,.12,0,null_wind).hoch+2)
 # Runde mit mehreren Spielern
 var ru := Runde.new([{name="A",links=false},{name="B",links=false},{name="C",links=true}],Vector3.ZERO); var ko := Vector3(0,0,-100)
 pr("Abschlag der Reihe nach",ru.naechster(ko)==0); ru.werte(0,"liegt",Vector3(0,0,-80)); var z1 := ru.naechster(ko); ru.werte(1,"liegt",Vector3(0,0,-50)); var z2 := ru.naechster(ko); ru.werte(2,"wasser",Vector3(0,0,-60)); pr("Alle schlagen ab",z1==1 and z2==2)
 pr("Wasser: Strafwurf, alte Lage, weiter dran",ru.spieler[2].strafen==1 and ru.spieler[2].lage==Vector3.ZERO and ru.naechster(ko)==2); ru.werte(2,"liegt",Vector3(0,0,-90)); pr("Weitester vom Korb wirft",ru.naechster(ko)==1)
 ru.werte(1,"korb",ko); pr("Wer eingelocht hat, setzt aus",ru.naechster(ko)==0); ru.werte(0,"korb",ko); ru.werte(2,"korb",ko); var ra := ru.rang(); pr("Rangliste teilt gleiche Plaetze",ru.naechster(ko)==-1 and ra.map(func(q): return q[0])==[1,1,3] and ra[2][1].name=="C" and Runde.zahl_wuerfe(ra[2][1])==4)
 Einst.uebernimm({"spieler":[{"name":"X","links":true},{"name":"X"},5]}); pr("Teilnehmer geladen, doppelte Namen getrennt",Einst.spieler.size()==2 and Einst.spieler[0].links and Einst.spieler[0].name!=Einst.spieler[1].name)
 # Einstellungen
 Einst.waehle("stufe",0); pr("Detailstufe setzt Einzelwerte",Einst.w.gras==0 and Einst.w.kanten==0 and Einst.w.licht==0)
 Einst.waehle("schatten",3); pr("Einzelwert ergibt Eigene",Einst.w.stufe==4 and Einst.w.gras==0); Einst.waehle("schatten",0); pr("Zurueck auf Niedrig erkannt",Einst.w.stufe==0)
 Einst.uebernimm({"aufloesung":1.0,"qualitaet":2.0,"bestwert":3.0}); pr("Datei aus 0.1 wird uebernommen",Einst.berechnet()==Vector2i(3840,2160) and Einst.w.bestwert==3)
 Einst.uebernimm({"groesse":99.0,"stufe":-4.0,"gras":"x","maus":50.0}); pr("Unsinnige Werte werden begrenzt",Einst.w.groesse==4 and Einst.w.stufe==0 and Einst.w.maus==3.0)
 var se:=func()->Array: return [w.gras.reduce(func(a,g): return a+g.multimesh.visible_instance_count,0),w.gras.reduce(func(a,g): return a+g.visibility_range_end,0.0)]
 w.grasdichte(1.0); w.sichtweite(1.0); var voll:Array=se.call(); w.grasdichte(.25); w.sichtweite(.5); var wenig:Array=se.call(); pr("Gras folgt der Einstellung",wenig[0]<voll[0]*.3 and absf(wenig[1]-voll[1]*.5)<w.gras.size(),"%d von %d Bueschel"%[wenig[0],voll[0]])
 # Jeder Punkt hat Bezeichnung, Erlaeuterung und Vorgabe, jeder Wert steht im Menue
 var da := []; var voll_ := true
 for se_ in Einst.SEITEN: for e in se_[1]: da.append(e[0]); voll_=voll_ and e[1]!="" and e[2].length()>15 and Einst.VORGABE.has(e[0]) and (Einst.WAHL.has(e[0]) or Einst.REGLER.has(e[0]))
 pr("Alle Einstellungen erlaeutert",voll_ and da.size()==Einst.VORGABE.size()-1 and Einst.VORGABE.keys().all(func(k): return k in da or k=="bestwert"),"%d Punkte"%da.size())
 pr("Regler: Vorgabe liegt im Bereich",Einst.REGLER.keys().all(func(k): return Einst.VORGABE[k]>=Einst.REGLER[k][0] and Einst.VORGABE[k]<=Einst.REGLER[k][1]))
 var f_ := func(k:String,v:float)->Dictionary: var x := Einst.VORGABE.duplicate(); x[k]=v; Flug.setze(x); return Flug.rechne(frei,T,0,Flug.tempo(0,1.0,false),0,.12,0,null_wind)
 var gl := func(k:String,v:float)->float: return (f_.call(k,v).ziel-f_.call(k,Einst.VORGABE[k]).ziel).length()
 var wi_ := []; for k in [["wurfkraft",.7],["drehung",.6],["gewicht",150.0],["seehoehe",3000.0],["waerme",-10.0]]: wi_.append("%s %.1f"%[k[0],gl.call(k[0],k[1])])
 pr("Simulationswerte veraendern den Flug",gl.call("wurfkraft",.7)>20 and gl.call("drehung",.6)>2 and gl.call("gewicht",150.0)>2 and gl.call("seehoehe",3000.0)>2 and gl.call("waerme",-10.0)>.5," m, ".join(wi_))
 var x0:Dictionary=f_.call("seehoehe",1000.0); var x3:Dictionary=f_.call("seehoehe",3000.0); var g_:Dictionary=f_.call("gewicht",150.0); print("  Kurve am Ende: 1000 m %.1f, 3000 m %.1f, 150 g %.1f, kalt %.1f"%[x0.ziel.x,x3.ziel.x,g_.ziel.x,f_.call("waerme",-10.0).ziel.x]); Flug.setze(Einst.VORGABE)
 Einst.w=Einst.VORGABE.duplicate(); pr("Vorgabe ist wertbar",Einst.wertbar()); Einst.w.gewicht=150.0; pr("Geaenderte Physik zaehlt nicht als Rekord",not Einst.wertbar()); Einst.vorgabe(2); pr("Seite zuruecksetzen",Einst.w==Einst.VORGABE)
 frei.free(); print("FEHLER: ",fehler); quit(mini(fehler,1))
