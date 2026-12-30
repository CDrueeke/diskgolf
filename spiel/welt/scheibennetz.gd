# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Scheibennetz
extends RefCounted
## Baut die sichtbaren Scheiben aus ihrem Querschnitt.

## Halber Querschnitt je Scheibe als [Radius, Höhe] in Metern, von der Mitte der Oberseite
## über den Rand zur Mitte der Unterseite. Reihenfolge wie Scheibe.ALLE.
const QUERSCHNITTE := [
	[
		[0, .0165],
		[.03, .0164],
		[.06, .0156],
		[.078, .0138],
		[.084, .0122],
		[.092, .0098],
		[.101, .0068],
		[.1055, .0048],
		[.1062, .0038],
		[.1050, .0026],
		[.099, .0008],
		[.094, 0.0],
		[.086, 0.0],
		[.0845, .0010],
		[.0842, .0095],
		[.082, .0115],
		[.06, .0134],
		[0, .0144],
	],
	[
		[0, .0195],
		[.04, .0193],
		[.07, .0180],
		[.086, .0152],
		[.094, .0122],
		[.1035, .0086],
		[.1072, .0065],
		[.1078, .0052],
		[.1065, .0036],
		[.102, .0010],
		[.098, 0.0],
		[.0935, 0.0],
		[.0925, .0010],
		[.0922, .0120],
		[.088, .0146],
		[.06, .0168],
		[0, .0174],
	],
	[
		[0, .0212],
		[.05, .0210],
		[.08, .0198],
		[.092, .0176],
		[.099, .0145],
		[.1040, .0110],
		[.1056, .0080],
		[.1055, .0055],
		[.1048, .0020],
		[.1025, 0.0],
		[.0955, 0.0],
		[.0945, .0010],
		[.0942, .0145],
		[.090, .0172],
		[.06, .0186],
		[0, .0190],
	],
]
const SEITEN := 160
## Radius, bis zu dem der Aufdruck die Textur ausfüllt.
const DRUCKRADIUS := .1085


## Stellt eine Scheibe auf. art: Stelle in Scheibe.ALLE.
static func stelle_auf(eltern: Node, art: int) -> MeshInstance3D:
	var stoff := Stoffe.einfarbig(Color(.72, .72, .72), .32)
	stoff.albedo_texture = Stoffe.textur("disc%d" % art)
	stoff.clearcoat_enabled = true
	stoff.clearcoat = .6
	stoff.clearcoat_roughness = .12
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	return Netzbau.stelle_auf(eltern, baue(art), stoff)


## Dreht den Querschnitt um die Hochachse.
static func baue(art: int) -> ArrayMesh:
	var profil := _runde_ab(QUERSCHNITTE[art])
	var st := Netzbau.beginne()
	var oberseite := true
	for i in profil.size():
		var radius: float = profil[i][0]
		if i > 0 and radius < profil[i - 1][0]:
			oberseite = false
		# Die Unterseite bekommt überall die Randfarbe
		var uv_radius := radius / DRUCKRADIUS * .5 if oberseite else .499
		for j in SEITEN + 1:
			var winkel := TAU * j / SEITEN
			st.set_uv(Vector2(cos(winkel), sin(winkel)) * uv_radius + Vector2(.5, .5))
			st.set_smooth_group(0)
			st.add_vertex(Vector3(cos(winkel) * radius, profil[i][1], sin(winkel) * radius))
	for i in profil.size() - 1:
		for j in SEITEN:
			var a := i * (SEITEN + 1) + j
			var b := a + SEITEN + 1
			for ecke in [a, b, a + 1, a + 1, b, b + 1]:
				st.add_index(ecke)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


## Rundet die Kanten, indem jede Ecke dreimal abgeschnitten wird (Verfahren von Chaikin).
static func _runde_ab(profil: Array) -> Array:
	for durchgang in 3:
		var neu := [profil[0]]
		for i in profil.size() - 1:
			var a: Array = profil[i]
			var b: Array = profil[i + 1]
			neu.append([a[0] * .75 + b[0] * .25, a[1] * .75 + b[1] * .25])
			neu.append([a[0] * .25 + b[0] * .75, a[1] * .25 + b[1] * .75])
		neu.append(profil[-1])
		profil = neu
	return profil
