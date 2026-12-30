# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Abschlag
extends RefCounted
## Baut die Betonplatte des Abschlags und das Bahnschild daneben.


static func baue(eltern: Node3D, gelaende: Gelaende) -> void:
	var beton := Stoffe.scan("beton", .9, Color(1.1, 1.1, 1.1))
	beton.uv1_triplanar = true
	beton.uv1_scale = Vector3.ONE * .5
	var platte := _quader(Vector3(1.8, .24, 4.0))
	# Höhe der Geländeform selbst, das Raster weicht davon um wenige Zentimeter ab
	var hoehe := gelaende.hoehe_ungerastert(0, 0) - .02
	Netzbau.stelle_auf(eltern, platte, beton, _bei(0, hoehe, 0))
	_baue_schild(eltern, Vector3(2.55, gelaende.hoehe_ungerastert(2.55, -.6), -.6))


static func _baue_schild(eltern: Node3D, ort: Vector3) -> void:
	var holz := Stoffe.scan("holz", .85)
	holz.uv1_triplanar = true
	holz.uv1_scale = Vector3.ONE * 1.1
	var schild := Node3D.new()
	schild.position = ort
	schild.rotation.y = -.42
	eltern.add_child(schild)
	for x in [-.40, .40]:
		Netzbau.stelle_auf(schild, _quader(Vector3(.09, 1.75, .09)), holz, _bei(x, .85, 0))
	var rahmen := Stoffe.einfarbig(Color(.12, .2, .16), .5)
	Netzbau.stelle_auf(schild, _quader(Vector3(.68, .92, .03)), rahmen, _bei(0, 1.2, 0))
	var tafel := QuadMesh.new()
	tafel.size = Vector2(.64, .88)
	var aufdruck := Stoffe.einfarbig(Color.WHITE, .45)
	aufdruck.albedo_texture = Stoffe.textur("sign")
	Netzbau.stelle_auf(schild, tafel, aufdruck, _bei(0, 1.2, .017))
	var dach := _quader(Vector3(1.1, .05, .26))
	var schraeg := Transform3D(Basis(Vector3.RIGHT, .12), Vector3(0, 1.74, 0))
	Netzbau.stelle_auf(schild, dach, holz, schraeg)


static func _quader(groesse: Vector3) -> BoxMesh:
	var netz := BoxMesh.new()
	netz.size = groesse
	return netz


static func _bei(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
