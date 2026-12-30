# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Baum
extends RefCounted
## Ein Baum, wie ihn die Flugberechnung sieht: Stamm als Kegel, Krone als Kegel oder Kugel.

## Standort im Grundriss und Bodenhöhe.
var x := 0.0
var z := 0.0
var boden := 0.0
## Maße in Metern.
var hoehe := 0.0
var stammradius := 0.0
var kronenradius := 0.0
var nadelbaum := false


## Stammradius in der Höhe h über dem Boden. Der Stamm wird nach oben schlanker.
func stammradius_in(h: float) -> float:
	return stammradius * (1.0 - .6 * h / hoehe)


## Liegt der Punkt in der Krone? dx, dz: Abstand zum Stamm im Grundriss, h: Höhe über Boden.
func in_krone(dx: float, h: float, dz: float) -> bool:
	if nadelbaum:
		if h <= hoehe * .12:
			return false
		var breite := kronenradius * pow(maxf(0, 1.0 - h / hoehe), .82) * 1.1
		return sqrt(dx * dx + dz * dz) < breite
	return Vector3(dx, (h - hoehe * .62) * .85, dz).length() < kronenradius
