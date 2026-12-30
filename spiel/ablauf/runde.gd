# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Runde
extends RefCounted
## Eine Bahn mit 1 bis 8 Spielern am selben Rechner.
##
## Reihenfolge nach Wettkampfregel: am Abschlag der Reihe nach, danach wirft immer,
## wer am weitesten vom Korb entfernt liegt.

const HOECHSTZAHL := 8
const FARBEN: Array[Color] = [
	Color("ff6a2e"),
	Color("3fa7ff"),
	Color("ffd23f"),
	Color("e0529c"),
	Color("5fd38d"),
	Color("b58cff"),
	Color("f4f4f0"),
	Color("39d0d0"),
]

var spieler: Array[Spieler] = []


## teilnehmer: [{name, links}, ...] in der Reihenfolge am Abschlag.
func _init(teilnehmer: Array, abschlag: Vector3) -> void:
	for i in teilnehmer.size():
		var s := Spieler.new()
		s.name = teilnehmer[i].name
		s.linkshaender = teilnehmer[i].links
		s.farbe = FARBEN[i % HOECHSTZAHL]
		s.nummer = i
		s.lage = abschlag
		spieler.append(s)


## Wer ist dran? null, wenn alle eingelocht haben.
func naechster(korb: Vector3) -> Spieler:
	for s in spieler:
		if s.wuerfe == 0:
			return s
	var weitester: Spieler = null
	for s in spieler:
		if s.fertig:
			continue
		if weitester == null or s.abstand_zu(korb) > weitester.abstand_zu(korb):
			weitester = s
	return weitester


func ist_beendet() -> bool:
	return spieler.all(func(s: Spieler) -> bool: return s.fertig)


## Trägt einen Wurf ein. Wasser und Aus kosten einen Strafwurf, es geht von der alten
## Lage weiter.
func werte(s: Spieler, ende: Flugbahn.Ende, ziel: Vector3) -> void:
	s.wuerfe += 1
	match ende:
		Flugbahn.Ende.KORB:
			s.fertig = true
		Flugbahn.Ende.LIEGT:
			s.weitester_wurf = maxf(s.weitester_wurf, s.abstand_zu(ziel))
			s.lage = ziel
		_:
			s.strafen += 1


## Alle Spieler, die wenigsten Würfe zuerst. Gleiche Wurfzahl teilt sich den Platz.
func rangliste() -> Array[Platz]:
	var sortiert := spieler.duplicate()
	sortiert.sort_custom(_liegt_vor)
	var liste: Array[Platz] = []
	for i in sortiert.size():
		var platz := Platz.new()
		platz.spieler = sortiert[i]
		platz.nummer = i + 1
		if i > 0 and sortiert[i].wurfzahl() == sortiert[i - 1].wurfzahl():
			platz.nummer = liste[i - 1].nummer
		liste.append(platz)
	return liste


static func _liegt_vor(a: Spieler, b: Spieler) -> bool:
	if a.wurfzahl() == b.wurfzahl():
		return a.nummer < b.nummer
	return a.wurfzahl() < b.wurfzahl()


## Eintrag der Rangliste.
class Platz:
	var nummer := 1
	var spieler: Spieler
