# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Netzbau
extends RefCounted
## Grundbausteine für Netze: Raster, Rohre, Stäbe und Blattkarten.


## Beginnt ein Netz aus Dreiecken.
static func beginne() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Hängt ein Netz mit Material an einen Knoten.
static func stelle_auf(
	eltern: Node, netz: Mesh, material: Material, lage := Transform3D()
) -> MeshInstance3D:
	var knoten := MeshInstance3D.new()
	knoten.mesh = netz
	knoten.material_override = material
	knoten.transform = lage
	eltern.add_child(knoten)
	return knoten


## Quadratisches Raster über dem Grundriss "flaeche" mit n x n Feldern.
## hoehe(x, z) liefert die Höhe, farbe(x, z) die Eckenfarbe.
static func raster(flaeche: Rect2, n: int, hoehe: Callable, farbe: Callable) -> ArrayMesh:
	var punkte := PackedVector3Array()
	var normalen := PackedVector3Array()
	var farben := PackedColorArray()
	var tangenten := PackedFloat32Array()
	var uv := PackedVector2Array()
	var ecken := PackedInt32Array()
	var schritt_x := float(flaeche.size.x) / n
	var schritt_z := float(flaeche.size.y) / n
	for j in n + 1:
		for i in n + 1:
			var x := flaeche.position.x + i * schritt_x
			var z := flaeche.position.y + j * schritt_z
			punkte.append(Vector3(x, hoehe.call(x, z), z))
			farben.append(farbe.call(x, z))
			uv.append(Vector2(x, z))
	var zeile := n + 1
	for j in zeile:
		for i in zeile:
			var links := punkte[j * zeile + maxi(i - 1, 0)]
			var rechts := punkte[j * zeile + mini(i + 1, n)]
			var hinten := punkte[maxi(j - 1, 0) * zeile + i]
			var vorn := punkte[mini(j + 1, n) * zeile + i]
			normalen.append((vorn - hinten).cross(rechts - links).normalized())
			tangenten.append_array([1, 0, 0, 1])
	for j in n:
		for i in n:
			var a := j * zeile + i
			ecken.append_array([a, a + 1, a + zeile, a + 1, a + zeile + 1, a + zeile])
	var daten := []
	daten.resize(Mesh.ARRAY_MAX)
	daten[Mesh.ARRAY_VERTEX] = punkte
	daten[Mesh.ARRAY_NORMAL] = normalen
	daten[Mesh.ARRAY_COLOR] = farben
	daten[Mesh.ARRAY_INDEX] = ecken
	daten[Mesh.ARRAY_TANGENT] = tangenten
	daten[Mesh.ARRAY_TEX_UV] = uv
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten)
	return netz


## Rohr mit n Seiten von a nach b, das sich von radius_a auf radius_b ändert.
## uv_start: Anfang der Textur in Längsrichtung, damit Abschnitte nahtlos anschließen.
static func rohr(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	radius_a: float,
	radius_b: float,
	n: int,
	uv_start: float
) -> void:
	var achse := (b - a).normalized()
	var quer := achse.cross(Vector3(.31, .2, .93)).normalized()
	var quer2 := quer.cross(achse)
	var uv_laenge := a.distance_to(b) * .5
	var kacheln := maxf(1, round(radius_a * 8))
	for i in n:
		var normalen := []
		var uvs := []
		for k in [i, i + 1]:
			var winkel: float = TAU * k / n
			normalen.append(quer * cos(winkel) + quer2 * sin(winkel))
			uvs.append(Vector2(float(k) / n * kacheln, uv_start))
		# Je Ecke: Seite (0 oder 1) und ob sie am Ende b liegt
		for ecke in [[0, false], [1, false], [1, true], [0, false], [1, true], [0, true]]:
			var normale: Vector3 = normalen[ecke[0]]
			var am_ende: bool = ecke[1]
			st.set_normal(normale)
			st.set_tangent(Plane(achse.cross(normale), 1))
			st.set_uv(uvs[ecke[0]] + Vector2(0, uv_laenge if am_ende else 0.0))
			st.set_color(Color.WHITE)
			st.add_vertex((b if am_ende else a) + normale * (radius_b if am_ende else radius_a))


## Runder Stab entlang einer Punktfolge.
static func stab(
	eltern: Node, punkte: Array, radius: float, material: Material, seiten := 8
) -> void:
	var st := beginne()
	for i in punkte.size() - 1:
		rohr(st, punkte[i], punkte[i + 1], radius, radius, seiten, 0)
	stelle_auf(eltern, st.commit(), material)


## Punkte eines waagrechten Kreises um die y-Achse.
static func kreis(y: float, radius: float) -> Array:
	var punkte := []
	for i in 65:
		punkte.append(Vector3(cos(TAU * i / 64) * radius, y, sin(TAU * i / 64) * radius))
	return punkte


## Eine Blattkarte: ein Streifen mit Asttextur, der zur Spitze hin durchhängt.
## krone: Mitte, von der die Normalen wegzeigen, damit die Krone rund beleuchtet wird.
## licht: Umgebungslicht am Ansatz (0 bis 1), an der Spitze ist es voll.
static func blattkarte(
	st: SurfaceTool,
	ansatz: Vector3,
	richtung: Vector3,
	seite: Vector3,
	laenge: float,
	breite: float,
	durchhang: float,
	krone: Vector3,
	licht: float,
	abschnitte := 2
) -> void:
	var punkte := []
	for i in abschnitte + 1:
		var t := float(i) / abschnitte
		var fall := Vector3.DOWN * durchhang * laenge * t * t
		punkte.append(ansatz + richtung * laenge * t + fall)
	var halb := seite * breite * .5
	for i in abschnitte:
		var v0 := 1.0 - float(i) / abschnitte
		var v1 := 1.0 - float(i + 1) / abschnitte
		var ecken := [
			[punkte[i] - halb, 0, v0],
			[punkte[i] + halb, 1, v0],
			[punkte[i + 1] + halb, 1, v1],
			[punkte[i] - halb, 0, v0],
			[punkte[i + 1] + halb, 1, v1],
			[punkte[i + 1] - halb, 0, v1],
		]
		for ecke in ecken:
			var nach_aussen: Vector3 = (ecke[0] - krone).normalized()
			st.set_normal((nach_aussen + Vector3.UP * .25).normalized())
			st.set_color(Color(licht + (1.0 - licht) * (1.0 - ecke[2]), 0, 0))
			st.set_uv(Vector2(ecke[1], ecke[2]))
			st.add_vertex(ecke[0])
