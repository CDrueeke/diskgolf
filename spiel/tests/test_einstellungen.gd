# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends Pruefung
## Laden, Begrenzen und Erläutern der Einstellungen.
## Aufruf: godot --headless --path . --script tests/test_einstellungen.gd


func pruefe() -> void:
	_pruefe_detailstufen()
	_pruefe_laden()
	_pruefe_texte()
	_pruefe_wertung()


func _pruefe_detailstufen() -> void:
	Einstellungen.waehle("stufe", 0)
	var w := Einstellungen.werte
	erwarte("Detailstufe setzt Einzelwerte", w.gras == 0 and w.kanten == 0 and w.licht == 0)
	Einstellungen.waehle("schatten", 3)
	erwarte("Einzelwert ergibt die Stufe Eigene", w.stufe == 4 and w.gras == 0)
	Einstellungen.waehle("schatten", 0)
	erwarte("Passende Stufe wird wieder erkannt", w.stufe == 0)


func _pruefe_laden() -> void:
	Einstellungen.uebernimm({"aufloesung": 1.0, "qualitaet": 2.0, "bestwert": 3.0})
	var w := Einstellungen.werte
	var in_4k := Einstellungen.rechengroesse() == Vector2i(3840, 2160)
	erwarte("Datei aus Version 0.1 wird übernommen", in_4k and w.bestwert == 3)
	Einstellungen.uebernimm({"groesse": 99.0, "stufe": -4.0, "gras": "x", "maus": 50.0})
	var begrenzt: bool = w.groesse == 4 and w.stufe == 0 and w.maus == 3.0
	erwarte("Unsinnige Werte werden begrenzt", begrenzt)
	Einstellungen.uebernimm(null)
	erwarte("Unlesbare Datei ändert nichts", w.groesse == 4)
	Einstellungen.uebernimm({"spieler": [{"name": "X", "links": true}, {"name": "X"}, 5]})
	var t := Einstellungen.teilnehmer
	erwarte("Teilnehmer werden geladen", t.size() == 2 and t[0].links)
	erwarte("Doppelte Namen werden getrennt", t[0].name != t[1].name)


## Jeder Punkt hat Bezeichnung und Erläuterung, jeder Wert steht im Menü.
func _pruefe_texte() -> void:
	var schluessel := []
	var vollstaendig := true
	for seite in Einstellungstexte.SEITEN:
		for punkt in seite.punkte:
			var k: String = punkt.schluessel
			schluessel.append(k)
			var bedienbar := Einstellungen.WAHL.has(k) or Einstellungen.REGLER.has(k)
			if punkt.name == "" or punkt.text.length() < 15 or not bedienbar:
				vollstaendig = false
	erwarte("Alle Einstellungen erläutert", vollstaendig, "%d Punkte" % schluessel.size())
	var erwartet := Einstellungen.VORGABE.keys().map(func(k: StringName) -> String: return str(k))
	erwartet.erase("bestwert")
	var im_menue := func(k: String) -> bool: return schluessel.has(k)
	var alle_da: bool = erwartet.size() == schluessel.size() and erwartet.all(im_menue)
	erwarte("Menü und Vorgaben passen zusammen", alle_da)
	var im_bereich := func(k: String) -> bool:
		var regler: Dictionary = Einstellungen.REGLER[k]
		return Einstellungen.VORGABE[k] >= regler.von and Einstellungen.VORGABE[k] <= regler.bis
	erwarte("Vorgaben liegen im Reglerbereich", Einstellungen.REGLER.keys().all(im_bereich))


func _pruefe_wertung() -> void:
	Einstellungen.werte = Einstellungen.VORGABE.duplicate()
	erwarte("Vorgabe zählt für den Bahnrekord", Einstellungen.ist_wertbar())
	Einstellungen.werte.gewicht = 150.0
	erwarte("Geänderte Physik zählt nicht", not Einstellungen.ist_wertbar())
	Einstellungen.setze_seite_zurueck(2)
	erwarte("Seite zurücksetzen", Einstellungen.werte == Einstellungen.VORGABE)
