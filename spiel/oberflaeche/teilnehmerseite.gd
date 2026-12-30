# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Teilnehmerseite
extends Control
## Auswahl der Spieler vor der Runde: Namen, Wurfhand, hinzufügen und entfernen.

signal runde_gewuenscht
signal menue_gewuenscht

const ERKLAERUNG := (
	"Alle werfen nacheinander an diesem Rechner. Am Abschlag der Reihe nach, "
	+ "danach wirft, wer am weitesten vom Korb liegt."
)
const ZEILENHOEHE := 72.0


func _init() -> void:
	Baukasten.fuelle(self)


## Baut die Seite nach jeder Änderung neu auf.
func baue_auf() -> void:
	Baukasten.leere(self)
	Baukasten.dunkle_ab(self, .8)
	Baukasten.text(self, "Teilnehmer", 80, 110, 40, true)
	Baukasten.text(self, ERKLAERUNG, 28, 116, 150)
	var y := 220.0
	for i in Einstellungen.teilnehmer.size():
		_baue_zeile(i, y)
		y += ZEILENHOEHE
	if Einstellungen.teilnehmer.size() < Runde.HOECHSTZAHL:
		Baukasten.knopf(self, "Teilnehmer hinzufügen", 130, y + 4, _fuege_hinzu, 34)
	Baukasten.knopf(self, "Zum Abschlag", 96, 900, _starte)
	Baukasten.knopf(self, "Zurück", 500, 900, verlasse)


func verlasse() -> void:
	Einstellungen.vergib_namen()
	menue_gewuenscht.emit()


func _starte() -> void:
	Einstellungen.vergib_namen()
	Einstellungen.sichere()
	runde_gewuenscht.emit()


func _fuege_hinzu() -> void:
	Einstellungen.teilnehmer.append({name = "", links = false})
	Einstellungen.vergib_namen()
	baue_auf.call_deferred()


func _entferne(nummer: int) -> void:
	Einstellungen.teilnehmer.remove_at(nummer)
	baue_auf.call_deferred()


func _baue_zeile(nummer: int, y: float) -> void:
	var person: Dictionary = Einstellungen.teilnehmer[nummer]
	var farbfeld := ColorRect.new()
	farbfeld.color = Runde.FARBEN[nummer]
	farbfeld.position = Vector2(116, y + 10)
	farbfeld.size = Vector2(12, 40)
	add_child(farbfeld)
	var eingabe := LineEdit.new()
	eingabe.text = person.name
	eingabe.max_length = Einstellungen.NAMENSLAENGE
	eingabe.position = Vector2(150, y)
	eingabe.size = Vector2(420, 60)
	eingabe.add_theme_font_size_override("font_size", 34)
	eingabe.add_theme_stylebox_override("normal", Baukasten.stil(Baukasten.FELDGRAU))
	var fokus := Baukasten.stil(Color.TRANSPARENT, Baukasten.ORANGE)
	eingabe.add_theme_stylebox_override("focus", fokus)
	eingabe.text_changed.connect(func(neu: String) -> void: person.name = neu.strip_edges())
	add_child(eingabe)
	var wechsle_hand := func() -> void:
		person.links = not person.links
		baue_auf.call_deferred()
	var hand := "Linkshänder" if person.links else "Rechtshänder"
	var knopf := Baukasten.knopf(self, hand, 590, y, wechsle_hand, 32)
	knopf.add_theme_stylebox_override("normal", Baukasten.stil(Baukasten.FELDGRAU))
	if Einstellungen.teilnehmer.size() > 1:
		Baukasten.knopf(self, "Entfernen", 830, y, _entferne.bind(nummer), 32)
