# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Spiel
extends Node3D
## Ablauf des Spiels: Menü, Überflug, Zielen, Flug und Wertung.
##
## Ein Wurf wird beim Loslassen vollständig berechnet (Flug) und danach nur noch
## abgespielt. Regeln stehen in Runde, Eingaben beim Zielen verarbeitet Wurfhand.

enum Zustand { LADEN, MENUE, UEBERFLUG, ZIELEN, FLUG, NACH_FLUG, FERTIG }

## Vorspulen mit der Leertaste.
const VORSPULFAKTOR := 4.0
## Pause nach der Landung in Sekunden, nach einem Treffer länger.
const PAUSE_LANDUNG := 1.5
const PAUSE_TREFFER := 2.6
## So lange nach Beginn des Überflugs zählt ein Klick noch nicht als Abbruch.
const KLICKSPERRE := .3
## Bilder, die die Spiegelsonde für ihre sechs Seiten braucht.
const BILDER_SPIEGELSONDE := 14
## Ort der Scheibe am Abschlag, Höhe über dem Boden in y.
const ABSCHLAG := Vector3(0, .10, -1.2)

var welt := Welt.new()
var oberflaeche := Oberflaeche.new()
var kamera := Kamera.new(welt.gelaende)
var scheiben: Scheibensatz
var vorschau := Flugvorschau.new()
var klang := Klang.new()
var hand := Wurfhand.new()
var wind := Wind.new()

var zustand := Zustand.LADEN
var runde: Runde
## Spieler, der an der Reihe ist.
var am_zug: Spieler
## Laufender Wurf und seine Flugbahn.
var wurf: Wurf
var bahn: Flugbahn
## Bildnummer der Flugbahn, mit Zwischenwerten.
var bild := 0.0

## Sekunden seit Beginn des Zustands, soweit er sie braucht.
var _uhr := 0.0
var _naechstes_ereignis := 0
var _vorspulen := 1.0
## Ausschlag der Ketten nach einem Treffer.
var _kettenstoss := Vector3.ZERO


func _ready() -> void:
	add_child(klang)
	Einstellungen.lade()
	add_child(oberflaeche)
	oberflaeche.runde_gestartet.connect(starte_runde)
	oberflaeche.fortgesetzt.connect(setze_fort)
	oberflaeche.menue_verlangt.connect(zeige_menue)
	oberflaeche.einstellung_geaendert.connect(_wende_einstellungen_an)
	oberflaeche.zeige_ladebild()
	# Zwei Bilder warten, damit das Ladebild zu sehen ist, bevor der Aufbau blockiert
	await get_tree().process_frame
	await get_tree().process_frame
	add_child(welt)
	welt.baue()
	add_child(kamera)
	kamera.current = true
	kamera.zeige_menue(0)
	scheiben = Scheibensatz.new()
	add_child(scheiben)
	add_child(vorschau)
	Einstellungswirkung.wende_an(get_window(), welt)
	if DisplayServer.get_name() != "headless":
		for i in BILDER_SPIEGELSONDE:
			await RenderingServer.frame_post_draw
	zeige_menue()
	_starte_fotomodus()


func _process(dt: float) -> void:
	if zustand == Zustand.LADEN:
		return
	_uhr += dt
	_kettenstoss *= exp(-dt * 2.2)
	welt.ketten.set_shader_parameter("stoss", _kettenstoss)
	welt.ketten.set_shader_parameter("zeit", _uhr)
	match zustand:
		Zustand.MENUE:
			kamera.zeige_menue(_uhr)
		Zustand.UEBERFLUG:
			if kamera.zeige_ueberflug(_uhr):
				ziele()
		Zustand.ZIELEN:
			_fuehre_zielen(dt)
		Zustand.FLUG:
			_fuehre_flug(dt)
		Zustand.NACH_FLUG:
			var treffer := bahn.ende == Flugbahn.Ende.KORB
			if _uhr > (PAUSE_TREFFER if treffer else PAUSE_LANDUNG):
				_werte_wurf()


func _unhandled_input(ereignis: InputEvent) -> void:
	if zustand == Zustand.LADEN:
		return
	var in_runde := zustand != Zustand.MENUE and zustand != Zustand.FERTIG
	if ereignis.is_action_pressed("ui_cancel") and in_runde:
		pausiere()
		return
	if ereignis is InputEventKey and ereignis.pressed and not ereignis.echo:
		match ereignis.keycode:
			KEY_F3:
				oberflaeche.bildrate_sichtbar = not oberflaeche.bildrate_sichtbar
			KEY_F11:
				Einstellungen.werte.fenster = 0 if Einstellungen.werte.fenster != 0 else 1
				Einstellungswirkung.wende_an(get_window(), welt)
				Einstellungen.sichere()
	match zustand:
		Zustand.UEBERFLUG:
			_bediene_ueberflug(ereignis)
		Zustand.ZIELEN:
			_bediene_zielen(ereignis)
		Zustand.FLUG:
			if ereignis is InputEventKey and ereignis.keycode == KEY_SPACE:
				_vorspulen = VORSPULFAKTOR if ereignis.pressed else 1.0


## Pausiert, wenn das Fenster beim Zielen den Fokus verliert.
func _notification(was: int) -> void:
	if was != NOTIFICATION_APPLICATION_FOCUS_OUT or zustand != Zustand.ZIELEN:
		return
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().is_empty():
		pausiere()


func zeige_menue() -> void:
	get_tree().paused = false
	zustand = Zustand.MENUE
	_uhr = 0
	scheiben.verbirg_alle()
	vorschau.visible = false
	klang.beende_flug()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	oberflaeche.zeige_menue()


func pausiere() -> void:
	get_tree().paused = true
	hand.lass_los()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	oberflaeche.zeige_pause()


func setze_fort() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	oberflaeche.beende_pause()


func starte_runde() -> void:
	get_tree().paused = false
	klang.beende_flug()
	var abschlag := ABSCHLAG + Vector3.UP * welt.gelaende.boden(0, 0)
	runde = Runde.new(_reihenfolge_am_abschlag(), abschlag)
	hand.scheibe = Scheibe.DRIVER
	_gib_an(runde.spieler[0])
	var zum_korb := welt.gelaende.korb - abschlag
	wind.beginne_runde(Vector3(zum_korb.x, 0, zum_korb.z).normalized())
	if Einstellungen.werte.fahrt == 1:
		zeige_ueberflug()
	else:
		ziele()


func zeige_ueberflug() -> void:
	zustand = Zustand.UEBERFLUG
	_uhr = 0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	oberflaeche.zeige_ueberflug()


## Beginnt das Zielen von der Lage des Spielers, der an der Reihe ist.
func ziele() -> void:
	zustand = Zustand.ZIELEN
	_kettenstoss = Vector3.ZERO
	hand.ziele_auf(welt.gelaende.korb, am_zug.lage, ist_putt())
	klang.beende_flug()
	vorschau.verwirf()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	oberflaeche.zeige_zielen()


func wirf() -> void:
	wurf = hand.wurf(am_zug.lage, wind.jetzt, ist_putt(), hand.kraft)
	if Einstellungen.werte.hilfe == Einstellungen.Flugvorschau.REALISTISCH:
		hand.verwackle(wurf, Einstellungen.werte.streuung)
	bahn = Flug.rechne(welt.gelaende, wurf)
	bild = 0
	_naechstes_ereignis = 0
	_vorspulen = 1
	zustand = Zustand.FLUG
	vorschau.visible = false
	scheiben.waehle(wurf.scheibe)
	kamera.beginne_verfolgung(bahn.orte[0])
	klang.beginne_flug(am_zug.lage)
	oberflaeche.zeige_flug()


func abstand_zum_korb() -> float:
	return am_zug.abstand_zu(welt.gelaende.korb)


func ist_putt() -> bool:
	return abstand_zum_korb() <= Flug.PUTTWEITE


## Wer die letzte Runde gewonnen hat, beginnt, solange dieselben Personen spielen.
func _reihenfolge_am_abschlag() -> Array:
	var teilnehmer := Einstellungen.teilnehmer.duplicate()
	if runde == null or not runde.ist_beendet():
		return teilnehmer
	var raenge := runde.rangliste().map(func(p: Runde.Platz) -> String: return p.spieler.name)
	var alle_dabei := func(person: Dictionary) -> bool: return person.name in raenge
	if raenge.size() != teilnehmer.size() or not teilnehmer.all(alle_dabei):
		return teilnehmer
	var nach_rang := func(a: Dictionary, b: Dictionary) -> bool:
		return raenge.find(a.name) < raenge.find(b.name)
	teilnehmer.sort_custom(nach_rang)
	return teilnehmer


## Übergibt an einen Spieler und legt die Marken der anderen aus.
func _gib_an(spieler: Spieler) -> void:
	am_zug = spieler
	hand.linkshaender = spieler.linkshaender
	hand.nase = 0
	hand.vorhand = false
	scheiben.lege_marken(runde, spieler, welt.gelaende)


func _bediene_ueberflug(ereignis: InputEvent) -> void:
	var klick: bool = ereignis is InputEventMouseButton and ereignis.pressed
	var taste: bool = ereignis is InputEventKey and ereignis.pressed
	if (klick and _uhr > KLICKSPERRE) or (taste and ereignis.keycode == KEY_SPACE):
		ziele()


func _bediene_zielen(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion:
		hand.bewege_maus(ereignis.relative)
	elif ereignis is InputEventMouseButton:
		_bediene_maustaste(ereignis)
	elif ereignis is InputEventKey and ereignis.pressed:
		_bediene_taste(ereignis)


func _bediene_maustaste(ereignis: InputEventMouseButton) -> void:
	if ereignis.button_index == MOUSE_BUTTON_LEFT:
		if ereignis.pressed:
			hand.beginne_zug()
		elif hand.schliesse_zug_ab():
			wirf()
		return
	if not ereignis.pressed:
		return
	if ereignis.button_index == MOUSE_BUTTON_RIGHT:
		hand.lass_los()
	if hand.zieht:
		return
	match ereignis.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			hand.wechsle_scheibe(-1)
		MOUSE_BUTTON_WHEEL_DOWN:
			hand.wechsle_scheibe(1)
		MOUSE_BUTTON_MIDDLE:
			zeige_ueberflug()


func _bediene_taste(ereignis: InputEventKey) -> void:
	if ereignis.keycode >= KEY_1 and ereignis.keycode <= KEY_3 and not hand.zieht:
		hand.scheibe = ereignis.keycode - KEY_1
	# W und S nach ihrer Lage auf der Tastatur, unabhängig von der Belegung
	match ereignis.physical_keycode:
		KEY_W:
			hand.kippe_nase(1)
		KEY_S:
			hand.kippe_nase(-1)
		KEY_F:
			if not ereignis.echo:
				hand.vorhand = not hand.vorhand


func _fuehre_zielen(dt: float) -> void:
	kamera.ziele(am_zug.lage, hand, ist_putt(), dt)
	scheiben.halte(kamera, hand)
	vorschau.zeige(welt.gelaende, hand, am_zug.lage, wind.jetzt, ist_putt())
	var stand := Zielstand.new()
	stand.hand = hand
	stand.runde = runde
	stand.am_zug = am_zug
	stand.wurfnummer = am_zug.wurfzahl() + 1
	stand.korb = welt.gelaende.korb
	stand.abstand = abstand_zum_korb()
	stand.wind = wind.jetzt
	stand.korb_im_bild = kamera.bildpunkt(welt.gelaende.korb + Vector3.UP * 1.75)
	oberflaeche.zielanzeige.zeige(stand)


## Spielt die berechnete Flugbahn ab.
func _fuehre_flug(dt: float) -> void:
	bild += dt * bahn.takt * _vorspulen
	var letztes := bahn.orte.size() - 2
	var i := mini(int(bild), letztes)
	var anteil := clampf(bild - i, 0, 1)
	var ort := bahn.orte[i].lerp(bahn.orte[i + 1], anteil)
	var achse := bahn.achsen[i].lerp(bahn.achsen[i + 1], anteil).normalized()
	var tempo := (bahn.orte[i + 1] - bahn.orte[i]) * bahn.takt
	scheiben.drehe(wurf.drehsinn, tempo.length(), dt)
	var vor := tempo if tempo.length() > .3 else -kamera.global_basis.z
	scheiben.fliege(wurf.scheibe, ort, achse, vor)
	_spiele_ereignisse(i + 1, ort, tempo)
	klang.begleite_flug(ort, tempo.length())
	kamera.folge(ort, tempo, dt * _vorspulen)
	var weite := Vector2(ort.x - am_zug.lage.x, ort.z - am_zug.lage.z).length()
	var hoehe := ort.y - welt.gelaende.boden(ort.x, ort.z)
	oberflaeche.fluganzeige.zeige(weite, tempo.length(), hoehe)
	if bild >= letztes:
		klang.beende_flug()
		_uhr = 0
		zustand = Zustand.NACH_FLUG
		_melde_ergebnis()


## Spielt alle Ereignisse bis zu diesem Bild ab.
func _spiele_ereignisse(bis: int, ort: Vector3, tempo: Vector3) -> void:
	while _naechstes_ereignis < bahn.ereignisse.size():
		var ereignis := bahn.ereignisse[_naechstes_ereignis]
		if ereignis.bild > bis:
			return
		_naechstes_ereignis += 1
		klang.spiele(ereignis, ort)
		if ereignis.klang.begins_with("kette"):
			_kettenstoss = tempo.normalized() * .05 * ereignis.staerke


func _melde_ergebnis() -> void:
	var anzeige := oberflaeche.fluganzeige
	match bahn.ende:
		Flugbahn.Ende.KORB:
			anzeige.melde("Eingelocht", "%d. Wurf" % (am_zug.wurfzahl() + 1))
			return
		Flugbahn.Ende.WASSER:
			anzeige.melde("Im Wasser", "Ein Strafwurf, noch einmal von hier")
		Flugbahn.Ende.AUS:
			anzeige.melde("Im Aus", "Ein Strafwurf, noch einmal von hier")
		_:
			var korb := welt.gelaende.korb
			var rest := Vector2(bahn.ziel.x - korb.x, bahn.ziel.z - korb.z).length()
			anzeige.melde(
				"%s weit" % Anzeigetext.strecke(am_zug.abstand_zu(bahn.ziel)),
				"Noch %s bis zum Korb" % Anzeigetext.entfernung(rest)
			)
	if Einstellungen.werte.daten == 1:
		var weg := bahn.ziel - bahn.orte[0]
		var seitlich := weg.x * cos(wurf.richtung) + weg.z * sin(wurf.richtung)
		anzeige.zeige_wurfdaten(bahn, seitlich)
		# Nach einem Baumtreffer sagt der Vergleich mit freiem Flug nichts mehr aus
		if wurf.wind.length() >= .5 and not bahn.traf_baum():
			anzeige.zeige_windwirkung(Flug.windwirkung(welt.gelaende, wurf))


## Trägt den Wurf ein und gibt an den nächsten Spieler weiter.
func _werte_wurf() -> void:
	var ziel := bahn.ziel
	if bahn.ende == Flugbahn.Ende.LIEGT:
		ziel = welt.gelaende.bodenpunkt(ziel.x, ziel.z)
	runde.werte(am_zug, bahn.ende, ziel)
	var naechster := runde.naechster(welt.gelaende.korb)
	if naechster == null:
		_beende_runde()
		return
	var wechsel := naechster != am_zug
	if wechsel:
		hand.scheibe = Scheibe.DRIVER
	_gib_an(naechster)
	wind.schwanke()
	ziele()
	if wechsel:
		oberflaeche.zielanzeige.kuendige_an(naechster)


func _beende_runde() -> void:
	zustand = Zustand.FERTIG
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var bester := runde.rangliste()[0].spieler.wurfzahl()
	var rekord: int = Einstellungen.werte.bestwert
	var ist_neu := Einstellungen.ist_wertbar() and (rekord == 0 or bester < rekord)
	if ist_neu:
		Einstellungen.werte.bestwert = bester
		Einstellungen.sichere()
	oberflaeche.zeige_ergebnis(runde, Einstellungen.werte.bestwert, ist_neu)


func _wende_einstellungen_an() -> void:
	Einstellungswirkung.wende_an(get_window(), welt)
	wind.bewege_pflanzen()
	vorschau.verwirf()


## Startet mit "-- --fotos <Ordner>" die automatischen Bildschirmfotos, siehe tests/fotos.gd.
func _starte_fotomodus() -> void:
	var angaben := OS.get_cmdline_user_args()
	if angaben.size() > 1 and angaben[0] == "--fotos":
		add_child(load("res://tests/fotos.gd").new())
