# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends Pruefung
## Zusammenspiel von Flug und Landschaft: Korb, Bäume, Wasser, Boden und Grasdichte.
## Aufruf: godot --headless --path . --script tests/test_bahn.gd

var welt: Welt
var gelaende: Gelaende


func pruefe() -> void:
	welt = baue_welt()
	gelaende = welt.gelaende
	_pruefe_putts()
	_pruefe_hindernisse()
	_pruefe_staemme()
	_pruefe_erreichbarkeit()
	_pruefe_graeser()


## Punkt über dem Boden.
func _ueber(x: float, z: float, hoehe: float) -> Vector3:
	return gelaende.bodenpunkt(x, z) + Vector3.UP * hoehe


func _pruefe_putts() -> void:
	var korb := gelaende.korb
	for meter in [3.0, 6.0, 10.0]:
		var start := _ueber(korb.x + meter * .2, korb.z + meter * .98, 1.18)
		var richtung := atan2(korb.x - start.x, start.z - korb.z)
		var treffer := 0
		var versuche := 0
		for kraft in range(2, 20):
			for hoehe in range(-2, 12):
				var tempo := Flug.abwurftempo(Scheibe.PUTTER, kraft / 20.0, true)
				var wurf := Wurf.neu(start, Scheibe.PUTTER, tempo, richtung, hoehe * .05)
				versuche += 1
				if Flug.rechne(gelaende, wurf).ende == Flugbahn.Ende.KORB:
					treffer += 1
		erwarte(
			"Putt aus %d m möglich, aber nicht sicher" % meter,
			treffer > 4 and treffer < versuche * .7,
			"%d von %d" % [treffer, versuche]
		)
	var nah := _ueber(korb.x, korb.z + 4, 1.12)
	var hart := Flug.rechne(gelaende, Wurf.neu(nah, Scheibe.PUTTER, 24, 0, 0))
	erwarte("Zu harter Wurf bleibt nicht hängen", hart.ende != Flugbahn.Ende.KORB)


func _pruefe_hindernisse() -> void:
	var ufer := Wurf.neu(_ueber(-14, -50, 1.2), Scheibe.PUTTER, 16, -1.1, .05)
	var nass := Flug.rechne(gelaende, ufer)
	erwarte("Wasser wird erkannt", nass.ende == Flugbahn.Ende.WASSER, str(nass.ziel))
	var abschlag := Wurf.neu(_ueber(0, 0, 1.28), Scheibe.DRIVER, 24, .1, .12, .1)
	var im_boden := 0
	for ort in Flug.rechne(gelaende, abschlag).orte:
		if ort.y < gelaende.boden(ort.x, ort.z) - .05:
			im_boden += 1
	erwarte("Scheibe bleibt über dem Boden", im_boden == 0)


## Wirft gezielt auf 40 Stämme, jeweils aus 6 m in Brusthöhe.
func _pruefe_staemme() -> void:
	var getroffen := 0
	var ziele := 0
	for zelle in gelaende.baeume:
		for baum in gelaende.baeume[zelle]:
			if ziele >= 40 or absf(baum.x) > 40 or baum.z > 10:
				continue
			var start := _ueber(baum.x, baum.z + 6, 1.3)
			var im_see := start.y - 1.3 < Gelaende.WASSERSPIEGEL
			if im_see or absf(baum.boden - start.y) > 2:
				continue
			ziele += 1
			var bahn := Flug.rechne(gelaende, Wurf.neu(start, Scheibe.PUTTER, 18, 0, .03))
			if bahn.ereignisse.any(func(e: Flugbahn.Ereignis) -> bool: return e.klang == "holz"):
				getroffen += 1
	erwarte(
		"Stämme halten die Scheibe auf",
		getroffen >= ziele * .9 and ziele == 40,
		"%d von %d" % [getroffen, ziele]
	)


func _pruefe_erreichbarkeit() -> void:
	var start := _ueber(0, 0, 1.28)
	start.z = -1.7
	var nah_dran := 0
	var bester := INF
	for scheibe in [Scheibe.DRIVER, Scheibe.MIDRANGE]:
		for kraft in range(12, 21, 2):
			for richtung in range(-4, 12):
				for neigung in range(-2, 4):
					var tempo := Flug.abwurftempo(scheibe, kraft / 20.0, false)
					var wurf := Wurf.neu(start, scheibe, tempo, richtung * .035, .13, neigung * .12)
					var bahn := Flug.rechne(gelaende, wurf)
					var rest := bahn.ziel - gelaende.korb
					var abstand := Vector2(rest.x, rest.z).length()
					bester = minf(bester, abstand)
					if abstand < Flug.PUTTWEITE and bahn.ende == Flugbahn.Ende.LIEGT:
						nah_dran += 1
	erwarte(
		"Puttweite ist mit einem Wurf erreichbar",
		nah_dran > 5,
		"%d Würfe, bester %.1f m" % [nah_dran, bester]
	)


func _pruefe_graeser() -> void:
	welt.setze_grasdichte(1)
	welt.setze_sichtweite(1)
	var voll := _zaehle_graeser()
	welt.setze_grasdichte(.25)
	welt.setze_sichtweite(.5)
	var wenig := _zaehle_graeser()
	erwarte("Grasdichte wirkt", wenig.x < voll.x * .3, "%d von %d" % [wenig.x, voll.x])
	erwarte("Sichtweite wirkt", absf(wenig.y - voll.y * .5) < welt.graeser.size())


## x: gezeichnete Büschel, y: Summe der Sichtweiten.
func _zaehle_graeser() -> Vector2:
	var summe := Vector2.ZERO
	for knoten in welt.graeser:
		summe.x += knoten.multimesh.visible_instance_count
		summe.y += knoten.visibility_range_end
	return summe
