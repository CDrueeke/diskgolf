# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends Node
## Spielt die Bahn selbst und legt Bildschirmfotos ab.
## Aufruf: godot --path . -- --fotos <Ordner> [Gruppen] [Detailstufe]
##
## Gruppen sind Buchstaben, ohne Angabe entstehen alle:
##   m Menü und Einstellungen, l Landschaft, t Teilnehmer und Rangliste, w Wurf und Landung,
##   p Putt bis zum Ergebnis, n Lage zwischen Nadelbäumen

const BEISPIELNAMEN := ["Anna", "Ben", "Chris", "Dana", "Eli", "Finn", "Gita", "Hugo"]

var _spiel: Spiel
var _ordner := ""


func _ready() -> void:
	_spiel = get_parent()
	var angaben := OS.get_cmdline_user_args()
	_ordner = angaben[1]
	var gruppen := angaben[2] if angaben.size() > 2 else "mltwpn"
	_bereite_vor(angaben)
	await get_tree().create_timer(.3).timeout
	var ablauf := {
		m = _zeige_menue,
		l = _zeige_landschaft,
		t = _zeige_teilnehmer,
		w = _zeige_wurf,
		p = _zeige_putt,
		n = _zeige_nadelwald
	}
	for gruppe in ablauf:
		if gruppe in gruppen:
			await ablauf[gruppe].call()
	get_tree().quit()


## Zwischen den Fotos wird nicht gezeichnet, das spart ohne Grafikkarte viel Zeit.
func _bereite_vor(angaben: PackedStringArray) -> void:
	RenderingServer.render_loop_enabled = false
	Einstellungen.werte.bestwert = 0
	Einstellungen.werte.hilfe = Einstellungen.Flugvorschau.HALB
	var fenster := get_window()
	if angaben.size() > 3:
		Einstellungen.waehle("stufe", int(angaben[3]))
		Einstellungswirkung.wende_an(fenster, _spiel.welt)
	fenster.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	fenster.scaling_3d_scale = 1.0
	fenster.msaa_3d = Viewport.MSAA_DISABLED
	_spiel.welt.licht.umgebung.ssil_enabled = false


func _fotografiere(name: String) -> void:
	_spiel.set_process(false)
	RenderingServer.render_loop_enabled = true
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_ordner.path_join(name + ".png"))
	print(name)
	RenderingServer.render_loop_enabled = false
	_spiel.set_process(true)


func _zeige_menue() -> void:
	await _fotografiere("menue")
	_spiel.oberflaeche.zeige_einstellungen()
	for i in Einstellungstexte.SEITEN.size():
		_spiel.oberflaeche.einstellungen.schlage_auf(i)
		await _fotografiere("einstellungen_%d" % (i + 1))
	_spiel.oberflaeche.einstellungen.schliesse()


func _zeige_landschaft() -> void:
	var blicke := {
		wald = [Vector3(15, 1.6, -22), Vector3(24, .6, -34)],
		ufer = [Vector3(-19, 1.5, -52), Vector3(-34, 0, -80)],
		korb = [Vector3(-3, 1.5, -86), Vector3(8, 1.4, -103)],
	}
	_spiel.oberflaeche.visible = false
	for name in blicke:
		_spiel.set_process(false)
		_spiel.kamera.look_at_from_position(_ueber(blicke[name][0]), _ueber(blicke[name][1]))
		await _fotografiere(name)
	_spiel.oberflaeche.visible = true


## Punkt mit y als Höhe über dem Boden.
func _ueber(ort: Vector3) -> Vector3:
	return ort + Vector3.UP * _spiel.welt.gelaende.boden(ort.x, ort.z)


func _zeige_teilnehmer() -> void:
	var vorher := Einstellungen.teilnehmer
	Einstellungen.teilnehmer = []
	for name in BEISPIELNAMEN:
		Einstellungen.teilnehmer.append({name = name, links = name in ["Ben", "Gita"]})
	_spiel.oberflaeche.zeige_teilnehmer()
	await _fotografiere("teilnehmer")
	_spiel.starte_runde()
	var runde := _spiel.runde
	for i in runde.spieler.size():
		var lage := Vector3(i - 3.0, 0, -8.0 - i * 6)
		runde.werte(runde.spieler[i], Flugbahn.Ende.LIEGT, lage)
	_spiel._gib_an(runde.naechster(_spiel.welt.gelaende.korb))
	_spiel.ziele()
	_spiel.oberflaeche.zielanzeige.kuendige_an(_spiel.am_zug)
	await get_tree().create_timer(.4).timeout
	await _fotografiere("reihenfolge")
	runde.spieler[4].strafen = 1
	for spieler in runde.spieler:
		runde.werte(spieler, Flugbahn.Ende.KORB, Vector3.ZERO)
	_spiel.oberflaeche.zeige_ergebnis(runde, 2, false)
	await _fotografiere("rangliste")
	Einstellungen.teilnehmer = vorher


func _zeige_wurf() -> void:
	_spiel.starte_runde()
	_spiel.wind.jetzt = Vector3(1.5, 0, -2)
	_spiel.ziele()
	_ziehe(Vector2(200, 330))
	await get_tree().create_timer(.4).timeout
	await _fotografiere("zielen")
	_lass_los()
	while _spiel.bild < 130:
		await get_tree().process_frame
	await _fotografiere("flug")
	await _warte_auf(Spiel.Zustand.NACH_FLUG)
	await _fotografiere("landung")


func _zeige_putt() -> void:
	var gelaende := _spiel.welt.gelaende
	_spiel.starte_runde()
	_spiel.am_zug.lage = gelaende.bodenpunkt(gelaende.korb.x + 2, gelaende.korb.z + 5.6)
	_spiel.wind.jetzt = Vector3.ZERO
	_spiel.ziele()
	_ziehe(Vector2(0, _suche_puttkraft() * Einstellungen.werte.zugweg))
	await get_tree().create_timer(.4).timeout
	await _fotografiere("putt")
	_lass_los()
	while _spiel.zustand == Spiel.Zustand.FLUG and _spiel._naechstes_ereignis < 1:
		await get_tree().process_frame
	await _fotografiere("kette")
	await _warte_auf(Spiel.Zustand.FERTIG)
	await _fotografiere("ergebnis")


## Sucht Kraft und Abwurfwinkel, mit denen der Putt trifft.
func _suche_puttkraft() -> float:
	for hoehe in range(2, 16):
		_spiel.hand.hoehe = hoehe * .04
		for i in range(4, 42):
			var wurf := _spiel.hand.wurf(_spiel.am_zug.lage, Vector3.ZERO, true, i / 42.0)
			if Flug.rechne(_spiel.welt.gelaende, wurf).ende == Flugbahn.Ende.KORB:
				return i / 42.0
	return .5


## Legt die Scheibe dicht an den Stamm der dicksten Fichte nahe der Bahn.
func _zeige_nadelwald() -> void:
	var fichte: Baum
	var gelaende := _spiel.welt.gelaende
	for zelle in gelaende.baeume:
		for baum in gelaende.baeume[zelle]:
			var nah: bool = baum.nadelbaum and baum.z < -60 and baum.z > -110
			if nah and gelaende.abseits(baum.x, baum.z) < 16:
				if fichte == null or baum.kronenradius > fichte.kronenradius:
					fichte = baum
	_spiel.starte_runde()
	for i in 4:
		var seite := Vector2.from_angle(i * PI / 2) * (fichte.stammradius + .5)
		_spiel.am_zug.lage = gelaende.bodenpunkt(fichte.x + seite.x, fichte.z + seite.y)
		_spiel.ziele()
		await get_tree().create_timer(.4).timeout
		await _fotografiere("nadelwald_%d" % (i + 1))
	_spiel.hand.richtung += .5
	_ziehe(Vector2(0, 200))
	_lass_los()
	while _spiel.bild < 25:
		await get_tree().process_frame
	await _fotografiere("nadelwald_flug")
	await _warte_auf(Spiel.Zustand.NACH_FLUG)
	await _fotografiere("nadelwald_landung")


func _ziehe(weg: Vector2) -> void:
	_druecke_maustaste(true)
	var ereignis := InputEventMouseMotion.new()
	ereignis.relative = weg
	_spiel._unhandled_input(ereignis)


func _lass_los() -> void:
	_druecke_maustaste(false)


func _druecke_maustaste(gedrueckt: bool) -> void:
	var ereignis := InputEventMouseButton.new()
	ereignis.button_index = MOUSE_BUTTON_LEFT
	ereignis.pressed = gedrueckt
	_spiel._unhandled_input(ereignis)


func _warte_auf(zustand: Spiel.Zustand) -> void:
	while _spiel.zustand != zustand:
		await get_tree().process_frame
