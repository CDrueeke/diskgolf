# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Baumtreffer
extends RefCounted
## Prüft, ob die Scheibe einen Stamm trifft oder durch Laub fliegt.

## Fliegt die Scheibe gerade durch Laub?
var im_laub := false
## Seitliche Ablenkung im Laub, je Krone neu gewürfelt, -1 bis 1.
var ablenkung := 0.0
var _gelaende: Gelaende
var _zufall := RandomNumberGenerator.new()
var _letzter_stamm: Baum


## Der Zufall hängt nur vom Wurf ab, damit gleiche Würfe gleich verlaufen.
func _init(gelaende: Gelaende, wurf: Wurf) -> void:
	_gelaende = gelaende
	_zufall.seed = hash(
		[
			snappedf(wurf.start.x, .01),
			snappedf(wurf.tempo, .01),
			snappedf(wurf.richtung, .001),
			snappedf(wurf.neigung, .001)
		]
	)


## Trifft der Schritt von "vorher" nach "ort" einen Stamm? Sonst null.
## Jeder Stamm zählt nur einmal hintereinander.
func stammtreffer(vorher: Vector3, ort: Vector3, tempo: Vector3) -> Stammtreffer:
	for baum in _gelaende.baeume_bei(ort):
		var h: float = ort.y - baum.boden
		if h > baum.hoehe or h < -1 or baum == _letzter_stamm:
			continue
		# Nächster Punkt des Schritts, damit schnelle Scheiben nicht hindurchspringen
		var a := Vector2(vorher.x, vorher.z)
		var stamm := Vector2(baum.x, baum.z)
		var schritt := Vector2(ort.x, ort.z) - a
		var u := clampf((stamm - a).dot(schritt) / maxf(schritt.length_squared(), 1e-9), 0, 1)
		var abstand := a + schritt * u - stamm
		var radius: float = baum.stammradius_in(h) + Scheibe.RADIUS * .8
		if abstand.length() >= radius:
			continue
		_letzter_stamm = baum
		return _pralle_ab(baum, Vector3(abstand.x, 0, abstand.y), radius, ort.y, tempo)
	return null


## Liegt der Ort in einer Krone? Beim Eintritt wird die Ablenkung neu bestimmt.
func pruefe_laub(ort: Vector3) -> bool:
	var laub := false
	for baum in _gelaende.baeume_bei(ort):
		var h: float = ort.y - baum.boden
		if h > baum.hoehe or h < -1:
			continue
		if baum.in_krone(ort.x - baum.x, h, ort.z - baum.z):
			laub = true
			break
	if laub and not im_laub:
		ablenkung = _zufall.randf_range(-1, 1)
	im_laub = laub
	return laub


func _pralle_ab(
	baum: Baum, abstand: Vector3, radius: float, y: float, tempo: Vector3
) -> Stammtreffer:
	var t := Stammtreffer.new()
	t.normale = -Vector3(tempo.x, 0, tempo.z).normalized()
	if abstand.length() > .001:
		t.normale = abstand.normalized()
	var aufprall := tempo.dot(t.normale)
	t.tempo = tempo
	if aufprall < 0:
		t.wucht = -aufprall
		t.tempo = (tempo - t.normale * aufprall * 1.32) * .55
		t.tempo.y = minf(t.tempo.y, 1.0)
	t.ort = Vector3(baum.x + t.normale.x * radius, y, baum.z + t.normale.z * radius)
	return t


## Ergebnis eines Zusammenstoßes mit einem Stamm.
class Stammtreffer:
	## Zeigt vom Stamm weg.
	var normale := Vector3.ZERO
	## Ort und Geschwindigkeit nach dem Abprallen.
	var ort := Vector3.ZERO
	var tempo := Vector3.ZERO
	## Tempo auf den Stamm zu, 0 bei einem Streifen.
	var wucht := 0.0
