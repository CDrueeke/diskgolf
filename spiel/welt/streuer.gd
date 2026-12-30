# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Streuer
extends RefCounted
## Stellt viele gleiche Netze auf einmal auf (MultiMesh) und steuert, bis zu welcher
## Entfernung sie gezeichnet werden.

## Ab hier wechseln feine und grobe Baumnetze (Meter bei Sichtweite "Weit").
const NAHGRENZE := 55.0

var eltern: Node3D
var zufall: RandomNumberGenerator
## Knoten mit begrenzter Sichtweite: [Knoten, von, bis].
var _begrenzt := []


func _init(p_eltern: Node3D, p_zufall: RandomNumberGenerator) -> void:
	eltern = p_eltern
	zufall = p_zufall


## Stellt das Netz an allen Lagen auf. von, bis: sichtbarer Entfernungsbereich, 0 ohne Grenze.
## Jedes Stück bekommt vier Zufallszahlen, die der Shader als INSTANCE_CUSTOM liest.
func setze(
	netz: Mesh, material: Material, lagen: Array, von := 0.0, bis := 0.0, schatten := true
) -> MultiMeshInstance3D:
	# Der Knoten steht in der Mitte seiner Stücke, sonst stimmt seine Entfernung nicht
	var mitte := Vector3.ZERO
	for lage in lagen:
		mitte += lage.origin
	mitte /= lagen.size()
	var menge := MultiMesh.new()
	menge.transform_format = MultiMesh.TRANSFORM_3D
	menge.use_custom_data = true
	menge.mesh = netz
	menge.instance_count = lagen.size()
	for i in lagen.size():
		var lage: Transform3D = lagen[i]
		lage.origin -= mitte
		menge.set_instance_transform(i, lage)
		menge.set_instance_custom_data(
			i, Color(zufall.randf(), zufall.randf(), zufall.randf(), zufall.randf())
		)
	var knoten := MultiMeshInstance3D.new()
	knoten.position = mitte
	knoten.multimesh = menge
	knoten.material_override = material
	knoten.visibility_range_begin = von
	knoten.visibility_range_end = bis
	if von + bis > 0:
		_begrenzt.append([knoten, von, bis])
	if not schatten:
		knoten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eltern.add_child(knoten)
	return knoten


## Faktor auf alle Entfernungsgrenzen.
func setze_sichtweite(faktor: float) -> void:
	for eintrag in _begrenzt:
		eintrag[0].visibility_range_begin = eintrag[1] * faktor
		eintrag[0].visibility_range_end = eintrag[2] * faktor
