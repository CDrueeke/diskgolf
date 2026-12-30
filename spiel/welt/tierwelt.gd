# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Tierwelt
extends Node3D
## Bewegung im Hintergrund: kreisende Greifvögel, ein Schwarm über dem See
## und ab und zu ein Flugzeug mit Kondensstreifen. Ohne Einfluss auf das Spiel.

## Sichtbare Vögel je Einstellung: keine, nur Greifvögel, alle.
const VOGELZAHL := [0, 3, 99]
## Kürzeste und längste Pause zwischen zwei Flugzeugen in Sekunden.
const PAUSE_SELTEN := [60.0, 180.0]
const PAUSE_HAEUFIG := [5.0, 30.0]
## Dauer eines Überflugs in Sekunden sowie Anfang und Ende der Strecke.
const FLUGDAUER := 75.0
const FLUG_VON := Vector3(-1500, 820, -1500)
const FLUG_BIS := Vector3(1700, 820, -900)

var _voegel: Array[Vogel] = []
var _flugzeug := Node3D.new()
var _streifen: ShaderMaterial
var _zeit := 0.0
var _naechster_flug := 12.0
var _pause := PAUSE_SELTEN
var _flugverkehr := true
var _zufall := RandomNumberGenerator.new()


func _init() -> void:
	_zufall.seed = 9
	_baue_greifvoegel()
	_baue_schwarm()
	_baue_flugzeug()


## voegel: 0 keine, 1 nur Greifvögel, 2 alle. flugzeuge: 0 keine, 1 selten, 2 häufig.
func stelle_ein(voegel: int, flugzeuge: int) -> void:
	for i in _voegel.size():
		_voegel[i].knoten.visible = i < VOGELZAHL[voegel]
	var pause := PAUSE_SELTEN if flugzeuge < 2 else PAUSE_HAEUFIG
	if pause != _pause and not _flugzeug.visible:
		_naechster_flug = _zeit + 5
	_pause = pause
	_flugverkehr = flugzeuge > 0
	if not _flugverkehr:
		_flugzeug.visible = false


func _process(dt: float) -> void:
	_zeit += dt
	for vogel in _voegel:
		vogel.bewege(_zeit)
	if _flugverkehr and _zeit > _naechster_flug:
		_bewege_flugzeug((_zeit - _naechster_flug) / FLUGDAUER)


## anteil: zurückgelegter Teil der Strecke.
func _bewege_flugzeug(anteil: float) -> void:
	_flugzeug.visible = anteil < 1
	if anteil >= 1:
		_naechster_flug = _zeit + _zufall.randf_range(_pause[0], _pause[1])
		return
	var blick := Basis.looking_at(FLUG_BIS - FLUG_VON)
	_flugzeug.transform = Transform3D(blick, FLUG_VON.lerp(FLUG_BIS, anteil))
	_streifen.set_shader_parameter("laenge", clampf(anteil * 6, 0, 1))


func _baue_greifvoegel() -> void:
	var mitten := [Vector3(-30, 42, -95), Vector3(45, 55, -60), Vector3(-10, 70, -170)]
	var radien := [16.0, 22.0, 30.0]
	for i in 3:
		_baue_vogel(1.25, mitten[i], radien[i], 9.0, 1.2, i * 2.1, true)


func _baue_schwarm() -> void:
	for i in 11:
		var mitte := Vector3(
			-44 + _zufall.randf_range(-5, 5),
			9 + _zufall.randf_range(-2.0, 2.5),
			-74 + _zufall.randf_range(-5, 5)
		)
		var schlag := 8.0 + _zufall.randf()
		_baue_vogel(.42, mitte, 27.0, 8.5, schlag, _zufall.randf_range(0, .55), false)


## spannweite in Metern, tempo in m/s, schlag: Flügelschläge je Sekunde.
## segelt: schlägt nur selten mit den Flügeln.
func _baue_vogel(
	spannweite: float,
	mitte: Vector3,
	radius: float,
	tempo: float,
	schlag: float,
	phase: float,
	segelt: bool
) -> void:
	var stoff := (
		Stoffe
		. shader(
			"vogel",
			{
				schlag = schlag,
				halbe_spannweite = spannweite * .5,
				segelt = 1.0 if segelt else 0.0,
				phase = phase * 7.0,
			}
		)
	)
	var vogel := Vogel.new()
	vogel.knoten = Netzbau.stelle_auf(self, _vogelnetz(spannweite), stoff)
	vogel.knoten.extra_cull_margin = 1
	vogel.mitte = mitte
	vogel.radius = radius
	vogel.winkeltempo = tempo / radius
	vogel.phase = phase
	_voegel.append(vogel)


## Einfacher Vogel aus 15 Dreiecken. Rot der Eckenfarbe: Abstand vom Rumpf für den Flügelschlag.
func _vogelnetz(spannweite: float) -> ArrayMesh:
	var halb := spannweite * .5
	var t := spannweite * .16
	var st := Netzbau.beginne()
	for s in [-1.0, 1.0]:
		var vorn := Vector3(0, 0, -t)
		var hinten := Vector3(0, 0, t * .9)
		var bug_vorn := Vector3(s * halb * .5, 0, -t * 1.35)
		var bug_hinten := Vector3(s * halb * .5, 0, t * .5)
		var spitze := Vector3(s * halb, 0, -t * .35)
		var ecken := [vorn, bug_vorn, hinten, hinten, bug_vorn, bug_hinten]
		ecken.append_array([bug_vorn, spitze, bug_hinten])
		for ecke in ecken:
			st.set_color(Color(absf(ecke.x) / halb, 0, 0))
			st.add_vertex(ecke)
	var links := Vector3(-t * .3, 0, -t)
	var rechts := Vector3(t * .3, 0, -t)
	var kopf := [links, Vector3(0, 0, -t * 2.3), rechts]
	var rumpf := [links, rechts, Vector3(0, -t * .3, t * 2)]
	var schwanz := [
		Vector3(0, 0, t * .8), Vector3(t * .6, 0, t * 2.7), Vector3(-t * .6, 0, t * 2.7)
	]
	for ecke in kopf + rumpf + schwanz:
		st.set_color(Color(0, 0, 0))
		st.add_vertex(ecke)
	st.generate_normals()
	return st.commit()


## Verkehrsflugzeug, maßstäblich verkleinert und näher gerückt.
func _baue_flugzeug() -> void:
	var metall := Stoffe.einfarbig(Color(.85, .87, .9), .35)
	metall.disable_fog = true
	var rumpf := CapsuleMesh.new()
	rumpf.radius = 1.1
	rumpf.height = 22
	_baue_flugzeugteil(rumpf, metall, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO))
	# Tragflächen, Höhen- und Seitenleitwerk: [Größe, Ort]
	var flaechen := [
		[Vector3(22, .25, 3.2), Vector3(0, -.3, 0)],
		[Vector3(8, .2, 1.8), Vector3(0, .5, 9.6)],
		[Vector3(.25, 4, 2.4), Vector3(0, 2.4, 9.4)],
	]
	for f in flaechen:
		var netz := BoxMesh.new()
		netz.size = f[0]
		_baue_flugzeugteil(netz, metall, Transform3D(Basis(), f[1]))
	_streifen = Stoffe.shader("kondensstreifen", {})
	for x in [-3.2, 3.2]:
		var netz := PlaneMesh.new()
		netz.size = Vector2(2.6, 700)
		_baue_flugzeugteil(netz, _streifen, Transform3D(Basis(), Vector3(x, -.4, 362)))
	_flugzeug.visible = false
	add_child(_flugzeug)


func _baue_flugzeugteil(netz: Mesh, stoff: Material, lage: Transform3D) -> void:
	var teil := Netzbau.stelle_auf(_flugzeug, netz, stoff, lage)
	teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	teil.extra_cull_margin = 50


## Ein Vogel auf seiner Kreisbahn.
class Vogel:
	var knoten: MeshInstance3D
	var mitte := Vector3.ZERO
	var radius := 0.0
	var winkeltempo := 0.0
	var phase := 0.0

	func bewege(zeit: float) -> void:
		var a := zeit * winkeltempo + phase
		var r := radius * (1.0 + .12 * sin(a * .37 + phase * 3))
		var ort := mitte + Vector3(cos(a) * r, sin(a * .6 + phase * 5) * 1.4, sin(a) * r * .8)
		var richtung := Vector3(-sin(a), 0, cos(a) * .8).normalized()
		# In der Kurve legt sich der Vogel schräg
		var schraeg := Basis(Vector3.BACK, -.32)
		knoten.transform = Transform3D(Basis.looking_at(richtung) * schraeg, ort)
