class_name Einst extends RefCounted
## Gespeicherte Einstellungen und ihre Anwendung auf Fenster und Grafik.
const DATEI := "user://einstellungen.json"
const ZIEL := [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
## Auswahlpunkte mit ihren Bezeichnungen, der gespeicherte Wert ist die Stelle in der Liste.
const WAHL := {groesse=["HD","HD+","Full HD","WQHD","4K"],skalierung=["Aus","Qualität","Leistung"],fenster=["Vollbild","Fenster"],bildrate=["60","120","Aus"],
 stufe=["Niedrig","Mittel","Hoch","Ultra","Eigene"],gras=["Wenig","Mittel","Viel","Voll"],weite=["Kurz","Mittel","Weit","Sehr weit"],schatten=["Niedrig","Mittel","Hoch","Ultra"],
 licht=["Aus","Einfach","Voll"],spiegel=["Aus","An"],kanten=["Aus","2×","4×","8×"],textur=["2×","4×","8×","16×"],hilfe=["Ganz","Halb","Realistisch"],
 windart=["Zufällig","Fest"],windher=["Zufall","Vorn","Hinten","Links","Rechts"],voegel=["Keine","Wenige","Viele"],flugzeuge=["Keine","Selten","Häufig"],
 kette=["Streng","Normal","Nachsichtig"],umkehr=["Normal","Umgekehrt"],einheit=["Meter, km/h","Fuß, mph"],marke=["Aus","An"],windpfeil=["Aus","An"],daten=["Aus","An"],fahrt=["Aus","An"]}
## Regler: kleinster und groesster Wert, Schritt, Anzeige (%s wird ersetzt), Faktor und Nachkommastellen der Anzeige.
const REGLER := {wind=[0.0,12.0,.5,"%s m/s",1,1],boeen=[0.0,.6,.05,"%s %%",100,0],pflanzen=[0.0,2.0,.1,"%s %%",100,0],helligkeit=[.6,1.5,.05,"%s %%",100,0],dunst=[0.0,4.0,.1,"%s %%",100,0],
 seehoehe=[0.0,3000.0,50.0,"%s m",1,0],waerme=[-10.0,40.0,1.0,"%s °C",1,0],gewicht=[140.0,180.0,1.0,"%s g",1,0],wurfkraft=[.6,1.2,.01,"%s %%",100,0],drehung=[.5,1.5,.05,"%s %%",100,0],streuung=[0.0,2.0,.1,"%s %%",100,0],
 maus=[.2,3.0,.05,"%s %%",100,0],zugweg=[200.0,900.0,10.0,"%s Punkte",1,0],kippen=[.3,2.5,.1,"%s %%",100,0],sichtfeld=[40.0,75.0,1.0,"%s°",1,0],abstand=[2.0,9.0,.1,"%s m",1,1],
 laut=[0.0,1.0,.05,"%s %%",100,0],laut_natur=[0.0,1.0,.05,"%s %%",100,0],laut_wurf=[0.0,1.0,.05,"%s %%",100,0]}
## Seiten des Einstellungsmenues: Schluessel, Bezeichnung, Erlaeuterung.
const SEITEN := [["Grafik",[
 ["groesse","Auflösung","So groß wird das Bild ausgegeben: 1280 × 720, 1600 × 900, 1920 × 1080, 2560 × 1440 oder 3840 × 2160. Mehr Bildpunkte zeigen feinere Blätter und Gräser, kosten aber am meisten Leistung."],
 ["skalierung","Hochskalierung","Berechnet die Landschaft kleiner und vergrößert sie mit FSR 2. Qualität rechnet mit zwei Dritteln der Kantenlänge, Leistung mit der Hälfte. Der einfachste Weg zu mehr Bildern pro Sekunde, vor allem in 4K."],
 ["fenster","Fenster","Vollbild nutzt den ganzen Bildschirm. Im Fenster bleibt die Auflösung gleich, das Bild wird passend verkleinert. F11 wechselt jederzeit."],
 ["bildrate","Bildrate begrenzen","Höchstzahl der Bilder pro Sekunde. Eine Grenze hält Grafikkarte und Lüfter ruhig. Unabhängig davon wird das Bild mit dem Monitor abgeglichen."],
 ["stufe","Detailgrad","Setzt alle folgenden Punkte auf einmal. Wer einen davon einzeln ändert, landet bei „Eigene“."],
 ["gras","Grasdichte","Anteil der Grasbüschel: 25, 50, 75 oder 100 Prozent. Wirkt nur auf das Aussehen, nicht auf die Scheibe."],
 ["weite","Sichtweite Details","Entfernung, bis zu der Gras, Unterholz und fein ausgearbeitete Bäume gezeichnet werden. Dahinter stehen vereinfachte Bäume."],
 ["schatten","Schatten","Schärfe und Reichweite der Sonnenschatten, von 70 bis 200 m."],
 ["licht","Umgebungslicht","Dunkelt Ecken und Bodennähe natürlich ab. Voll rechnet zusätzlich farbiges Streulicht von Flächen in der Nähe mit."],
 ["spiegel","Spiegelungen","Wald und Berge spiegeln sich im See. Ausgeschaltet spiegelt das Wasser nur den Himmel."],
 ["kanten","Kantenglättung","Glättet Treppenstufen an Ästen und Gras. Bei eingeschalteter Hochskalierung übernimmt FSR 2 diese Aufgabe, dann ist der Punkt ohne Wirkung."],
 ["textur","Texturschärfe","Schärfe von Boden und Abschlag bei flachem Blick. Kostet kaum Leistung."]]],
["Umgebung",[
 ["windart","Windvorgabe","Zufällig würfelt in jeder Runde einen Wind bis zur eingestellten Stärke. Fest nimmt genau diese Stärke. Gilt ab der nächsten Runde."],
 ["wind","Windstärke","Höchste oder feste Windstärke. 3 m/s bewegt Blätter, ab 8 m/s wird ein Driver schwer zu kontrollieren. Gilt ab der nächsten Runde."],
 ["windher","Windrichtung","Woher der Wind am Abschlag kommt. Wind von vorn lässt die Scheibe steigen und nach rechts drehen, Wind von hinten drückt sie nach unten. Gilt ab der nächsten Runde."],
 ["boeen","Böen","So stark schwankt der Wind von Wurf zu Wurf. Die Anzeige zeigt immer den Wind, mit dem gerechnet wird."],
 ["pflanzen","Bewegung der Pflanzen","Wie stark Äste, Gras und Wellen auf den Wind reagieren. Wirkt nur auf das Aussehen."],
 ["voegel","Vögel","Wenige zeigt kreisende Greifvögel, Viele zusätzlich einen Schwarm über dem See."],
 ["flugzeuge","Flugzeuge","Wie oft ein Flugzeug mit Kondensstreifen über die Berge zieht."],
 ["helligkeit","Helligkeit","Belichtung der Landschaft. 100 Prozent entspricht einem sonnigen Tag."],
 ["dunst","Dunst","Trübung der Luft. Mehr Dunst lässt Berge und fernen Wald verblassen."]]],
["Simulation",[
 ["hilfe","Flugvorschau","Ganz zeigt die berechnete Flugbahn beim Zielen, Halb nur ihren Anfang. Realistisch zeigt keine Linie, und jeder Wurf streut wie bei einer echten Hand."],
 ["streuung","Streuung","Größe der zufälligen Abweichung bei Richtung, Höhe, Neigung und Tempo. Wirkt nur bei „Realistisch“. 0 Prozent wirft genau wie gezielt."],
 ["wurfkraft","Wurfkraft","Abwurftempo bei vollem Zug. 100 Prozent sind beim Driver 103 km/h, ein geübter Freizeitwerfer. Anfänger liegen bei etwa 70 Prozent."],
 ["drehung","Drehzahl","Wie schnell sich die Scheibe dreht. Viel Drehung hält sie stabil, wenig lässt sie stärker abkippen."],
 ["gewicht","Scheibengewicht","Leichte Scheiben sind anfälliger für Wind und drehen stärker, schwere fliegen ruhiger. Im Wettkampf üblich sind 165 bis 175 g."],
 ["seehoehe","Höhe über dem Meer","Oben ist die Luft dünner: weniger Auftrieb und weniger Widerstand, die Scheibe kippt früher nach links ab. Der Spiegelsee liegt auf 1000 m."],
 ["waerme","Lufttemperatur","Kalte Luft ist dichter als warme. Sie bremst und trägt die Scheibe stärker."],
 ["kette","Ketten im Korb","Wie sicher die Ketten halten. Streng wirft schnelle und außen treffende Scheiben eher wieder aus."]]],
["Steuerung",[
 ["maus","Mausempfindlichkeit","Tempo beim Zielen und beim Ziehen."],
 ["zugweg","Weg bis volle Kraft","So weit muss die Maus zurückgezogen werden, bis 100 Prozent Kraft erreicht sind. Ein längerer Weg erlaubt feinere Dosierung."],
 ["kippen","Empfindlichkeit Neigung","Wie stark seitliches Ziehen die Scheibe neigt. Bei 100 Prozent bringen 100 Punkte 9 Grad."],
 ["umkehr","Zielen auf und ab","Umgekehrt: Maus nach vorn senkt den Abwurf, Maus zurück hebt ihn."],
 ["sichtfeld","Sichtfeld beim Zielen","Bildwinkel vom Abschlag und von der Bahn. Kleine Werte holen den Korb heran, große zeigen mehr Umgebung. Beim Putten ist das Bild 10 Grad enger."],
 ["abstand","Kameraabstand im Flug","So weit folgt die Kamera hinter der fliegenden Scheibe."],
 ["fahrt","Kameraflug zu Beginn","Zeigt vor dem ersten Wurf die Bahn vom Korb zum Abschlag. Die mittlere Maustaste startet ihn jederzeit."]]],
["Anzeige und Ton",[
 ["einheit","Einheiten","Entfernungen und Tempo in Metern und km/h oder in Fuß und Meilen pro Stunde."],
 ["marke","Korbmarke","Pfeil mit Entfernung über dem Korb."],
 ["windpfeil","Windanzeige","Pfeil und Windstärke oben rechts. Ausgeschaltet muss der Wind an Gras und Bäumen abgelesen werden."],
 ["daten","Wurfdaten","Nach jedem Wurf Abwurftempo, Drehzahl, Scheitelhöhe, Flugzeit und seitlicher Versatz."],
 ["laut","Gesamtlautstärke","Alle Töne zusammen."],
 ["laut_natur","Natur","Vogelstimmen, Wind und Wasser im Hintergrund."],
 ["laut_wurf","Wurf und Aufprall","Scheibe im Flug, Bäume, Boden und Ketten."]]]]
## Was die Detailstufen Niedrig bis Ultra im Einzelnen setzen.
const STUFEN := [{gras=0,weite=0,schatten=0,licht=0,spiegel=0,kanten=0,textur=1},{gras=1,weite=1,schatten=1,licht=1,spiegel=0,kanten=1,textur=2},{gras=2,weite=2,schatten=2,licht=2,spiegel=1,kanten=2,textur=3},{gras=3,weite=3,schatten=3,licht=2,spiegel=1,kanten=3,textur=3}]
const VORGABE := {groesse=2,skalierung=0,fenster=0,bildrate=0,stufe=2,gras=2,weite=2,schatten=2,licht=2,spiegel=1,kanten=2,textur=3,
 windart=0,wind=5.0,windher=0,boeen=.25,pflanzen=1.0,voegel=2,flugzeuge=1,helligkeit=1.0,dunst=1.0,
 hilfe=2,streuung=1.0,wurfkraft=1.0,drehung=1.0,gewicht=175.0,seehoehe=1000.0,waerme=15.0,kette=1,
 maus=1.0,zugweg=420.0,kippen=1.0,umkehr=0,sichtfeld=52.0,abstand=3.5,fahrt=1,
 einheit=0,marke=1,windpfeil=1,daten=1,laut=.8,laut_natur=.6,laut_wurf=1.0,bestwert=0}
static var w := VORGABE.duplicate()
## Ein Bahnrekord zaehlt nur, wenn Scheibe, Wurf und Korb den Vorgaben entsprechen.
static func wertbar()->bool: return ["streuung","wurfkraft","drehung","gewicht","seehoehe","waerme","kette"].all(func(k): return w[k]==VORGABE[k])
## Setzt eine Seite des Menues auf die Vorgaben zurueck.
static func vorgabe(seite:int)->void:
 for e in SEITEN[seite][1]: w[e[0]]=VORGABE[e[0]]
static func anzeige(k:String)->String:
 var r:Array=REGLER[k]; return (r[3]%String.num(w[k]*r[4],r[5]).pad_decimals(r[5])).replace(".",",").replace("-","−")
## Teilnehmer der naechsten Runde.
static var spieler := [{name="Spieler 1",links=false}]
## Setzt einen Auswahlpunkt. Eine Stufe zieht die Einzelwerte mit, ein Einzelwert sucht die passende Stufe oder "Eigene".
static func waehle(k:String,i:int)->void:
 w[k]=i
 if k=="stufe" and i<STUFEN.size(): w.merge(STUFEN[i],true)
 elif k!="stufe" and STUFEN[0].has(k):
  w.stufe=STUFEN.size()
  for s in STUFEN.size(): if STUFEN[s].keys().all(func(e): return w[e]==STUFEN[s][e]): w.stufe=s
static func lade()->void:
 if not FileAccess.file_exists(DATEI): return
 uebernimm(JSON.parse_string(FileAccess.get_file_as_string(DATEI)))
static func uebernimm(j:Variant)->void:
 if not j is Dictionary: return
 for k in w: if j.has(k) and (j[k] is float or j[k] is int): w[k]=float(j[k]) if w[k] is float else int(j[k])
 if not j.has("groesse") and j.get("aufloesung") is float: w.groesse=4 if j.aufloesung>=1 else 2; w.hilfe=2 # Datei aus Version 0.1
 for k in WAHL: w[k]=clampi(w[k],0,WAHL[k].size()-1)
 if j.get("spieler") is Array:
  var l := []
  for q in j.spieler: if q is Dictionary and l.size()<Runde.MAX: l.append({name=str(q.get("name","")).strip_edges().left(14),links=q.get("links") is bool and q.links})
  if l.size()>0: spieler=l
 for k in REGLER: w[k]=clampf(w[k],REGLER[k][0],REGLER[k][1])
 benenne(); w.bestwert=maxi(w.bestwert,0)
## Leere oder doppelte Namen ersetzen.
static func benenne()->void:
 var da := []
 for i in spieler.size():
  var n:String=spieler[i].name; var k := i+1
  while n=="" or n in da: n="Spieler %d"%k; k+=1
  spieler[i].name=n; da.append(n)
static func sichere()->void:
 var f := FileAccess.open(DATEI,FileAccess.WRITE); if f: f.store_string(JSON.stringify(w.merged({spieler=spieler})))
static func berechnet()->Vector2i: return Vector2i(Vector2(ZIEL[w.groesse])/[1.0,1.5,2.0][w.skalierung])
static var _fenster := []
static func anwenden(fe:Window,welt:Welt)->void:
 for q in [["Master","laut"],["Natur","laut_natur"],["Wurf","laut_wurf"]]:
  var i := AudioServer.get_bus_index(q[0]); if i>=0: AudioServer.set_bus_volume_db(i,linear_to_db(maxf(w[q[1]],.0001)))
 Flug.setze(w)
 if welt.leben: welt.leben.stelle(w.voegel,w.flugzeuge)
 if welt.umgebung: welt.umgebung.tonemap_exposure=1.32*w.helligkeit; welt.umgebung.fog_density=.0009*w.dunst
 if DisplayServer.get_name()=="headless": return
 var test := not OS.get_cmdline_user_args().is_empty(); var z:Vector2i=ZIEL[w.groesse]
 if not test and _fenster!=[w.groesse,w.fenster]:
  _fenster=[w.groesse,w.fenster]
  if w.fenster==0: fe.mode=Window.MODE_FULLSCREEN
  else:
   fe.mode=Window.MODE_WINDOWED; var r := DisplayServer.screen_get_usable_rect(fe.current_screen); var g := Vector2(z)*minf(1.0,minf(r.size.x*.95/z.x,r.size.y*.92/z.y)); fe.size=Vector2i(g); fe.position=r.position+(r.size-fe.size)/2
 # Die 3D-Szene wird unabhaengig von der Bildschirmgroesse in der gewaehlten Aufloesung berechnet.
 var s := .25 if test else clampf(float(berechnet().y)/maxf(fe.size.y,1),.25,2.0); # Fotomodus stellt selbst um
 fe.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR2 if s<.99 else Viewport.SCALING_3D_MODE_BILINEAR; fe.scaling_3d_scale=s
 # FSR2 glaettet Kanten selbst
 fe.msaa_3d=Viewport.MSAA_DISABLED if s<.99 else [Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_8X][w.kanten]
 fe.anisotropic_filtering_level=[Viewport.ANISOTROPY_2X,Viewport.ANISOTROPY_4X,Viewport.ANISOTROPY_8X,Viewport.ANISOTROPY_16X][w.textur]
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED); Engine.max_fps=[60,120,0][w.bildrate]
 RenderingServer.directional_shadow_atlas_set_size([2048,4096,4096,8192][w.schatten],true)
 RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD,RenderingServer.SHADOW_QUALITY_SOFT_LOW,RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,RenderingServer.SHADOW_QUALITY_SOFT_HIGH][w.schatten])
 if welt.umgebung:
  var e := welt.umgebung; e.ssao_enabled=w.licht>0; e.ssil_enabled=w.licht>1; welt.spiegel.visible=w.spiegel>0; welt.sonne.directional_shadow_max_distance=[70.0,110.0,150.0,200.0][w.schatten]
  welt.grasdichte([.25,.5,.75,1.0][w.gras]); welt.sichtweite([.5,.75,1.0,1.6][w.weite])
