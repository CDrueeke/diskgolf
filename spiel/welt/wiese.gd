# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Wiese
extends RefCounted
## Kurzes Gras auf der Bahn, hohes Gras und gescannte Grasbüschel daneben.

## Kantenlänge der Zellen, die gemeinsam ein- und ausgeblendet werden.
const FELD := 9
const VERSUCHE := 100000

var gelaende: Gelaende
var zufall: RandomNumberGenerator
var streuer: Streuer
## Alle Grasknoten, deren Dichte sich einstellen lässt.
var graeser: Array[MultiMeshInstance3D] = []
var _lang := {}
var _kurz := {}


func _init(p_gelaende: Gelaende, p_zufall: RandomNumberGenerator, p_streuer: Streuer) -> void:
	gelaende = p_gelaende
	zufall = p_zufall
	streuer = p_streuer


func pflanze() -> void:
	zufall.seed = 5
	var stoff_lang := (
		Stoffe
		. shader(
			"gras",
			{
				fuss = Color(.18, .27, .085),
				spitze = Color(.30, .43, .15),
				trocken = Color(.46, .47, .22),
				licht_unten = .7,
			}
		)
	)
	var stoff_kurz := (
		Stoffe
		. shader(
			"gras",
			{
				biegung = .004,
				licht_unten = .85,
				fuss = Color(.19, .29, .085),
				spitze = Color(.29, .42, .14),
				trocken = Color(.40, .46, .19),
			}
		)
	)
	var stoff_scan := (
		Stoffe
		. laub(
			"grasbueschel",
			{
				toenung = Color(1.3, 1.5, 1.05),
				durchscheinen = .7,
				felder = 4.0,
				relief = .35,
				wind = .02,
			}
		)
	)
	_verteile()
	var gescannt := _waehle_fuer_scan()
	_stelle_auf(_kreuzkarten(), stoff_scan, gescannt, 60)
	var bueschel_lang := _halmbueschel(9, .38, .16, .0026)
	var bueschel_kurz := _halmbueschel(26, .055, .13, .0026)
	_stelle_auf(bueschel_lang, stoff_lang, _lang, 55)
	_stelle_auf(bueschel_kurz, stoff_kurz, _kurz, 38)


## Verteilt die Büschel nach gemähter und ungemähter Fläche.
func _verteile() -> void:
	for i in VERSUCHE:
		var z := zufall.randf_range(-124, 16)
		var x := gelaende.bahnmitte(z) + zufall.randf_range(-27, 27)
		var auf_abschlag := absf(x) < 1.0 and absf(z) < 2.2
		if auf_abschlag or gelaende.seenaehe(x, z) < 1.0:
			continue
		var gemaeht := gelaende.gemaeht(x, z)
		var feld := [floori(x / FELD), floori(z / FELD)]
		var drehung := Basis(Vector3.UP, zufall.randf() * TAU)
		if gemaeht > .5:
			var form := Vector3(1.7, zufall.randf_range(.8, 1.2), 1.7)
			var lage := Transform3D(drehung.scaled(form), gelaende.bodenpunkt(x, z))
			_kurz.get_or_add(feld, []).append(lage)
			continue
		# Im Schatten der Bäume steht weniger Gras
		if gelaende.abseits(x, z) > 19 and zufall.randf() < .6:
			continue
		var wuchs := 1.0 + gelaende.rauschen.get_noise_2d(x * 6, z * 6) * .9
		var hoehe := zufall.randf_range(.45, 1.1) * wuchs * (1.0 - gemaeht)
		if hoehe > .12:
			var ort := Vector3(x, gelaende.boden(x, z) - .01, z)
			_lang.get_or_add(feld, []).append(
				Transform3D(drehung.scaled(Vector3(1.4, hoehe, 1.4)), ort)
			)


## Stellt neben knapp zwei Drittel der hohen Büschel ein gescanntes.
func _waehle_fuer_scan() -> Dictionary:
	var auswahl := {}
	for feld in _lang:
		for lage in _lang[feld]:
			if zufall.randf() < .62:
				var form: Basis = lage.basis * zufall.randf_range(.8, 1.15)
				var versatz := Vector3(
					zufall.randf_range(-.15, .15), -.015, zufall.randf_range(-.15, .15)
				)
				auswahl.get_or_add(feld, []).append(Transform3D(form, lage.origin + versatz))
	return auswahl


func _stelle_auf(netz: Mesh, stoff: Material, lagen: Dictionary, sichtweite: float) -> void:
	for feld in lagen:
		graeser.append(streuer.setze(netz, stoff, lagen[feld], 0, sichtweite, false))


## Drei gekreuzte Karten für die gescannten Büschel.
func _kreuzkarten() -> ArrayMesh:
	var st := Netzbau.beginne()
	for i in 3:
		var winkel := i * PI / 3
		var seite := Vector3(cos(winkel), 0, sin(winkel)) * .29
		var tiefe := Vector3(-sin(winkel), 0, cos(winkel)) * .05
		# Je Ecke: links oder rechts, unten oder oben
		for ecke in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
			var oben: int = ecke[1]
			st.set_normal((Vector3.UP * 1.6 + tiefe * 4).normalized())
			st.set_color(Color(.7 + .3 * oben, 0, 0))
			st.set_uv(Vector2((ecke[0] + 1) * .5, 1.0 - oben))
			st.add_vertex(seite * ecke[0] + tiefe * (1.0 - oben * .5) + Vector3.UP * .56 * oben)
	return st.commit()


## Büschel aus n einzelnen Halmen. streuung: Radius am Boden, breite: halbe Halmbreite.
func _halmbueschel(n: int, hoehe: float, streuung: float, breite: float) -> ArrayMesh:
	var st := Netzbau.beginne()
	for i in n:
		var winkel := zufall.randf() * TAU
		var fuss := Vector3(cos(winkel), 0, sin(winkel)) * streuung * sqrt(zufall.randf())
		var drehung := zufall.randf() * TAU
		var richtung := Vector3(cos(drehung), 0, sin(drehung))
		var seite := richtung.cross(Vector3.UP)
		var laenge := hoehe * zufall.randf_range(.55, 1.15)
		var biegung := zufall.randf_range(.1, .65) * laenge
		for k in 3:
			var t0 := k / 3.0
			var t1 := (k + 1) / 3.0
			var p0 := _halmpunkt(fuss, richtung, laenge, biegung, t0)
			var p1 := _halmpunkt(fuss, richtung, laenge, biegung, t1)
			var b0 := seite * breite * (1 - t0 * .9)
			var b1 := seite * breite * (1 - t1 * .9)
			for ecke in [
				[p0 - b0, t0],
				[p0 + b0, t0],
				[p1 + b1, t1],
				[p0 - b0, t0],
				[p1 + b1, t1],
				[p1 - b1, t1]
			]:
				st.set_normal(richtung)
				st.set_uv(Vector2(0, ecke[1]))
				st.add_vertex(ecke[0])
	return st.commit()


## Punkt auf einem gebogenen Halm. t: 0 am Fuß, 1 an der Spitze.
func _halmpunkt(
	fuss: Vector3, richtung: Vector3, laenge: float, biegung: float, t: float
) -> Vector3:
	return fuss + Vector3.UP * laenge * t * (1 - .18 * t) + richtung * biegung * t * t
