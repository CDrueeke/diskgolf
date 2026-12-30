# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Flugvorschau
extends MeshInstance3D
## Gestrichelte Linie der berechneten Flugbahn beim Zielen.

## Länge von Strich und Lücke zusammen und des Strichs allein, in Metern.
const ABSTAND := 1.4
const STRICH := .75
## Anteil der Bahn, der bei der Einstellung "Halb" zu sehen ist.
const ANTEIL_HALB := .45

## Haltung, zu der die Linie gehört.
var _haltung := []


func _init() -> void:
	var stoff := StandardMaterial3D.new()
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stoff.albedo_color = Color(1, 1, 1, .85)
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = stoff
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


## Erzwingt eine neue Linie, etwa nach geänderten Einstellungen oder neuem Wind.
func verwirf() -> void:
	_haltung = []


## Zeichnet die Linie neu, sobald sich die Haltung der Hand geändert hat.
func zeige(gelaende: Gelaende, hand: Wurfhand, lage: Vector3, wind: Vector3, putt: bool) -> void:
	if hand.haltung() == _haltung:
		return
	_haltung = hand.haltung()
	visible = Einstellungen.werte.hilfe != Einstellungen.Flugvorschau.REALISTISCH
	if not visible:
		return
	# Ohne Zug zeigt die Linie einen Wurf mit mittlerer Kraft
	var kraft := .5 if putt else .8
	if hand.zieht:
		kraft = hand.kraft
	var bahn := Flug.rechne_vorschau(gelaende, hand.wurf(lage, wind, putt, kraft))
	var anteil := 1.0
	if Einstellungen.werte.hilfe == Einstellungen.Flugvorschau.HALB:
		anteil = ANTEIL_HALB
	mesh = _strichle(bahn.orte.slice(0, int(bahn.orte.size() * anteil)), lage)


func _strichle(orte: PackedVector3Array, lage: Vector3) -> ImmediateMesh:
	var auge := lage + Vector3.UP * Kamera.AUGENHOEHE
	var netz := ImmediateMesh.new()
	netz.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var weg := 0.0
	for i in range(1, orte.size()):
		var a := orte[i - 1]
		var b := orte[i]
		weg += b.distance_to(a)
		if fmod(weg, ABSTAND) > STRICH or weg < 1.0:
			continue
		# Aus jeder Entfernung gleich breit
		var halb := (b - a).cross(b - auge).normalized() * .0016 * auge.distance_to(b)
		for ecke in [a - halb, a + halb, b + halb, a - halb, b + halb, b - halb]:
			netz.surface_add_vertex(ecke)
	# Ein leeres Netz ist nicht erlaubt, deshalb ein unsichtbares Dreieck unter der Erde
	for i in 3:
		netz.surface_add_vertex(Vector3.DOWN * 50)
	netz.surface_end()
	return netz
