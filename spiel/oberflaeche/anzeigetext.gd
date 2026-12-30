# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Anzeigetext
extends RefCounted
## Zahlen und Ergebnisse in lesbarer Form, mit Komma, echtem Minuszeichen und Einheiten.

const FUSS_JE_METER := 3.28084
const MPH_JE_MS := 2.23694
const KMH_JE_MS := 3.6
## In Schritten von 45 Grad, beginnend mit Wind in Blickrichtung.
const WINDHERKUNFT := [
	"Rückenwind",
	"von links hinten",
	"von links",
	"von links vorn",
	"Gegenwind",
	"von rechts vorn",
	"von rechts",
	"von rechts hinten"
]
const ERGEBNISNAMEN := {-1: "Birdie", 0: "Par", 1: "Bogey", 2: "Doppelbogey"}


static func zahl(wert: float, stellen := 0) -> String:
	var text := String.num(wert, stellen).pad_decimals(stellen)
	return text.replace(".", ",").replace("-", "−")


## Länge in Metern oder Fuß, je nach Einstellung. stellen gilt nur für Meter.
static func strecke(meter: float, stellen := 0) -> String:
	if _in_fuss():
		return zahl(meter * FUSS_JE_METER) + " ft"
	return zahl(meter, stellen) + " m"


## Entfernung zum Korb, unter 20 m mit einer Nachkommastelle.
static func entfernung(meter: float) -> String:
	return strecke(meter, 1 if meter < 20 else 0)


## Geschwindigkeit aus m/s in km/h oder mph.
static func tempo(ms: float) -> String:
	if _in_fuss():
		return zahl(ms * MPH_JE_MS) + " mph"
	return zahl(ms * KMH_JE_MS) + " km/h"


## Windstärke in m/s oder mph.
static func wind(ms: float) -> String:
	if ms < .5:
		return "Windstill"
	return "Wind " + (tempo(ms) if _in_fuss() else zahl(ms, 1) + " m/s")


## Herkunft des Winds in Worten. zugrichtung: wohin er weht, im Bogenmaß bezogen auf die
## Blickrichtung, 0 nach vorn, positiv nach rechts.
static func windherkunft(zugrichtung: float) -> String:
	return WINDHERKUNFT[posmod(roundi(zugrichtung / (TAU / 8)), 8)]


static func seite(versatz: float) -> String:
	return "rechts" if versatz > 0 else "links"


static func winkel(grad: float) -> String:
	return zahl(roundi(grad)) + "°"


## Name eines Ergebnisses auf einer Bahn.
static func ergebnis(wuerfe: int, par: int) -> String:
	if wuerfe == 1:
		return "Ass"
	return ERGEBNISNAMEN.get(wuerfe - par, "%d über Par" % (wuerfe - par))


static func _in_fuss() -> bool:
	return Einstellungen.werte.einheit == Einstellungen.Einheit.ANGLOAMERIKANISCH
