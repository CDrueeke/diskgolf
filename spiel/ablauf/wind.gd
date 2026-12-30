# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Wind
extends RefCounted
## Wind einer Runde. Er schwankt von Wurf zu Wurf leicht um eine Grundrichtung.

## Wind, mit dem der nächste Wurf gerechnet wird, in m/s.
var jetzt := Vector3.ZERO
var _grund := Vector3.ZERO


## Bestimmt den Grundwind nach den Einstellungen. zum_korb: Blickrichtung vom Abschlag.
func beginne_runde(zum_korb: Vector3) -> void:
	var w := Einstellungen.werte
	# Zufall, Vorn, Hinten, Links, Rechts: Herkunft bezogen auf die Blickrichtung
	var winkel: float = [randf() * TAU, PI, 0.0, -PI / 2, PI / 2][w.windher]
	var staerke: float = w.wind
	if w.windart == Einstellungen.Windvorgabe.ZUFAELLIG:
		staerke = randf_range(0, w.wind)
	_grund = zum_korb.rotated(Vector3.UP, winkel) * staerke
	schwanke()


## Neue Böe vor jedem Wurf.
func schwanke() -> void:
	var boeen: float = Einstellungen.werte.boeen
	var drehung := randfn(0, boeen * .5)
	jetzt = _grund.rotated(Vector3.UP, drehung) * randf_range(1 - boeen, 1 + boeen)
	bewege_pflanzen()


## Gibt den Wind an die Shader für Gras, Laub und Wasser weiter.
func bewege_pflanzen() -> void:
	var v := Vector2(jetzt.x, jetzt.z)
	var ausschlag: float = (.25 + v.length() * .45) * Einstellungen.werte.pflanzen
	RenderingServer.global_shader_parameter_set("wind_staerke", ausschlag)
	if v.length() > .05:
		RenderingServer.global_shader_parameter_set("wind_richtung", v.normalized())
