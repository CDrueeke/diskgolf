# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Fluganzeige
extends Control
## Anzeige während des Flugs und die Meldung nach der Landung.

var _weite: Label
var _tempo: Label
var _hoehe: Label
var _meldung: Label
var _zusatz: Label
var _wurfdaten: Label


func _init() -> void:
	Baukasten.fuelle(self)
	_weite = Baukasten.text(self, "", 64, 60, 40, true)
	Baukasten.text(self, "geflogen", 30, 60, 112)
	_tempo = Baukasten.text(self, "", 64, -60, 40, true)
	Baukasten.text(self, "Tempo", 30, -60, 112)
	Baukasten.text_mittig(self, "Leertaste halten: vorspulen", 26, -86, -40)
	_meldung = Baukasten.text_mittig(self, "", 104, 220, 340, true)
	_zusatz = Baukasten.text_mittig(self, "", 40, 340, 400)
	_hoehe = Baukasten.text(self, "", 64, 60, 160, true)
	Baukasten.text(self, "Höhe", 30, 60, 232)
	_wurfdaten = Baukasten.text_mittig(self, "", 32, 420, 700)


## Vor jedem Einblenden: Meldungen des vorigen Wurfs verschwinden.
func beginne() -> void:
	melde("", "")
	_wurfdaten.text = ""


## weite und hoehe in Metern, tempo in m/s.
func zeige(weite: float, tempo: float, hoehe: float) -> void:
	_weite.text = Anzeigetext.strecke(weite)
	_tempo.text = Anzeigetext.tempo(tempo)
	_hoehe.text = Anzeigetext.strecke(maxf(hoehe, 0), 1)


func melde(meldung: String, zusatz: String) -> void:
	_meldung.text = meldung
	_zusatz.text = zusatz


## seitenversatz: Abweichung von der Abwurfrichtung in Metern, rechts positiv.
func zeige_wurfdaten(bahn: Flugbahn, seitenversatz: float) -> void:
	_wurfdaten.text = (
		"Abwurf %s, %d U/min\nScheitel %s über der Hand, Flugzeit %s s\n%s nach %s versetzt"
		% [
			Anzeigetext.tempo(bahn.abwurftempo),
			roundi(bahn.umdrehungen / 10) * 10,
			Anzeigetext.strecke(maxf(bahn.scheitel, 0), 1),
			Anzeigetext.zahl(bahn.dauer, 1),
			Anzeigetext.strecke(absf(seitenversatz), 1),
			Anzeigetext.seite(seitenversatz)
		]
	)


## Ergänzt die Wurfdaten um den Anteil des Winds. wirkung: x nach rechts, y nach vorn.
func zeige_windwirkung(wirkung: Vector2) -> void:
	_wurfdaten.text += (
		"\nDavon durch den Wind: %s nach %s, %s %s"
		% [
			Anzeigetext.strecke(absf(wirkung.x), 1),
			Anzeigetext.seite(wirkung.x),
			Anzeigetext.strecke(absf(wirkung.y), 1),
			"weiter" if wirkung.y > 0 else "kürzer"
		]
	)
