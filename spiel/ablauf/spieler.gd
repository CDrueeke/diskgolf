# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Spieler
extends RefCounted
## Ein Teilnehmer und sein Stand in der laufenden Runde.

var name := ""
var linkshaender := false
var farbe := Color.WHITE
## Platz in der Reihenfolge am Abschlag.
var nummer := 0
## Von hier wird als Nächstes geworfen.
var lage := Vector3.ZERO
var wuerfe := 0
var strafen := 0
## Weitester gültiger Wurf in Metern.
var weitester_wurf := 0.0
var fertig := false


## Gezählte Würfe einschließlich der Strafwürfe.
func wurfzahl() -> int:
	return wuerfe + strafen


## Entfernung im Grundriss.
func abstand_zu(punkt: Vector3) -> float:
	return Vector2(lage.x - punkt.x, lage.z - punkt.z).length()
