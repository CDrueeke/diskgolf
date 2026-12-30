extends Node
## Spielt die Bahn selbst und legt Bildschirmfotos ab: -- --fotos <ordner>
var s:Node; var o:String
func maus(k:int,an:bool)->void: var e := InputEventMouseButton.new(); e.button_index=k; e.pressed=an; s._unhandled_input(e)
func ziehe(v:Vector2)->void: var e := InputEventMouseMotion.new(); e.relative=v; s._unhandled_input(e)
func foto(n:String)->void:
 if OS.get_cmdline_user_args().size()>2 and not n.left(1) in OS.get_cmdline_user_args()[2]: return
 s.set_process(false); RenderingServer.render_loop_enabled=true
 for i in 2: await get_tree().process_frame
 await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(o+"/"+n+".png"); print(n," ",Time.get_ticks_msec()); RenderingServer.render_loop_enabled=false; s.set_process(true)
func warte(z:int)->void: while s.zustand!=z: await get_tree().process_frame
func _ready()->void:
 RenderingServer.render_loop_enabled=false; s=get_parent(); o=OS.get_cmdline_user_args()[1]; var w := get_window()
 if OS.get_cmdline_user_args().size()>3: Einst.waehle("stufe",int(OS.get_cmdline_user_args()[3])); Einst.anwenden(w,s.welt) # vierte Angabe: Detailstufe 0 bis 3
 w.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR; w.scaling_3d_scale=1.0; w.msaa_3d=Viewport.MSAA_DISABLED; s.welt.umgebung.ssil_enabled=false; Einst.w.bestwert=0; Einst.w.hilfe=1
 await get_tree().create_timer(.3).timeout; await foto("1_menue")
 s.hud.optionen("menue"); await foto("2_optionen")
 for i in range(1,5): s.hud.opt_seite=i; s.hud.opt_info=""; s.hud.optionen("menue"); await foto("2_optionen_%d"%i)
 s.hud._opt_zu()
 # Freie Blicke: Waldrand, Ufer, Korb (Ziffer 9)
 if OS.get_cmdline_user_args().size()>2 and "9" in OS.get_cmdline_user_args()[2]:
  s.hud.visible=false
  for b in [["wald",Vector3(15,1.6,-22),Vector3(24,.6,-34)],["ufer",Vector3(-19,1.5,-52),Vector3(-34,0,-80)],["korb",Vector3(-3,1.5,-86),Vector3(8,1.4,-103)]]:
   var p:Vector3=b[1]; p.y+=s.welt.boden(p.x,p.z); var q:Vector3=b[2]; q.y+=s.welt.boden(q.x,q.z); s.set_process(false); s.kam.look_at_from_position(p,q); await foto("9_"+b[0]); s.set_process(false)
  s.hud.visible=true; s.set_process(true)
 # Teilnehmer und Mehrspielerstand (Ziffer 2)
 if OS.get_cmdline_user_args().size()>2 and OS.get_cmdline_user_args()[2]=="2":
  Einst.spieler=[{name="Anna",links=false},{name="Ben",links=true},{name="Chris",links=false},{name="Dana",links=false},{name="Eli",links=false},{name="Finn",links=false},{name="Gita",links=true},{name="Hugo",links=false}]; s.hud.spielerseite(); await foto("2_teilnehmer"); s.neue_runde()
  s.runde.werte(0,"liegt",Vector3(4,0,-60)); s.runde.werte(1,"liegt",Vector3(2,0,-41)); s.runde.werte(2,"wasser",Vector3.ZERO); for i in range(3,8): s.runde.werte(i,"liegt",Vector3(i-3.0,0,-8.0-i*3))
  s.dran=s.runde.naechster(s.welt.korb_pos); s._hole(); s.zielen(); s.hud.wechsel(s.runde.spieler[s.dran]); await get_tree().create_timer(.4).timeout; await foto("2_dran")
  for i in 8: s.runde.werte(i,"korb",Vector3.ZERO)
  s.hud.ergebnis(s.runde,3,2,false); await foto("2_rangliste")
 if OS.get_cmdline_user_args().size()>2 and OS.get_cmdline_user_args()[2] in ["2","9","19"]: get_tree().quit(); return
 s.neue_runde(); s.wind=Vector3(1.5,0,-2); s.zielen(); maus(MOUSE_BUTTON_LEFT,true); ziehe(Vector2(90,330)); await get_tree().create_timer(.4).timeout; await foto("3_zielen")
 maus(MOUSE_BUTTON_LEFT,false); while s.bild<130: await get_tree().process_frame
 await foto("4_flug"); await warte(s.Z.PAUSE_NACH_FLUG); print("Wurf 1: ",s.wurf.ende," ",s.wurf.ziel); await foto("5_landung"); await warte(s.Z.ZIELEN)
 # Putt aus 6 m: passende Kraft suchen und mit der Maus werfen
 var K:Vector3=s.welt.korb_pos; Einst.w.hilfe=1; s.lage=Vector3(K.x+2,s.welt.boden(K.x+2,K.z+5.6),K.z+5.6); s.runde.spieler[s.dran].lage=s.lage; s.wind=Vector3.ZERO; s.zielen()
 var treffer := -1.0
 for h in range(2,16):
  for k in range(4,42):
   if treffer<0: s.hoehe=h*.04; var f := Flug.rechne(s.welt,s.abwurf(),2,Flug.tempo(2,k/42.0,true),s.richtung,s.hoehe,0,s.wind); if f.ende=="korb": treffer=k*10.0
 print("Putt mit Zug ",treffer," Hoehe ",s.hoehe); var e := InputEventMouseMotion.new(); maus(MOUSE_BUTTON_LEFT,true); ziehe(Vector2(0,treffer)); await get_tree().create_timer(.4).timeout; await foto("6_putt")
 maus(MOUSE_BUTTON_LEFT,false)
 while s.naechstes<1 and s.zustand==s.Z.FLUG: await get_tree().process_frame
 await foto("7_kette"); await warte(s.Z.FERTIG); print("Ergebnis ",s.runde.spieler[0].wuerfe," Wuerfe"); await foto("8_ergebnis"); get_tree().quit()
