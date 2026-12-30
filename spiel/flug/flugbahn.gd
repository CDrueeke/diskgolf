# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Flugbahn
extends RefCounted
## Ergebnis einer Flugberechnung: der Weg der Scheibe Bild für Bild und was dabei geschah.

enum Ende { LIEGT, KORB, WASSER, AUS }

## Ort und Drehachse der Scheibe zu jedem Bild.
var orte := PackedVector3Array()
var achsen := PackedVector3Array()
## Treffer und Aufpraller in zeitlicher Reihenfolge.
var ereignisse: Array[Ereignis] = []
var ende := Ende.LIEGT
var ziel := Vector3.ZERO
## Bilder je Sekunde.
var takt := 0.0

# Kennwerte für die Anzeige
var abwurftempo := 0.0
## Umdrehungen je Minute beim Abwurf.
var umdrehungen := 0.0
## Höchster Punkt über dem Abwurf in Metern.
var scheitel := 0.0
## Dauer in Sekunden.
var dauer := 0.0


func fuege_bild_an(ort: Vector3, achse: Vector3) -> void:
	orte.append(ort)
	achsen.append(achse)


## klang: Name einer Datei in ton/. staerke: 0 bis 1.
func melde(klang: String, staerke: float) -> void:
	var e := Ereignis.new()
	e.bild = orte.size()
	e.klang = klang
	e.staerke = staerke
	ereignisse.append(e)


## Hat die Scheibe einen Stamm oder Laub berührt?
func traf_baum() -> bool:
	return ereignisse.any(func(e: Ereignis) -> bool: return e.klang in ["holz", "laub"])


## Etwas, das man hört: Bildnummer, Klang und Lautstärke.
class Ereignis:
	var bild := 0
	var klang := ""
	var staerke := 0.0
