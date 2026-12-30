# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends Pruefung
## Reihenfolge, Strafwürfe und Rangliste.
## Aufruf: godot --headless --path . --script tests/test_runde.gd

const KORB := Vector3(0, 0, -100)
const LIEGT := Flugbahn.Ende.LIEGT


func pruefe() -> void:
	var teilnehmer := [
		{name = "A", links = false}, {name = "B", links = false}, {name = "C", links = true}
	]
	var runde := Runde.new(teilnehmer, Vector3.ZERO)
	var a := runde.spieler[0]
	var b := runde.spieler[1]
	var c := runde.spieler[2]
	erwarte("A beginnt am Abschlag", runde.naechster(KORB) == a)
	runde.werte(a, LIEGT, Vector3(0, 0, -80))
	erwarte("Danach schlägt B ab", runde.naechster(KORB) == b)
	runde.werte(b, LIEGT, Vector3(0, 0, -50))
	erwarte("Danach schlägt C ab", runde.naechster(KORB) == c)
	runde.werte(c, Flugbahn.Ende.WASSER, Vector3(0, 0, -60))
	erwarte("Wasser kostet einen Strafwurf", c.strafen == 1 and c.wurfzahl() == 2)
	erwarte("Nach Wasser geht es von der alten Lage weiter", c.lage == Vector3.ZERO)
	erwarte("C liegt am weitesten zurück und wirft", runde.naechster(KORB) == c)
	runde.werte(c, LIEGT, Vector3(0, 0, -90))
	erwarte("Der Weiteste vom Korb wirft", runde.naechster(KORB) == b)
	runde.werte(b, Flugbahn.Ende.KORB, KORB)
	erwarte("Wer eingelocht hat, setzt aus", runde.naechster(KORB) == a)
	runde.werte(a, Flugbahn.Ende.KORB, KORB)
	runde.werte(c, Flugbahn.Ende.KORB, KORB)
	erwarte("Die Runde ist beendet", runde.naechster(KORB) == null and runde.ist_beendet())
	var plaetze := runde.rangliste().map(func(p: Runde.Platz) -> int: return p.nummer)
	erwarte("Gleiche Wurfzahl teilt den Platz", plaetze == [1, 1, 3], str(plaetze))
	var letzter := runde.rangliste()[2].spieler
	erwarte("C ist Dritter mit vier Würfen", letzter == c and c.wurfzahl() == 4)
	erwarte("Weitester Wurf wird gemerkt", c.weitester_wurf == 90.0)
