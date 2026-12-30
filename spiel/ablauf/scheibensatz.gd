# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Scheibensatz
extends Node3D
## Alle sichtbaren Scheiben: die geworfene und je eine kleine Marke für die Mitspieler.

## Umdrehungen der gezeigten Scheibe je Meter und Obergrenze je Sekunde, im Bogenmaß.
## Langsamer als gerechnet, sonst wäre der Aufdruck nur ein Flimmern.
const DREHUNG_JE_METER := 3.2
const DREHUNG_MAX := 60.0

var _scheiben: Array[MeshInstance3D] = []
var _marken: Array[MeshInstance3D] = []
## Drehwinkel der fliegenden Scheibe.
var _drehwinkel := 0.0


func _init() -> void:
	for art in Scheibe.ALLE.size():
		_scheiben.append(Scheibennetz.stelle_auf(self, art))
	for farbe in Runde.FARBEN:
		var marke := Scheibennetz.stelle_auf(self, Scheibe.PUTTER)
		marke.material_override = Stoffe.einfarbig(farbe, .4)
		_marken.append(marke)
	verbirg_alle()


func verbirg_alle() -> void:
	for s in _scheiben + _marken:
		s.visible = false


## Zeigt nur die Scheibe dieser Art, die Marken bleiben unverändert.
func waehle(art: int) -> void:
	for i in _scheiben.size():
		_scheiben[i].visible = i == art


## Legt eine Marke an die Lage aller, die unterwegs, aber nicht an der Reihe sind.
func lege_marken(runde: Runde, am_zug: Spieler, gelaende: Gelaende) -> void:
	for i in _marken.size():
		_marken[i].visible = false
		if i >= runde.spieler.size():
			continue
		var s := runde.spieler[i]
		if s != am_zug and s.wuerfe > 0 and not s.fertig:
			_marken[i].visible = true
			_marken[i].position = gelaende.bodenpunkt(s.lage.x, s.lage.z) + Vector3.UP * .03


## Hält die Scheibe vor die Kamera, beim Ausholen etwas näher.
func halte(kamera: Camera3D, hand: Wurfhand) -> void:
	waehle(hand.scheibe)
	var blick := kamera.global_basis
	var seite := -1 if hand.linkshaender else 1
	var ort := Vector3(
		(.20 - hand.kraft * .05) * seite, -.165 + hand.kraft * .01, -.90 + hand.kraft * .12
	)
	var vor := Vector3(-blick.z.x, 0, -blick.z.z).normalized()
	var quer := vor.cross(Vector3.UP)
	# Etwas zum Spieler gekippt, damit die Oberseite zu sehen ist
	var form := Basis(vor, deg_to_rad(hand.neigung) + .10 * seite)
	form *= Basis(quer, .06 + deg_to_rad(hand.nase)) * Basis(Vector3.UP, .8)
	_scheiben[hand.scheibe].global_transform = Transform3D(form, kamera.position + blick * ort)


## Zeigt die fliegende Scheibe. achse: ihre Drehachse, vor: Flugrichtung als Bezug.
func fliege(art: int, ort: Vector3, achse: Vector3, vor: Vector3) -> void:
	var x := vor.cross(achse)
	if x.length() <= .01:
		x = achse.cross(Vector3(.3, .1, 1))
	x = x.normalized()
	var form := Basis(x, achse, x.cross(achse)) * Basis(Vector3.UP, _drehwinkel)
	_scheiben[art].global_transform = Transform3D(form, ort)


func drehe(drehsinn: float, tempo: float, dt: float) -> void:
	_drehwinkel += drehsinn * dt * minf(DREHUNG_MAX, tempo * DREHUNG_JE_METER)
