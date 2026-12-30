# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Wurf
extends RefCounted
## Alle Angaben, aus denen Flug.rechne() eine Flugbahn bestimmt.
## Längen in Metern, Winkel im Bogenmaß, Geschwindigkeiten in m/s.

## Drehsinn von oben gesehen. Rückhand mit rechts dreht im Uhrzeigersinn.
const IM_UHRZEIGERSINN := -1.0
const GEGEN_UHRZEIGERSINN := 1.0

## Ort der Scheibe beim Loslassen.
var start := Vector3.ZERO
## Stelle in Scheibe.ALLE.
var scheibe := Scheibe.DRIVER
var tempo := 0.0
## Richtung im Grundriss: 0 zeigt nach -z, positiv nach rechts.
var richtung := 0.0
## Abwurfwinkel über der Waagrechten.
var hoehe := 0.0
## Seitliche Neigung der Scheibe, nach rechts positiv.
var neigung := 0.0
## Winkel, um den der Bug der Scheibe über der Flugbahn steht.
var nase := 0.0
var drehsinn := IM_UHRZEIGERSINN
var wind := Vector3.ZERO


static func neu(
	p_start: Vector3,
	p_scheibe: int,
	p_tempo: float,
	p_richtung: float,
	p_hoehe: float,
	p_neigung := 0.0,
	p_wind := Vector3.ZERO
) -> Wurf:
	var w := Wurf.new()
	w.start = p_start
	w.scheibe = p_scheibe
	w.tempo = p_tempo
	w.richtung = p_richtung
	w.hoehe = p_hoehe
	w.neigung = p_neigung
	w.wind = p_wind
	return w


## Ort der Scheibe beim Loslassen, wenn der Spieler auf "lage" steht.
static func abwurfort(lage: Vector3, p_richtung: float, linkshaender: bool) -> Vector3:
	var seite := -1 if linkshaender else 1
	var nach_rechts := Vector3(cos(p_richtung) * .28 * seite, 1.18, sin(p_richtung) * .28 * seite)
	return lage + nach_rechts + Vector3(sin(p_richtung), 0, -cos(p_richtung)) * .5
