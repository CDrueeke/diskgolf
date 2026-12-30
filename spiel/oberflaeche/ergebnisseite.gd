# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Ergebnisseite
extends Control
## Rangliste und Bahnrekord nach der Runde.

signal neue_runde_gewuenscht
signal menue_gewuenscht

var _titel: Label
var _liste: Label


func _init() -> void:
	Baukasten.fuelle(self)
	Baukasten.dunkle_ab(self, .45)
	_titel = Baukasten.text(self, "", 150, 110, 130, true)
	_liste = Baukasten.text(self, "", 40, 116, 320)
	Baukasten.knopf(self, "Noch einmal", 110, 820, neue_runde_gewuenscht.emit)
	Baukasten.knopf(self, "Hauptmenü", 110, 906, menue_gewuenscht.emit)


func zeige(runde: Runde, bahnrekord: int, ist_neu: bool) -> void:
	var rangliste := runde.rangliste()
	_titel.text = _titeltext(rangliste)
	var zeilen := []
	for platz in rangliste:
		var platztext := ""
		if rangliste.size() > 1:
			platztext = "%d. %s: " % [platz.nummer, platz.spieler.name]
		zeilen.append(platztext + _beschreibe(platz.spieler))
	if not Einstellungen.ist_wertbar():
		zeilen.append("Ohne Bahnrekord, weil die Simulation nicht auf Vorgabe steht")
	if ist_neu:
		zeilen.append("Neuer Bahnrekord")
	elif bahnrekord > 0:
		zeilen.append("Bahnrekord: %d Würfe" % bahnrekord)
	else:
		zeilen.append("")
	_liste.text = "\n".join(zeilen)


func _titeltext(rangliste: Array[Runde.Platz]) -> String:
	var bester := rangliste[0].spieler
	if rangliste.size() == 1:
		return Anzeigetext.ergebnis(bester.wurfzahl(), Bahn.PAR)
	if rangliste[1].nummer == 1:
		return "Gleichstand"
	return "%s gewinnt" % bester.name


func _beschreibe(spieler: Spieler) -> String:
	var zahl := spieler.wurfzahl()
	var text := (
		"%d %s, %s" % [zahl, "Wurf" if zahl == 1 else "Würfe", Anzeigetext.ergebnis(zahl, Bahn.PAR)]
	)
	if spieler.strafen > 0:
		text += ", davon %d Strafe" % spieler.strafen
	if spieler.weitester_wurf > 0:
		text += ", weitester Wurf %s" % Anzeigetext.strecke(spieler.weitester_wurf)
	return text
