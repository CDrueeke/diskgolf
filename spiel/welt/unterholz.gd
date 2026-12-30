# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Unterholz
extends RefCounted
## Verteilt gescannte Kräuter, Felsen und Totholz. Sie wirken nur auf das Aussehen.

## Je Art: Anzahl der Netze in modelle/ minus 1, Sichtweite in Metern (0 ohne Grenze),
## Kantenlänge der Zellen und ob sie Schatten wirft und immer stehen bleibt.
const ARTEN := {
	farn = {letztes = 3, sicht = 60.0, feld = 18.0, fest = false},
	staude = {letztes = 3, sicht = 40.0, feld = 14.0, fest = false},
	loewenzahn = {letztes = 2, sicht = 28.0, feld = 12.0, fest = false},
	scharbockskraut = {letztes = 2, sicht = 28.0, feld = 12.0, fest = false},
	moosfels_a = {letztes = 5, sicht = 0.0, feld = 45.0, fest = true},
	moosfels_b = {letztes = 6, sicht = 0.0, feld = 60.0, fest = true},
	stumpf = {letztes = 0, sicht = 80.0, feld = 45.0, fest = true},
	totholz = {letztes = 0, sicht = 60.0, feld = 45.0, fest = true},
}

var gelaende: Gelaende
var zufall: RandomNumberGenerator
var streuer: Streuer
## Kräuter, deren Dichte sich einstellen lässt.
var kraeuter: Array[MultiMeshInstance3D] = []
## Lagen je [Art, Netznummer, Feld x, Feld z].
var _lagen := {}


func _init(p_gelaende: Gelaende, p_zufall: RandomNumberGenerator, p_streuer: Streuer) -> void:
	gelaende = p_gelaende
	zufall = p_zufall
	streuer = p_streuer


func pflanze() -> void:
	zufall.seed = 31
	_verteile_farne()
	_verteile_blumen()
	_verteile_uferfelsen()
	_verteile_waldfunde()
	var stoffe := {
		farn = Stoffe.pflanze("farn", Color(1.05, 1.05, .9)),
		staude = Stoffe.pflanze("staude", Color(.8, .9, .7)),
		loewenzahn = Stoffe.pflanze("loewenzahn"),
		scharbockskraut = Stoffe.pflanze("scharbockskraut"),
		moosfels_a = Stoffe.scan("moosfels_a"),
		moosfels_b = Stoffe.scan("moosfels_b"),
		stumpf = Stoffe.scan("stumpf"),
		totholz = Stoffe.scan("totholz"),
	}
	for schluessel in _lagen:
		var name: String = schluessel[0]
		var art: Dictionary = ARTEN[name]
		var netz: Mesh = load("res://modelle/%s_%d.res" % [name, schluessel[1]])
		var knoten := streuer.setze(netz, stoffe[name], _lagen[schluessel], 0, art.sicht, art.fest)
		if not art.fest:
			kraeuter.append(knoten)


## Farne im Wald, Stauden am Waldrand.
func _verteile_farne() -> void:
	var rauschen := gelaende.rauschen
	for i in 15000:
		var z := zufall.randf_range(-140, 20)
		var x := gelaende.bahnmitte(z) + zufall.randf_range(-50, 50)
		var abseits := gelaende.abseits(x, z)
		var p := Vector2(x, z)
		if gelaende.seenaehe(x, z) < 1.15 or p.distance_to(Gelaende.KORB) < 8 or p.length() < 5:
			continue
		if abseits > 16 and rauschen.get_noise_2d(x * 5, z * 5) > .08:
			_setze("farn", x, z, .9, 1.7)
		elif abseits > 12 and abseits < 24 and rauschen.get_noise_2d(x * 4 + 70, z * 4) > .12:
			_setze("staude", x, z, 1.2, 2.4)


## Blumen im hohen Gras.
func _verteile_blumen() -> void:
	var rauschen := gelaende.rauschen
	for i in 9000:
		var z := zufall.randf_range(-122, 14)
		var x := gelaende.bahnmitte(z) + zufall.randf_range(-24, 24)
		if gelaende.gemaeht(x, z) > .4 or gelaende.seenaehe(x, z) < 1.12:
			continue
		if rauschen.get_noise_2d(x * 4, z * 4) > .14:
			_setze("loewenzahn", x, z, 1.0, 1.6)
		elif rauschen.get_noise_2d(x * 4 + 200, z * 4) > .16:
			_setze("scharbockskraut", x, z, 1.0, 1.6)


## Moosfelsen rund um den See, viele kleine und wenige große.
func _verteile_uferfelsen() -> void:
	for i in 620:
		var winkel := zufall.randf() * TAU
		var x := -44 + cos(winkel) * zufall.randf_range(23, 33)
		var z := -72 + sin(winkel) * zufall.randf_range(38, 50)
		if gelaende.seenaehe(x, z) > 1.15 or gelaende.seenaehe(x, z) < .9:
			continue
		var nummer := _netznummer("moosfels_b")
		_stelle_auf("moosfels_b", nummer, x, z, .12 + pow(zufall.randf(), 3) * .75, .16, .35)


## Felsen, Baumstümpfe und liegende Stämme im Wald.
func _verteile_waldfunde() -> void:
	for i in 420:
		var z := zufall.randf_range(-150, 30)
		var x := gelaende.bahnmitte(z) + zufall.randf_range(-60, 60)
		if gelaende.abseits(x, z) < 17 or gelaende.seenaehe(x, z) < 1.2:
			continue
		if zufall.randf() < .5:
			var nummer := _netznummer("moosfels_a")
			_stelle_auf("moosfels_a", nummer, x, z, .15 + pow(zufall.randf(), 2) * .6, .3, .2)
		elif zufall.randf() < .35:
			_stelle_auf("stumpf", 0, x, z, zufall.randf_range(.5, .9), .05)
		else:
			_stelle_auf("totholz", 0, x, z, zufall.randf_range(.8, 1.7), .03)


func _netznummer(art: String) -> int:
	return zufall.randi_range(0, ARTEN[art].letztes)


## Setzt eine Pflanze mit zufälligem Netz und zufälliger Größe.
func _setze(art: String, x: float, z: float, kleinste: float, groesste: float) -> void:
	_stelle_auf(art, _netznummer(art), x, z, zufall.randf_range(kleinste, groesste), 0.0)


## tiefe: Anteil der Größe, der im Boden steckt. kippen: größte Schräglage im Bogenmaß.
func _stelle_auf(
	art: String, nummer: int, x: float, z: float, groesse: float, tiefe: float, kippen := 0.0
) -> void:
	var drehung := Basis(Vector3.UP, zufall.randf() * TAU).scaled(Vector3.ONE * groesse)
	if kippen > 0:
		var achse := Baumbau.zufallsrichtung(zufall)
		drehung = Basis(achse, zufall.randf() * kippen) * drehung
	var feld: float = ARTEN[art].feld
	var schluessel := [art, nummer, floori(x / feld), floori(z / feld)]
	var ort := Vector3(x, gelaende.boden(x, z) - tiefe * groesse, z)
	_lagen.get_or_add(schluessel, []).append(Transform3D(drehung, ort))
