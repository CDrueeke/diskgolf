class_name Hud extends CanvasLayer
## Gesamte Oberflaeche. Entworfen fuer 1920 x 1080 und vom Fenster mitskaliert.
signal start; signal weiter; signal menue; signal geaendert
const O := Color("ff6a2e"); const DUNKEL := Color(.043,.11,.094,.88)
var fett:Font = load("res://schrift/BarlowCondensed-SemiBold.ttf"); var normal:Font = load("res://schrift/BarlowCondensed-Medium.ttf")
var wurzel := Control.new(); var seiten := {}; var bildrate := false; var lb:Label; var L := {}; var D := {}; var zeichen := Control.new(); var opt:Control; var opt_zurueck := ""; var aktuell := ""
## Laenge in Metern oder Fuss, Tempo aus m/s in km/h oder mph
static func strecke(m:float,n:=0)->String: return zahl(m*3.28084,0)+" ft" if Einst.w.einheit==1 else zahl(m,n)+" m"
static func geschw(v:float)->String: return zahl(v*2.23694)+" mph" if Einst.w.einheit==1 else zahl(v*3.6)+" km/h"
static func zahl(x:float,n:=0)->String: return String.num(x,n).pad_decimals(n).replace(".",",")
func _ready()->void:
 process_mode=PROCESS_MODE_ALWAYS; var th := Theme.new(); th.default_font=normal; th.default_font_size=30; wurzel.theme=th; wurzel.set_anchors_preset(Control.PRESET_FULL_RECT); wurzel.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(wurzel)
 zeichen.set_anchors_preset(Control.PRESET_FULL_RECT); zeichen.mouse_filter=Control.MOUSE_FILTER_IGNORE; zeichen.draw.connect(_zeichne); wurzel.add_child(zeichen)
 # --- Zielen
 var z := seite("zielen"); text(z,"Bahn 4",64,60,40,true); L.par_z=text(z,"",30,60,112); L.wurf=text(z,"",64,-60,40,true); L.abstand=text(z,"",30,-60,112); L.wind=text(z,"",30,-60,190)
 var k := kasten(z,60,-296,400,236); text(k,"Kraft",28,24,14); L.kraft=text(k,"",28,-24,14,true); L.balken=ProgressBar.new(); balken(L.balken); L.balken.position=Vector2(24,56); L.balken.size=Vector2(352,12); k.add_child(L.balken); text(k,"Neigung",28,24,78); L.neigung=text(k,"",28,-24,78,true); text(k,"Nasenwinkel (W, S)",28,24,114); L.nase=text(k,"",28,-24,114,true); text(k,"Abwurfwinkel",28,24,150); L.winkel=text(k,"",28,-24,150,true); text(k,"Technik (F)",28,24,186); L.technik=text(k,"",28,-24,186,true)
 L.wer=mitte(z,"",64,40,120,true); L.stand_r=RichTextLabel.new(); L.stand_r.bbcode_enabled=true; L.stand_r.add_theme_constant_override("outline_size",8); L.stand_r.add_theme_color_override("font_outline_color",Color(.043,.11,.094,.75)); L.stand_r.mouse_filter=Control.MOUSE_FILTER_IGNORE; L.stand_r.position=Vector2(60,180); L.stand_r.size=Vector2(560,420); z.add_child(L.stand_r)
 L.sch=[]
 for i in 3:
  var c := kasten(z,-60-(2-i)*226-206,-150,206,90); text(c,Flug.SCHEIBEN[i].name,32,20,8,true); text(c," / ".join(Flug.SCHEIBEN[i].zahlen.map(func(q): return str(q).replace("-","−"))),24,20,48); L.sch.append(c)
 L.tipp=text(z,"",26,0,-60); L.tipp.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); L.tipp.offset_left=-400; L.tipp.offset_right=400; L.tipp.offset_top=-86; L.tipp.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 # --- Flug
 var f := seite("flug"); L.weite=text(f,"",64,60,40,true); text(f,"geflogen",30,60,112); L.tempo=text(f,"",64,-60,40,true); text(f,"Tempo",30,-60,112); mitte(f,"Leertaste halten: vorspulen",26,-86,-40)
 L.gross=mitte(f,"",104,220,340,true); L.klein=mitte(f,"",40,340,400); L.hoch=text(f,"",64,60,160,true); text(f,"Höhe",30,60,232); L.wd=mitte(f,"",32,420,700)
 var u := seite("ueberflug"); text(u,"Bahn 4",64,60,40,true); L.par_u=text(u,"",30,60,112); mitte(u,"Klick: zum Abschlag",28,-90,-40)
 # --- Menue
 var m := seite("menue"); var v := ColorRect.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.mouse_filter=Control.MOUSE_FILTER_IGNORE; v.color=Color.WHITE
 var g := Gradient.new(); g.set_color(0,Color(.043,.11,.094,.9)); g.set_color(1,Color(.043,.11,.094,0)); var gt := GradientTexture2D.new(); gt.gradient=g; gt.fill_to=Vector2(.6,0); var tr := TextureRect.new(); tr.texture=gt; tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; tr.set_anchors_preset(Control.PRESET_FULL_RECT); tr.mouse_filter=Control.MOUSE_FILTER_IGNORE; m.add_child(tr)
 text(m,"Diskgolf",150,110,110,true); var y := 400
 for e in [["Runde starten",func(): spielerseite()],["Einstellungen",func(): optionen("menue")],["Beenden",func(): get_tree().quit()]]: knopf(m,e[0],110,y,e[1]); y+=86
 L.best=text(m,"",30,116,-96); text(m,"Spiegelsee, Bahn 4 · Simulation, Version 0.2",26,-60,-90)
 var p := seite("pause"); abdunkeln(p); text(p,"Pause",110,110,150,true); y=400
 for e in [["Weiter",func(): weiter.emit()],["Einstellungen",func(): optionen("pause")],["Bahn neu starten",func(): pause(false); get_tree().paused=false; start.emit()],["Hauptmenü",func(): menue.emit()]]: knopf(p,e[0],110,y,e[1]); y+=86
 var r := seite("ergebnis"); abdunkeln(r,.45); L.titel=text(r,"",150,110,130,true); L.erg=text(r,"",40,116,320); knopf(r,"Noch einmal",110,820,func(): start.emit()); knopf(r,"Hauptmenü",110,906,func(): menue.emit())
 opt=seite("optionen"); var ld := seite("laden"); var cr := ColorRect.new(); cr.color=Color("0f211c"); cr.set_anchors_preset(Control.PRESET_FULL_RECT); ld.add_child(cr); mitte(ld,"Diskgolf",150,380,560,true); mitte(ld,"Die Bahn wird angelegt …",34,580,640)
 lb=text(wurzel,"",26,-20,8,true)
func seite(n:String)->Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter=Control.MOUSE_FILTER_IGNORE; c.visible=false; wurzel.add_child(c); seiten[n]=c; return c
## Negative Positionen zaehlen vom rechten beziehungsweise unteren Rand.
func ecke(c:Control,x:float,y:float,b:float,h:float)->void:
 c.anchor_left=1.0 if x<0 else 0.0; c.anchor_right=c.anchor_left; c.anchor_top=1.0 if y<0 else 0.0; c.anchor_bottom=c.anchor_top; c.offset_left=x; c.offset_right=x+b; c.offset_top=y; c.offset_bottom=y+h
func text(p:Control,t:String,gr:int,x:float,y:float,f:=false)->Label:
 var l := Label.new(); l.text=t; l.add_theme_font_size_override("font_size",gr); if f: l.add_theme_font_override("font",fett)
 l.add_theme_color_override("font_shadow_color",Color(0,0,0,.45)); l.add_theme_constant_override("shadow_offset_y",2); l.add_theme_constant_override("shadow_offset_x",0); l.add_theme_constant_override("shadow_outline_size",6); p.add_child(l)
 if x<0: ecke(l,x-900,y,900,gr*1.2); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 else: ecke(l,x,y,1100,gr*1.2)
 return l
func mitte(p:Control,t:String,gr:int,oben:float,unten:float,f:=false)->Label:
 var l := text(p,t,gr,0,0,f); l.anchor_left=0; l.anchor_right=1; l.offset_left=0; l.offset_right=0; l.anchor_top=1.0 if oben<0 else 0.0; l.anchor_bottom=l.anchor_top; l.offset_top=oben; l.offset_bottom=unten; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; return l
func stil(c:Color,rand:=Color.TRANSPARENT)->StyleBoxFlat:
 var s := StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(9); s.set_border_width_all(3); s.border_color=rand; s.content_margin_left=20; s.content_margin_right=20; s.content_margin_top=6; s.content_margin_bottom=8; return s
func kasten(p:Control,x:float,y:float,b:float,h:float)->Panel: var k := Panel.new(); k.add_theme_stylebox_override("panel",stil(DUNKEL)); k.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.add_child(k); ecke(k,x,y,b,h); return k
func balken(b:ProgressBar)->void: b.show_percentage=false; b.max_value=1; b.step=.001; var s := stil(O); s.set_border_width_all(0); s.set_corner_radius_all(6); var h := s.duplicate(); h.bg_color=Color(1,1,1,.2); b.add_theme_stylebox_override("fill",s); b.add_theme_stylebox_override("background",h)
func abdunkeln(p:Control,a:=.72)->void: var c := ColorRect.new(); c.color=Color(.043,.11,.094,a); c.set_anchors_preset(Control.PRESET_FULL_RECT); p.add_child(c)
func knopf(p:Control,t:String,x:float,y:float,f:Callable,gr:=52)->Button:
 var b := Button.new(); b.text=t; b.alignment=HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_override("font",fett); b.add_theme_font_size_override("font_size",gr); b.add_theme_stylebox_override("normal",stil(Color.TRANSPARENT))
 for s in ["hover","pressed","hover_pressed"]: b.add_theme_stylebox_override(s,stil(O))
 b.add_theme_stylebox_override("focus",stil(Color.TRANSPARENT,O)); for s in ["font_hover_color","font_pressed_color","font_hover_pressed_color"]: b.add_theme_color_override(s,Color("190a03"))
 b.pressed.connect(f); p.add_child(b); b.position=Vector2(x,y); return b
func zeige(n:String)->void:
 L.par_z.text="Par 3, "+strecke(97); L.par_u.text="Par 3, %s, %s Gefälle"%[strecke(97),strecke(6)]; aktuell=n; for k in seiten: seiten[k].visible=k==n
 L.gross.text=""; L.klein.text=""; L.wd.text=""; L.wer.text=""; D={}; zeichen.queue_redraw(); if n=="menue": L.best.text="Bahnrekord: %d Würfe"%Einst.w.bestwert if Einst.w.bestwert>0 else ""
func laden(an:bool)->void: zeige("laden" if an else "menue")
var vor_pause := ""
func pause(an:bool)->void:
 if an: vor_pause=aktuell; for k in seiten: seiten[k].visible=k=="pause"
 else: for k in seiten: seiten[k].visible=k==vor_pause
 zeichen.visible=not an
func meldung(a:String,b:String)->void: L.gross.text=a; L.klein.text=b
static func grad(x:float)->String: return ("%d°"%roundi(x)).replace("-","−")
func wechsel(q:Dictionary)->void:
 L.wer.text="%s wirft"%q.name; L.wer.add_theme_color_override("font_color",q.farbe); var t:String=L.wer.text
 get_tree().create_timer(3.0,false).timeout.connect(func(): if L.wer.text==t: L.wer.text="")
func wurfdaten(f:Dictionary,seite_:float)->void:
 L.wd.text="Abwurf %s, %d U/min\nScheitel %s über der Hand, Flugzeit %s s\n%s nach %s versetzt"%[geschw(f.v0),roundi(f.umdrehungen/10)*10,strecke(maxf(f.hoch,0),1),zahl(f.zeit,1),strecke(absf(seite_),1),"rechts" if seite_>0 else "links"]
static func par_name(s:int,par:int)->String: return "Ass" if s==1 else {-1:"Birdie",0:"Par",1:"Bogey",2:"Doppelbogey"}.get(s-par,"%d über Par"%(s-par))
func ergebnis(r:Runde,par:int,best:int,neu:bool)->void:
 zeige("ergebnis"); var l := r.rang(); var t := []; var n := l.filter(func(q): return q[0]==1).size()
 L.titel.text=par_name(Runde.zahl_wuerfe(l[0][1]),par) if l.size()==1 else ("Gleichstand" if n>1 else "%s gewinnt"%l[0][1].name)
 for q in l:
  var p:Dictionary=q[1]; var s := Runde.zahl_wuerfe(p); var z := "" if l.size()==1 else "%d. %s: "%[q[0],p.name]
  z+="%d %s, %s"%[s,"Wurf" if s==1 else "Würfe",par_name(s,par)]
  if p.strafen>0: z+=", davon %d Strafe"%p.strafen
  if p.weiteste>0: z+=", weitester Wurf %s"%strecke(p.weiteste)
  t.append(z)
 if not Einst.wertbar(): t.append("Ohne Bahnrekord, weil die Simulation nicht auf Vorgabe steht")
 t.append("Neuer Bahnrekord" if neu else ("Bahnrekord: %d Würfe"%best if best>0 else "")); L.erg.text="\n".join(t)
# ---------- Teilnehmer
func spielerseite()->void:
 var c:Control=seiten.spieler if seiten.has("spieler") else seite("spieler"); for k in c.get_children(): c.remove_child(k); k.queue_free()
 zeige("spieler"); abdunkeln(c,.8); text(c,"Teilnehmer",80,110,40,true); text(c,"Alle werfen nacheinander an diesem Rechner. Am Abschlag der Reihe nach, danach wirft, wer am weitesten vom Korb liegt.",28,116,150); var y := 220.0
 for i in Einst.spieler.size():
  var q:Dictionary=Einst.spieler[i]; var f := ColorRect.new(); f.color=Runde.FARBEN[i]; f.position=Vector2(116,y+10); f.size=Vector2(12,40); c.add_child(f)
  var e := LineEdit.new(); e.text=q.name; e.max_length=14; e.position=Vector2(150,y); e.size=Vector2(420,60); e.add_theme_font_size_override("font_size",34); e.add_theme_stylebox_override("normal",stil(Color(1,1,1,.09))); e.add_theme_stylebox_override("focus",stil(Color.TRANSPARENT,O)); e.text_changed.connect(func(t:String): q.name=t.strip_edges()); c.add_child(e)
  var b := knopf(c,"Linkshänder" if q.links else "Rechtshänder",590,y,func(): q.links=not q.links; spielerseite.call_deferred(),32); b.add_theme_stylebox_override("normal",stil(Color(1,1,1,.09)))
  if Einst.spieler.size()>1: knopf(c,"Entfernen",830,y,func(): Einst.spieler.remove_at(i); spielerseite.call_deferred(),32)
  y+=72
 if Einst.spieler.size()<Runde.MAX: knopf(c,"Teilnehmer hinzufügen",130,y+4,func(): Einst.spieler.append({name="",links=false}); Einst.benenne(); spielerseite.call_deferred(),34)
 knopf(c,"Zum Abschlag",96,900,func(): Einst.benenne(); Einst.sichere(); start.emit(),52); knopf(c,"Zurück",500,900,func(): Einst.benenne(); menue.emit(),52)
func daten(d:Dictionary)->void:
 D=d
 if d.has("kraft"):
  L.wurf.text="%d. Wurf"%d.wurf; L.abstand.text="%s zum Korb"%strecke(d.abstand,1 if d.abstand<20 else 0); L.kraft.text="%d %%"%roundi(d.kraft*100); L.balken.value=d.kraft; L.neigung.text="flach" if d.neigung==0 else "%d° %s"%[absi(roundi(d.neigung)),"rechts" if d.neigung>0 else "links"]
  L.nase.text=grad(d.nase); L.winkel.text=grad(rad_to_deg(d.hoehe)); L.technik.text=d.technik; var t := ""
  if d.runde.spieler.size()>1:
   for i in d.runde.spieler.size(): var q:Dictionary=d.runde.spieler[i]; t+="[color=#%s]●[/color] %s%s  %s[/color]\n"%[q.farbe.to_html(false),"[color=#ffffff]" if i==d.dran else "[color=#ffffffd0]",q.name.replace("[","("),"%d, eingelocht"%Runde.zahl_wuerfe(q) if q.fertig else "%d, %s"%[Runde.zahl_wuerfe(q),strecke(Runde.weg(q.lage,d.ziel))]]
  if L.stand_r.text!=t: L.stand_r.text=t
  var s:float=d.wind.length(); L.wind.text="" if Einst.w.windpfeil==0 else "Windstill" if s<.5 else "Wind %s"%(geschw(s) if Einst.w.einheit==1 else zahl(s,1)+" m/s"); L.tipp.text="Loslassen wirft, rechte Maustaste bricht ab" if d.zieht else "Linke Maustaste halten und zurückziehen"
  for i in 3: L.sch[i].add_theme_stylebox_override("panel",stil(DUNKEL,O if i==d.art else Color.TRANSPARENT))
 else: L.weite.text=strecke(d.weite); L.tempo.text=geschw(d.tempo/3.6); L.hoch.text=strecke(maxf(d.hoch,0),1)
 zeichen.queue_redraw()
func _zeichne()->void:
 if not D.has("korb"): return
 var k:Vector2=D.korb*(wurzel.size/Vector2(get_viewport().get_visible_rect().size))
 if k.x>0 and k.y>0 and D.abstand>6 and Einst.w.marke==1: zeichen.draw_colored_polygon(PackedVector2Array([k,k+Vector2(-11,-18),k+Vector2(11,-18)]),Color.WHITE); zeichen.draw_string(fett,k+Vector2(-80,-28),strecke(D.abstand),HORIZONTAL_ALIGNMENT_CENTER,160,28,Color.WHITE)
 if D.wind.length()>=.5 and Einst.w.windpfeil==1:
  # Windpfeil relativ zur Blickrichtung: nach oben heisst Rueckenwind
  var a:float=atan2(D.wind.x,-D.wind.z)-D.richtung; var c := Vector2(wurzel.size.x-90,290); var r := Vector2(sin(a),-cos(a)); var q := r.orthogonal()
  zeichen.draw_circle(c,42,Color(.043,.11,.094,.7)); zeichen.draw_line(c-r*26,c+r*12,Color.WHITE,5,true); zeichen.draw_colored_polygon(PackedVector2Array([c+r*30,c+r*8+q*13,c+r*8-q*13]),Color.WHITE)
func _process(_d:float)->void: lb.text="%d Bilder/s, %s"%[Engine.get_frames_per_second(),"%d × %d"%[Einst.berechnet().x,Einst.berechnet().y]] if bildrate else ""
func _input(e:InputEvent)->void:
 if e.is_action_pressed("ui_cancel"):
  if opt.visible: _opt_zu(); get_viewport().set_input_as_handled()
  elif aktuell=="spieler": Einst.benenne(); menue.emit(); get_viewport().set_input_as_handled()
  elif seiten.pause.visible: weiter.emit(); get_viewport().set_input_as_handled()
# ---------- Einstellungen
func _opt_zu()->void: Einst.sichere(); opt.visible=false; seiten[opt_zurueck].visible=true
var opt_seite := 0
var opt_info := ""; var info_t:Label; var info_x:Label
func optionen(zurueck:String)->void:
 opt_zurueck=zurueck; seiten[zurueck].visible=false; opt.visible=true; for c in opt.get_children(): opt.remove_child(c); c.queue_free()
 abdunkeln(opt,.8); text(opt,"Einstellungen",80,110,40,true); var y := 172.0
 reihe("",Einst.SEITEN.map(func(q): return q[0]),opt_seite,y,func(i:int): opt_seite=i; opt_info=""); y+=84
 var k := kasten(opt,1260,256,600,440); info_t=text(k,"",40,32,24,true); info_x=text(k,"",30,32,88); info_x.size=Vector2(536,330); info_x.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var erste := ""
 for z in Einst.SEITEN[opt_seite][1]:
  if erste=="": erste=z[0]
  if z[0]=="stufe": y+=14
  var f := Control.new(); f.position=Vector2(96,y); f.size=Vector2(1140,54); opt.add_child(f); f.mouse_entered.connect(_erklaere.bind(z[0]))
  if Einst.WAHL.has(z[0]): reihe(z[1],Einst.WAHL[z[0]],Einst.w[z[0]],y,func(i:int): Einst.waehle(z[0],i); geaendert.emit(),z[0])
  else: _regler(z[1],z[0],y)
  y+=56
 L.stand=text(opt,"",26,116,y+4) if opt_seite==0 else null; _stand(); _erklaere(opt_info if opt_info!="" else erste)
 knopf(opt,"Zurück",96,978,_opt_zu,44); knopf(opt,"Seite auf Vorgabe",330,978,func(): Einst.vorgabe(opt_seite); geaendert.emit(); optionen.call_deferred(opt_zurueck),44)
## Zeigt die Erlaeuterung zu einem Punkt samt Vorgabewert.
func _erklaere(k:String)->void:
 opt_info=k
 for z in Einst.SEITEN[opt_seite][1]:
  if z[0]!=k: continue
  var v := ""; if Einst.WAHL.has(k): v=Einst.WAHL[k][Einst.VORGABE[k]]
  else: var alt:float=Einst.w[k]; Einst.w[k]=Einst.VORGABE[k]; v=Einst.anzeige(k); Einst.w[k]=alt
  info_t.text=z[1]; info_x.text=z[2]+"\n\nVorgabe: "+v
func _regler(t:String,k:String,y:float)->void:
 text(opt,t,32,116,y+6); var q:Array=Einst.REGLER[k]; var s := HSlider.new(); s.min_value=q[0]; s.max_value=q[1]; s.step=q[2]; s.value=Einst.w[k]; s.position=Vector2(620,y+8); s.size=Vector2(400,36); opt.add_child(s)
 var l := text(opt,Einst.anzeige(k),30,1044,y+7,true); s.mouse_entered.connect(_erklaere.bind(k)); s.focus_entered.connect(_erklaere.bind(k))
 s.value_changed.connect(func(v:float): Einst.w[k]=v; l.text=Einst.anzeige(k); geaendert.emit())
## Eine Zeile mit Auswahlknoepfen. Nach der Wahl wird die Seite neu aufgebaut, weil Detailgrad und Einzelwerte zusammenhaengen.
func reihe(t:String,namen:Array,an:int,y:float,f:Callable,k:="")->void:
 if t!="": text(opt,t,32,116,y+6)
 var x := 620.0 if t!="" else 110.0
 for i in namen.size():
  var b := knopf(opt,namen[i],x,y,func(): f.call(i); optionen.call_deferred(opt_zurueck),30 if namen.size()<5 or t=="" else 28); b.add_theme_stylebox_override("normal",stil(O if i==an else Color(1,1,1,.09)))
  if i==an: b.add_theme_color_override("font_color",Color("190a03"))
  if k!="": b.mouse_entered.connect(_erklaere.bind(k)); b.focus_entered.connect(_erklaere.bind(k))
  x+=b.get_combined_minimum_size().x+10
func _stand()->void:
 if L.stand==null: return
 var b := Einst.berechnet(); var z:Vector2i=Einst.ZIEL[Einst.w.groesse]; L.stand.text="3D-Bild wird in %d × %d berechnet%s"%[b.x,b.y,"" if b==z else " und auf %d × %d hochskaliert"%[z.x,z.y]]
