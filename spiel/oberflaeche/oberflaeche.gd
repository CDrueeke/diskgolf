# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Oberflaeche
extends CanvasLayer
## Verwaltet alle Seiten der Oberfläche und meldet dem Spiel, was der Nutzer möchte.
## Es ist immer genau eine Seite zu sehen.

signal runde_gestartet
signal fortgesetzt
signal menue_verlangt
signal einstellung_geaendert

var zielanzeige := Zielanzeige.new()
var fluganzeige := Fluganzeige.new()
var ergebnis := Ergebnisseite.new()
var teilnehmer := Teilnehmerseite.new()
var einstellungen := Einstellungsseite.new()
var bildrate_sichtbar := false

var _wurzel := Control.new()
var _ueberflug := _neue_seite()
var _menue := _neue_seite()
var _pause := _neue_seite()
var _laden := _neue_seite()
var _sichtbar: Control
## Seite, zu der Pause und Einstellungen zurückkehren.
var _vor_pause: Control
var _vor_einstellungen: Control
var _bahndaten: Label
var _bahnrekord: Label
var _bildrate: Label


func _ready() -> void:
	# Die Oberfläche bleibt bedienbar, während das Spiel pausiert
	process_mode = PROCESS_MODE_ALWAYS
	var thema := Theme.new()
	thema.default_font = Baukasten.NORMAL
	thema.default_font_size = 30
	_wurzel.theme = thema
	Baukasten.fuelle(_wurzel)
	add_child(_wurzel)
	for seite in [
		zielanzeige,
		fluganzeige,
		_ueberflug,
		_menue,
		_pause,
		ergebnis,
		einstellungen,
		teilnehmer,
		_laden
	]:
		seite.visible = false
		_wurzel.add_child(seite)
	_baue_ueberflug()
	_baue_menue()
	_baue_pause()
	_baue_ladebild()
	_bildrate = Baukasten.text(_wurzel, "", 26, -20, 8, true)
	ergebnis.neue_runde_gewuenscht.connect(runde_gestartet.emit)
	ergebnis.menue_gewuenscht.connect(menue_verlangt.emit)
	teilnehmer.runde_gewuenscht.connect(runde_gestartet.emit)
	teilnehmer.menue_gewuenscht.connect(menue_verlangt.emit)
	einstellungen.geaendert.connect(einstellung_geaendert.emit)
	einstellungen.geschlossen.connect(func() -> void: _zeige(_vor_einstellungen))


func _process(_dt: float) -> void:
	_bildrate.text = ""
	if bildrate_sichtbar:
		var groesse := Einstellungen.rechengroesse()
		var bilder := Engine.get_frames_per_second()
		_bildrate.text = "%d Bilder/s, %d × %d" % [bilder, groesse.x, groesse.y]


## Esc schließt die oberste Seite. In der Runde öffnet das Spiel damit die Pause.
func _input(ereignis: InputEvent) -> void:
	if not ereignis.is_action_pressed("ui_cancel"):
		return
	match _sichtbar:
		einstellungen:
			einstellungen.schliesse()
		teilnehmer:
			teilnehmer.verlasse()
		_pause:
			fortgesetzt.emit()
		_:
			return
	get_viewport().set_input_as_handled()


func zeige_ladebild() -> void:
	_zeige(_laden)


func zeige_menue() -> void:
	var rekord: int = Einstellungen.werte.bestwert
	_bahnrekord.text = "Bahnrekord: %d Würfe" % rekord if rekord > 0 else ""
	_zeige(_menue)


func zeige_teilnehmer() -> void:
	teilnehmer.baue_auf()
	_zeige(teilnehmer)


func zeige_ueberflug() -> void:
	_bahndaten.text = (
		"Par %d, %s, %s Gefälle"
		% [Bahn.PAR, Anzeigetext.strecke(Bahn.LAENGE), Anzeigetext.strecke(Bahn.GEFAELLE)]
	)
	_zeige(_ueberflug)


func zeige_zielen() -> void:
	zielanzeige.beginne()
	_zeige(zielanzeige)


func zeige_flug() -> void:
	fluganzeige.beginne()
	_zeige(fluganzeige)


func zeige_ergebnis(runde: Runde, bahnrekord: int, ist_neu: bool) -> void:
	ergebnis.zeige(runde, bahnrekord, ist_neu)
	_zeige(ergebnis)


func zeige_pause() -> void:
	_vor_pause = _sichtbar
	_zeige(_pause)


func beende_pause() -> void:
	_zeige(_vor_pause)


## Öffnet die Einstellungen und kehrt danach zur jetzigen Seite zurück.
func zeige_einstellungen() -> void:
	_vor_einstellungen = _sichtbar
	einstellungen.baue_auf()
	_zeige(einstellungen)


func _zeige(seite: Control) -> void:
	if _sichtbar:
		_sichtbar.visible = false
	_sichtbar = seite
	seite.visible = true


static func _neue_seite() -> Control:
	var seite := Control.new()
	Baukasten.fuelle(seite)
	return seite


func _baue_ueberflug() -> void:
	Baukasten.text(_ueberflug, "Bahn 4", 64, 60, 40, true)
	_bahndaten = Baukasten.text(_ueberflug, "", 30, 60, 112)
	Baukasten.text_mittig(_ueberflug, "Klick: zum Abschlag", 28, -90, -40)


func _baue_menue() -> void:
	# Verlauf von links, damit die Schrift lesbar bleibt und die Bahn zu sehen ist
	var verlauf := Gradient.new()
	verlauf.set_color(0, Baukasten.dunkel(.9))
	verlauf.set_color(1, Baukasten.dunkel(0))
	var bild := GradientTexture2D.new()
	bild.gradient = verlauf
	bild.fill_to = Vector2(.6, 0)
	var grund := TextureRect.new()
	grund.texture = bild
	grund.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Baukasten.fuelle(grund)
	_menue.add_child(grund)
	Baukasten.text(_menue, "Diskgolf", 150, 110, 110, true)
	var knoepfe := [
		["Runde starten", zeige_teilnehmer],
		["Einstellungen", zeige_einstellungen],
		["Beenden", func() -> void: get_tree().quit()],
	]
	Baukasten.knopfliste(_menue, knoepfe, 110, 400)
	_bahnrekord = Baukasten.text(_menue, "", 30, 116, -96)
	var version: String = ProjectSettings.get_setting("application/config/version")
	var fusszeile := "%s · Simulation, Version %s" % [Bahn.NAME, version.trim_suffix(".0")]
	Baukasten.text(_menue, fusszeile, 26, -60, -90)


func _baue_pause() -> void:
	Baukasten.dunkle_ab(_pause)
	Baukasten.text(_pause, "Pause", 110, 110, 150, true)
	var knoepfe := [
		["Weiter", fortgesetzt.emit],
		["Einstellungen", zeige_einstellungen],
		["Bahn neu starten", runde_gestartet.emit],
		["Hauptmenü", menue_verlangt.emit],
	]
	Baukasten.knopfliste(_pause, knoepfe, 110, 400)


func _baue_ladebild() -> void:
	var grund := ColorRect.new()
	grund.color = Color("0f211c")
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	_laden.add_child(grund)
	Baukasten.text_mittig(_laden, "Diskgolf", 150, 380, 560, true)
	Baukasten.text_mittig(_laden, "Die Bahn wird angelegt …", 34, 580, 640)
