# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Einstellungsseite
extends Control
## Einstellungsmenü mit fünf Seiten. Rechts steht die Erläuterung zum Punkt unter der Maus.
## Inhalt und Texte kommen aus Einstellungstexte.

## Ein Wert wurde geändert und soll sofort wirken.
signal geaendert
signal geschlossen

const ZEILENHOEHE := 56.0
## Linke Kante der Bedienelemente.
const SPALTE := 620.0

## Aufgeschlagene Seite, Stelle in Einstellungstexte.SEITEN.
var seite := 0
## Schlüssel des erläuterten Punkts, leer für den ersten der Seite.
var _punkt := ""
var _titel: Label
var _erlaeuterung: Label


func _init() -> void:
	Baukasten.fuelle(self)


func schlage_auf(nummer: int) -> void:
	seite = nummer
	_punkt = ""
	baue_auf()


## Baut die Seite neu auf, auch nach jeder Wahl: Detailgrad und Einzelwerte hängen zusammen.
func baue_auf() -> void:
	Baukasten.leere(self)
	Baukasten.dunkle_ab(self, .8)
	Baukasten.text(self, "Einstellungen", 80, 110, 40, true)
	var namen := Einstellungstexte.SEITEN.map(func(s: Dictionary) -> String: return s.name)
	_baue_reiter(namen)
	_baue_erlaeuterung()
	var punkte: Array = Einstellungstexte.SEITEN[seite].punkte
	var y := 256.0
	for punkt in punkte:
		# Abstand vor dem Detailgrad, er fasst die folgenden Punkte zusammen
		if punkt.schluessel == "stufe":
			y += 14
		_baue_punkt(punkt, y)
		y += ZEILENHOEHE
	if seite == 0:
		Baukasten.text(self, _rechengroesse_text(), 26, 116, y + 4)
	_erlaeutere(_punkt if _punkt != "" else punkte[0].schluessel)
	Baukasten.knopf(self, "Zurück", 96, 978, schliesse, 44)
	Baukasten.knopf(self, "Seite auf Vorgabe", 330, 978, _setze_zurueck, 44)


func schliesse() -> void:
	Einstellungen.sichere()
	geschlossen.emit()


func _setze_zurueck() -> void:
	Einstellungen.setze_seite_zurueck(seite)
	geaendert.emit()
	baue_auf.call_deferred()


func _baue_reiter(namen: Array) -> void:
	var blaettere := func(i: int) -> void: schlage_auf.call_deferred(i)
	_baue_knopfreihe(namen, seite, 110, 172, 30, blaettere)


func _baue_erlaeuterung() -> void:
	var k := Baukasten.kasten(self, 1260, 256, 600, 440)
	_titel = Baukasten.text(k, "", 40, 32, 24, true)
	_erlaeuterung = Baukasten.text(k, "", 30, 32, 88)
	_erlaeuterung.size = Vector2(536, 330)
	_erlaeuterung.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _baue_punkt(punkt: Dictionary, y: float) -> void:
	var schluessel: String = punkt.schluessel
	# Unsichtbare Fläche, damit die Erläuterung auch neben den Knöpfen erscheint
	var flaeche := Control.new()
	flaeche.position = Vector2(96, y)
	flaeche.size = Vector2(1140, 54)
	flaeche.mouse_entered.connect(_erlaeutere.bind(schluessel))
	add_child(flaeche)
	Baukasten.text(self, punkt.name, 32, 116, y + 6)
	if Einstellungen.WAHL.has(schluessel):
		_baue_wahl(schluessel, y)
	else:
		_baue_regler(schluessel, y)


func _baue_wahl(schluessel: String, y: float) -> void:
	var namen: Array = Einstellungen.WAHL[schluessel]
	var waehle := func(i: int) -> void:
		Einstellungen.waehle(schluessel, i)
		geaendert.emit()
		baue_auf.call_deferred()
	var groesse := 30 if namen.size() < 5 else 28
	var gewaehlt: int = Einstellungen.werte[schluessel]
	for knopf in _baue_knopfreihe(namen, gewaehlt, SPALTE, y, groesse, waehle):
		knopf.mouse_entered.connect(_erlaeutere.bind(schluessel))
		knopf.focus_entered.connect(_erlaeutere.bind(schluessel))


func _baue_regler(schluessel: String, y: float) -> void:
	var grenzen: Dictionary = Einstellungen.REGLER[schluessel]
	var regler := HSlider.new()
	regler.min_value = grenzen.von
	regler.max_value = grenzen.bis
	regler.step = grenzen.schritt
	regler.value = Einstellungen.werte[schluessel]
	regler.position = Vector2(SPALTE, y + 8)
	regler.size = Vector2(400, 36)
	add_child(regler)
	var text := Einstellungen.anzeige(schluessel, regler.value)
	var wertfeld := Baukasten.text(self, text, 30, 1044, y + 7, true)
	regler.mouse_entered.connect(_erlaeutere.bind(schluessel))
	regler.focus_entered.connect(_erlaeutere.bind(schluessel))
	var uebernimm := func(wert: float) -> void:
		Einstellungen.werte[schluessel] = wert
		wertfeld.text = Einstellungen.anzeige(schluessel, wert)
		geaendert.emit()
	regler.value_changed.connect(uebernimm)


## Knöpfe nebeneinander, der gewählte ist orange. aktion erhält die Stelle des Knopfs.
func _baue_knopfreihe(
	namen: Array, gewaehlt: int, x: float, y: float, groesse: int, aktion: Callable
) -> Array[Button]:
	var reihe: Array[Button] = []
	for i in namen.size():
		var knopf := Baukasten.knopf(self, namen[i], x, y, aktion.bind(i), groesse)
		var farbe := Baukasten.ORANGE if i == gewaehlt else Baukasten.FELDGRAU
		knopf.add_theme_stylebox_override("normal", Baukasten.stil(farbe))
		if i == gewaehlt:
			knopf.add_theme_color_override("font_color", Baukasten.SCHRIFT_AUF_ORANGE)
		x += knopf.get_combined_minimum_size().x + 10
		reihe.append(knopf)
	return reihe


## Zeigt die Erläuterung zu einem Punkt samt Vorgabe.
func _erlaeutere(schluessel: String) -> void:
	_punkt = schluessel
	for punkt in Einstellungstexte.SEITEN[seite].punkte:
		if punkt.schluessel == schluessel:
			_titel.text = punkt.name
			var vorgabe := Einstellungen.vorgabe_anzeige(schluessel)
			_erlaeuterung.text = "%s\n\nVorgabe: %s" % [punkt.text, vorgabe]


func _rechengroesse_text() -> String:
	var klein := Einstellungen.rechengroesse()
	var ziel: Vector2i = Einstellungen.AUFLOESUNGEN[Einstellungen.werte.groesse]
	var text := "3D-Bild wird in %d × %d berechnet" % [klein.x, klein.y]
	if klein != ziel:
		text += " und auf %d × %d hochskaliert" % [ziel.x, ziel.y]
	return text
