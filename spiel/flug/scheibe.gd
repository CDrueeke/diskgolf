# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Scheibe
extends RefCounted
## Eigenschaften der drei Scheiben.
##
## Die Beiwerte bestimmen Auftrieb, Widerstand und Kippmoment über dem Anstellwinkel an
## (Bogenmaß). Sie sind auf übliche Wurfweiten abgestimmt, nicht im Windkanal gemessen:
##   Auftrieb    = auftrieb[0] + auftrieb[1] * an
##   Widerstand  = widerstand[0] + widerstand[1] * (an + 0,05)²
##   Kippmoment  = kippmoment[0] + kippmoment[1] * an

enum { DRIVER, MIDRANGE, PUTTER }

## Radius aller Scheiben in der Flugberechnung, in Metern.
const RADIUS := .106
## werte: übliche Angaben zu Geschwindigkeit, Gleiten, Turn und Fade.
## tempo: Abwurf bei voller Kraft in m/s.
const ALLE := [
	{
		name = "Driver",
		werte = [12, 5, -1, 3],
		tempo = 28.5,
		auftrieb = [.13, 2.1],
		widerstand = [.050, 1.7],
		kippmoment = [-.0030, .065],
	},
	{
		name = "Midrange",
		werte = [5, 5, -1, 1],
		tempo = 24.5,
		auftrieb = [.15, 2.2],
		widerstand = [.070, 1.9],
		kippmoment = [-.0030, .055],
	},
	{
		name = "Putter",
		werte = [2, 3, 0, 1],
		tempo = 20.5,
		auftrieb = [.20, 2.5],
		widerstand = [.092, 2.2],
		kippmoment = [-.0025, .050],
	},
]
