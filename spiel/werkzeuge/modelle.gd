# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends SceneTree
## Macht aus den glTF-Scans von Poly Haven Netze mit Detailstufen in modelle/.
## Aufruf: godot --headless --path . --script werkzeuge/modelle.gd -- <Ordner mit glTF>

## Name im Spiel, Vorlage, Nummern der Netze in der Vorlage und ob es eine Pflanze ist.
const VORLAGEN := [
	["farn", "fern_02", [0, 1, 2, 3], true],
	["loewenzahn", "dandelion_01", [2, 3, 4], true],
	["scharbockskraut", "celandine_01", [0, 1, 4], true],
	["staude", "shrub_03", [0, 1, 2, 3], true],
	["moosfels_a", "rock_moss_set_01", [0, 1, 2, 3, 4, 5], false],
	["moosfels_b", "rock_moss_set_02", [0, 1, 2, 3, 4, 5, 6], false],
	["stumpf", "tree_stump_01", [0], false],
	["totholz", "dead_tree_trunk", [0], false],
]
## So tief dürfen Pflanzen unter ihrem Nullpunkt wurzeln, in Metern.
const WURZELTIEFE := -.02


func _init() -> void:
	var ordner := OS.get_cmdline_user_args()[0]
	for v in VORLAGEN:
		_wandle_um("%s/%s/%s.gltf" % [ordner, v[1], v[1]], v[0], v[2], v[3])
	quit()


func _wandle_um(datei: String, name: String, nummern: Array, pflanze: bool) -> void:
	var dokument := GLTFDocument.new()
	var zustand := GLTFState.new()
	if dokument.append_from_file(datei, zustand, 8) != OK:
		push_error("Nicht lesbar: " + datei)
		return
	var netze := zustand.get_meshes()
	for i in nummern.size():
		var netz := _stelle_auf(netze[nummern[i]].mesh, pflanze)
		var ziel := "res://modelle/%s_%d.res" % [name, i]
		ResourceSaver.save(netz.get_mesh(), ziel, ResourceSaver.FLAG_COMPRESS)
		print(ziel, ", Detailstufen: ", netz.get_surface_lod_count(0))


## Stellt das Netz mittig auf den Boden und berechnet die Detailstufen.
func _stelle_auf(quelle: ImporterMesh, pflanze: bool) -> ImporterMesh:
	var daten := quelle.get_surface_arrays(0)
	var ecken: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
	var kasten := AABB(ecken[0], Vector3.ZERO)
	for ecke in ecken:
		kasten = kasten.expand(ecke)
	var fuss := kasten.position.y
	if pflanze:
		fuss = maxf(fuss, WURZELTIEFE)
	var nullpunkt := Vector3(kasten.get_center().x, fuss, kasten.get_center().z)
	for i in ecken.size():
		ecken[i] -= nullpunkt
	daten[Mesh.ARRAY_VERTEX] = ecken
	daten[Mesh.ARRAY_TEX_UV2] = null
	daten[Mesh.ARRAY_COLOR] = null
	var netz := ImporterMesh.new()
	netz.add_surface(Mesh.PRIMITIVE_TRIANGLES, daten)
	netz.generate_lods(25, 60, [])
	return netz
