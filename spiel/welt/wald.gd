# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Wald
extends RefCounted
## Verteilt die Bäume und meldet sie dem Gelände für die Kollisionsprüfung.
##
## Nahe der Bahn steht jeder Baum zweimal da: fein für die Nähe, grob für die Ferne.
## Weiter draußen gibt es nur die grobe Fassung ohne Schatten.

## Abstand des Pflanzrasters und halbe Breite des Waldes.
const RASTER := 4.6
const AUSDEHNUNG := 260
## Von Hand gesetzte Bäume an der Bahn: [x, z, Art, Größe].
const EINZELBAEUME := [
	[-17, -14, 5, .95],
	[12.5, -30, 4, .8],
	[13.5, -58, 5, .9],
	[21, -84, 0, .8],
	[2.5, -108, 4, .9],
	[20, -107, 1, 1.0],
	[-13, -3, 1, .7],
]

var gelaende: Gelaende
var zufall: RandomNumberGenerator
var streuer: Streuer
var _arten: Array[Baumart] = []
## Lagen je [Art, Feld x, Feld z], getrennt nach feiner, grober und ferner Fassung.
var _nah := {}
var _grob := {}
var _fern := {}


func _init(p_gelaende: Gelaende, p_zufall: RandomNumberGenerator, p_streuer: Streuer) -> void:
	gelaende = p_gelaende
	zufall = p_zufall
	streuer = p_streuer


func pflanze() -> void:
	_zuechte_arten()
	zufall.seed = 77
	_verteile()
	for e in EINZELBAEUME:
		_setze_baum(e[2], float(e[0]), float(e[1]), float(e[3]), float(e[3]))
	for feld in _nah:
		var art := _arten[feld[0]]
		for i in 2:
			streuer.setze(art.nah[i], art.stoffe[i], _nah[feld], 0, Streuer.NAHGRENZE)
	for feld in _grob:
		var art := _arten[feld[0]]
		for i in 2:
			streuer.setze(art.fern[i], art.stoffe[i], _grob[feld], Streuer.NAHGRENZE, 0)
	for feld in _fern:
		var art := _arten[feld[0]]
		for i in 2:
			streuer.setze(art.fern[i], art.stoffe[i], _fern[feld], 0, 0, false)


## Drei Fichten, zwei Laubbäume und eine Birke. Die Nummer ist die Stelle in der Liste.
func _zuechte_arten() -> void:
	var fichtenrinde := Stoffe.shader(
		"rinde",
		{
			farbe_textur = Stoffe.textur("rinde_fichte"),
			normalen_textur = Stoffe.textur("rinde_fichte_n"),
			toenung = Color(1.25, 1.2, 1.15),
			relief = 1.4
		}
	)
	var laubrinde := Stoffe.scan("rinde_laub", .92, Color.WHITE, 1.3)
	var birkenrinde := Stoffe.scan("rinde_moos", .92, Color(1.1, 1.1, 1.05), 1.2)
	var blaetter := Stoffe.laub(
		"laub_a", {toenung = Color(1.05, 1.06, 1.2), durchscheinen = .85, wind = .012}
	)
	var birkenlaub := Stoffe.laub(
		"laub_b", {toenung = Color(1.15, 1.12, 1.25), durchscheinen = .9, wind = .018}
	)
	var nadeln := Stoffe.laub("ast_fichte", {durchscheinen = .3, wind = .006})
	var bau := Baumbau.new(zufall)
	# Je Fichte: Startwert fein, Startwert grob, Höhe
	for f in [[1, 7, 19], [2, 7, 15], [3, 8, 23]]:
		var art := Baumart.new()
		art.nah = bau.fichte(f[0], f[2], false)
		art.fern = bau.fichte(f[1], f[2], true)
		art.stoffe = [fichtenrinde, nadeln]
		art.hoehe = f[2]
		art.stammanteil = .0145
		art.kronenanteil = .17
		art.nadelbaum = true
		_arten.append(art)
	# Je Laubbaum: Startwert, Höhe, Blattkarte, Birke
	for l in [[4, 15, 1.05, false], [5, 17, 1.1, false], [6, 14, .8, true]]:
		var birke: bool = l[3]
		var art := Baumart.new()
		art.nah = bau.laubbaum(l[0], l[1], birke, l[2])
		art.fern = bau.laubbaum_fern(9, l[1])
		art.stoffe = [birkenrinde, birkenlaub] if birke else [laubrinde, blaetter]
		art.hoehe = l[1]
		art.stammanteil = .013 if birke else .021
		art.kronenanteil = .26 if birke else .29
		_arten.append(art)


func _verteile() -> void:
	var rand := int(AUSDEHNUNG / RASTER)
	for i in range(-rand, rand):
		for j in range(-rand - 8, int(150 / RASTER)):
			var x := i * RASTER + zufall.randf_range(-1.9, 1.9)
			var z := j * RASTER + zufall.randf_range(-1.9, 1.9)
			if not _ist_waldboden(x, z):
				continue
			if gelaende.abseits(x, z) > 140 and zufall.randf() < .4:
				continue
			# Das Rauschen bildet Gruppen von Laubbäumen im Fichtenwald
			var laubanteil := .28 + gelaende.rauschen.get_noise_2d(x * 1.3 + 300, z * 1.3) * .7
			var laubbaum := zufall.randf() < laubanteil
			var art := zufall.randi_range(3, 5) if laubbaum else zufall.randi_range(0, 2)
			var breite := zufall.randf_range(.72, 1.18)
			_setze_baum(art, x, z, breite, breite * zufall.randf_range(.92, 1.12))


## Frei bleiben die Bahn, der See und die Plätze um Abschlag und Korb.
func _ist_waldboden(x: float, z: float) -> bool:
	var bahnbreite := 18.0 + gelaende.rauschen.get_noise_2d(x * 2, z * 2) * 9.0
	if z < 16 and z > -122 and gelaende.abseits(x, z) < bahnbreite:
		return false
	var p := Vector2(x, z)
	return (
		p.distance_to(Gelaende.KORB) >= 13 and gelaende.seenaehe(x, z) >= 1.24 and p.length() >= 7
	)


func _setze_baum(nummer: int, x: float, z: float, breite: float, hoehe: float) -> void:
	var fuss := gelaende.bodenpunkt(x, z)
	var drehung := Basis(Vector3.UP, zufall.randf() * TAU)
	var lage := Transform3D(drehung.scaled(Vector3(breite, hoehe, breite)), fuss)
	var abseits := gelaende.abseits(x, z)
	if abseits < 60 and z > -185 and z < 60:
		var feld := [nummer, floori(x / 20), floori(z / 20)]
		_nah.get_or_add(feld, []).append(lage)
		_grob.get_or_add(feld, []).append(lage)
	else:
		_fern.get_or_add([nummer, floori(x / 65), floori(z / 65)], []).append(lage)
	# Weiter draußen kommt keine Scheibe mehr hin
	if abseits < 75:
		gelaende.fuege_baum_hinzu(_arten[nummer].als_baum(fuss, breite, hoehe))


## Netze, Materialien und Maße einer Baumart.
class Baumart:
	## Je zwei Einträge: Rinde und Laub.
	var nah: Array
	var fern: Array
	var stoffe: Array
	var hoehe := 0.0
	## Stamm- und Kronenradius als Anteil der Höhe.
	var stammanteil := 0.0
	var kronenanteil := 0.0
	var nadelbaum := false

	func als_baum(fuss: Vector3, breite: float, streckung: float) -> Baum:
		var baum := Baum.new()
		baum.x = fuss.x
		baum.z = fuss.z
		baum.boden = fuss.y
		baum.hoehe = hoehe * streckung
		baum.stammradius = hoehe * stammanteil * breite
		baum.kronenradius = hoehe * kronenanteil * breite
		baum.nadelbaum = nadelbaum
		return baum
