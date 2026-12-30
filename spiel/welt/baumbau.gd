# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Baumbau
extends RefCounted
## Lässt Bäume wachsen. Jede Funktion liefert zwei Netze: [Rinde, Laub].
##
## Zu jeder Art gibt es ein feines Netz für die Nähe und ein grobes für die Ferne.
## Gleicher Startwert und gleiche Höhe ergeben immer denselben Baum.

## Werte je Verzweigungsstufe des Laubbaums: Stamm, Hauptast, Nebenast, Zweig.
const ABSCHNITTE := [7, 5, 4, 3]
const SEITEN := [12, 7, 5, 3]
const UNRUHE := [.07, .16, .22, .25]
const AUFTRIEB := [.03, .09, .05, .0]
## Verzweigungen je Abschnitt, Anteil der alten Richtung und Länge der neuen Äste.
const GABELN := [3, 2, 2]
const RICHTUNGSANTEIL := [.55, .6, .6]
const ASTLAENGE := [.62, .52, .5]

var zufall: RandomNumberGenerator


func _init(p_zufall: RandomNumberGenerator) -> void:
	zufall = p_zufall


## Gleichmäßig verteilte Richtung.
static func zufallsrichtung(p_zufall: RandomNumberGenerator) -> Vector3:
	return Vector3(p_zufall.randfn(), p_zufall.randfn(), p_zufall.randfn()).normalized()


## Laubbaum aus der Nähe. karte: Größe der Blattkarten in Metern.
func laubbaum(startwert: int, hoehe: float, birke: bool, karte: float) -> Array:
	zufall.seed = startwert
	var ast := Ast.new()
	ast.rinde = Netzbau.beginne()
	ast.laub = Netzbau.beginne()
	ast.hoehe = hoehe
	ast.birke = birke
	ast.karte = karte
	ast.krone = Vector3(0, hoehe * .62, 0)
	var richtung := Vector3(zufall.randf_range(-.06, .06), 1, zufall.randf_range(-.06, .06))
	var laenge := hoehe * (.62 if birke else .5)
	var radius := hoehe * (.013 if birke else .021)
	_wachse(ast, Vector3(0, -.3, 0), richtung, laenge, radius, 0)
	return [ast.rinde.commit(), ast.laub.commit()]


## Laubbaum für die Ferne: ein Stamm und 70 große Blattkarten.
func laubbaum_fern(startwert: int, hoehe: float) -> Array:
	zufall.seed = startwert
	var rinde := Netzbau.beginne()
	var laub := Netzbau.beginne()
	var krone := Vector3(0, hoehe * .62, 0)
	Netzbau.rohr(
		rinde, Vector3(0, -.3, 0), Vector3(0, hoehe * .6, 0), hoehe * .02, hoehe * .008, 4, 0
	)
	for i in 70:
		var v := zufallsrichtung(zufall)
		var weite := pow(zufall.randf(), .4)
		var p := krone + Vector3(v.x * .27, v.y * .34, v.z * .27) * hoehe * weite
		var richtung := (v + zufallsrichtung(zufall) * .6).normalized()
		var seite := richtung.cross(zufallsrichtung(zufall)).normalized()
		var licht := clampf(.35 + (p - krone).length() / (hoehe * .36) * .65, .3, 1)
		Netzbau.blattkarte(
			laub,
			p - richtung * 1.3,
			richtung,
			seite,
			2.9,
			2.9,
			.1,
			krone - Vector3(0, hoehe * .1, 0),
			licht,
			1
		)
	return [rinde.commit(), laub.commit()]


## Fichte mit Astquirlen, die nach oben kürzer und steiler werden.
func fichte(startwert: int, hoehe: float, fern: bool) -> Array:
	zufall.seed = startwert
	var rinde := Netzbau.beginne()
	var laub := Netzbau.beginne()
	var radius := hoehe * .0145
	var n := 10
	for i in n:
		Netzbau.rohr(
			rinde,
			Vector3(0, hoehe * i / n - .2, 0),
			Vector3(0, hoehe * (i + 1) / n - .2, 0),
			radius * (1.35 if i == 0 else 1.0) * (1.0 - float(i) / n),
			radius * (1.0 - float(i + 1) / n) + .004,
			12,
			hoehe * i / n * .5
		)
	var y := hoehe * (.05 if fern else .10)
	var winkel := 0.0
	var aeste := 5 if fern else 9
	while y < hoehe * .985:
		var t := y / hoehe
		var kronenradius := hoehe * .215 * pow(1 - t, .82) + .18
		var mitte := Vector3(0, y - kronenradius * .5, 0)
		for i in aeste:
			winkel += TAU / aeste + zufall.randf_range(-.25, .25)
			var laenge := kronenradius * zufall.randf_range(.72, 1.18)
			var steigung := lerpf(-.12, .75, t * t)
			var richtung := Vector3(cos(winkel), steigung, sin(winkel)).normalized()
			var seite := richtung.cross(Vector3.UP).normalized()
			var ansatz := Vector3(0, y + zufall.randf_range(-.2, .2), 0)
			if not fern:
				var spitze := ansatz + richtung * laenge * .7 + Vector3.DOWN * .12 * laenge
				Netzbau.rohr(rinde, ansatz, spitze, .012 + .012 * laenge * .4, .004, 4, 0)
			Netzbau.blattkarte(
				laub,
				ansatz,
				richtung,
				seite.rotated(richtung, zufall.randf_range(-.35, .35)),
				laenge,
				laenge * .92,
				.26 * (1 - t),
				mitte,
				.28,
				1 if fern else 3
			)
			if not fern:
				# Zweite, hängende Karte, damit der Ast Tiefe bekommt
				var kippen := Vector3.UP * zufall.randf_range(-1.1, 1.1)
				Netzbau.blattkarte(
					laub,
					ansatz + richtung * laenge * .12,
					(richtung + Vector3.DOWN * .22).normalized(),
					(seite + kippen).normalized(),
					laenge * .82,
					laenge * .62,
					.3,
					mitte,
					.28,
					2
				)
		y += lerpf(.42, .2, t) * (hoehe / 17.0) * (2.4 if fern else 1.0)
	return [rinde.commit(), laub.commit()]


## Wächst einen Ast in Abschnitten und verzweigt sich dabei selbst. stufe: 0 Stamm bis 3 Zweig.
func _wachse(
	ast: Ast, start: Vector3, richtung: Vector3, laenge: float, radius: float, stufe: int
) -> void:
	var n: int = ABSCHNITTE[stufe]
	var p := start
	var uv := 0.0
	for i in n:
		var t := float(i) / n
		var r0 := radius * (1 - t * .62)
		var r1 := radius * (1 - (t + 1.0 / n) * .62)
		if stufe == 0 and i == 0:
			r0 *= 1.35
		var ende := p + richtung * laenge / n
		Netzbau.rohr(ast.rinde, p, ende, r0, r1, SEITEN[stufe], uv)
		uv += laenge / n * .5
		p = ende
		var ablenkung: Vector3 = zufallsrichtung(zufall) * UNRUHE[stufe]
		var haengen := Vector3.UP * .08 * stufe if ast.birke else Vector3.ZERO
		var neue_richtung: Vector3 = (
			(richtung + ablenkung + Vector3.UP * AUFTRIEB[stufe] - haengen).normalized()
		)
		# Der Stammfuß geht gerade in den Stamm über
		if stufe > 0 or i > 0:
			richtung = neue_richtung
		if stufe < 3 and (stufe > 0 or t > .32):
			for k in GABELN[stufe]:
				var seite := richtung.cross(zufallsrichtung(zufall)).normalized()
				var abzweig: Vector3 = (
					(richtung * RICHTUNGSANTEIL[stufe] + seite * 1.0 + Vector3.UP * .1).normalized()
				)
				var neue_laenge: float = (
					laenge * ASTLAENGE[stufe] * zufall.randf_range(.75, 1.15) * (1 - t * .3)
				)
				_wachse(ast, p, abzweig, neue_laenge, r1 * .52, stufe + 1)
		if stufe >= 2:
			for k in 2 if stufe == 3 else 1:
				_setze_blattkarte(ast, p, richtung)


func _setze_blattkarte(ast: Ast, p: Vector3, richtung: Vector3) -> void:
	var blattrichtung := (richtung + zufallsrichtung(zufall) * .8).normalized()
	var licht := clampf(.22 + .85 * (p - ast.krone).length() / (ast.hoehe * .36), .3, 1)
	var groesse := ast.karte * zufall.randf_range(.8, 1.2)
	Netzbau.blattkarte(
		ast.laub,
		p,
		blattrichtung,
		blattrichtung.cross(zufallsrichtung(zufall)).normalized(),
		groesse,
		groesse,
		.45 if ast.birke else .15,
		ast.krone - Vector3(0, ast.hoehe * .1, 0),
		licht,
		1
	)


## Gemeinsame Angaben für alle Äste eines Laubbaums.
class Ast:
	var rinde: SurfaceTool
	var laub: SurfaceTool
	var hoehe := 0.0
	var birke := false
	var karte := 0.0
	var krone := Vector3.ZERO
