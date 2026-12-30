# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Korb
extends RefCounted
## Baut den sichtbaren Korb. Seine Maße stehen auch der Trefferprüfung zur Verfügung.
## Alle Höhen in Metern über dem Boden.

## Kettenträger, das gelbe Band oben.
const BAND_RADIUS := .305
const BAND_UNTEN := 1.343
const BAND_OBEN := 1.457
## Fangkorb unten.
const KAEFIG_RADIUS := .335
const KAEFIG_UNTEN := .575
const KAEFIG_OBEN := .80
## Unterer Ring, an dem die Ketten zusammenlaufen.
const KETTENRING := .90
const KETTEN_JE_LAGE := 12
## Abstand der Kettenglieder.
const GLIEDABSTAND := .0128


## Stellt den Korb auf und liefert das Material der Ketten, über das sie schwingen.
static func baue(streuer: Streuer, ort: Vector3) -> ShaderMaterial:
	var korb := Node3D.new()
	korb.position = ort
	streuer.eltern.add_child(korb)
	var zink := Stoffe.einfarbig(Color(.62, .64, .65), .36, .95)
	var gelb := Stoffe.einfarbig(Color(.80, .50, .02), .5)
	_baue_mast(korb, zink)
	_baue_band(korb, gelb)
	_baue_kaefig(korb, zink)
	Netzbau.stab(korb, Netzbau.kreis(KETTENRING, .045), .005, zink)
	var glied := TorusMesh.new()
	glied.inner_radius = .0052
	glied.outer_radius = .0088
	glied.rings = 14
	glied.ring_segments = 7
	var stoff := Stoffe.shader("kette", {})
	streuer.setze(glied, stoff, _kettenglieder(ort))
	return stoff


static func _baue_mast(korb: Node3D, zink: Material) -> void:
	var mast := CylinderMesh.new()
	mast.top_radius = .024
	mast.bottom_radius = .024
	mast.height = 1.5
	Netzbau.stelle_auf(korb, mast, zink, Transform3D(Basis(), Vector3(0, .72, 0)))


static func _baue_band(korb: Node3D, gelb: StandardMaterial3D) -> void:
	var band := CylinderMesh.new()
	band.top_radius = BAND_RADIUS
	band.bottom_radius = BAND_RADIUS
	band.height = .115
	band.cap_top = false
	band.cap_bottom = false
	band.radial_segments = 96
	var beidseitig: StandardMaterial3D = gelb.duplicate()
	beidseitig.cull_mode = BaseMaterial3D.CULL_DISABLED
	Netzbau.stelle_auf(korb, band, beidseitig, Transform3D(Basis(), Vector3(0, 1.40, 0)))
	for y in [BAND_UNTEN, BAND_OBEN]:
		Netzbau.stab(korb, Netzbau.kreis(y, BAND_RADIUS), .005, gelb)
	for i in 6:
		var winkel := TAU * i / 6
		var aussen := Vector3(cos(winkel) * BAND_RADIUS, 1.455, sin(winkel) * BAND_RADIUS)
		Netzbau.stab(korb, [Vector3(0, 1.455, 0), aussen], .006, gelb)


static func _baue_kaefig(korb: Node3D, zink: Material) -> void:
	for y in [.60, .70, KAEFIG_OBEN]:
		var dicke := .0055 if y < .75 else .0075
		Netzbau.stab(korb, Netzbau.kreis(y, KAEFIG_RADIUS), dicke, zink)
	for radius in [.10, .2, KAEFIG_RADIUS]:
		Netzbau.stab(korb, Netzbau.kreis(KAEFIG_UNTEN, radius), .0045, zink)
	for i in 36:
		var winkel := TAU * i / 36
		var aussen := Vector3(cos(winkel), 0, sin(winkel))
		var draht := [
			aussen * .03 + Vector3(0, KAEFIG_UNTEN, 0),
			aussen * .315 + Vector3(0, KAEFIG_UNTEN, 0),
			aussen * KAEFIG_RADIUS + Vector3(0, .6, 0),
			aussen * KAEFIG_RADIUS + Vector3(0, KAEFIG_OBEN, 0),
		]
		Netzbau.stab(korb, draht, .0032, zink, 6)


## Lagen aller Glieder der äußeren und der inneren Kettenlage.
static func _kettenglieder(ort: Vector3) -> Array:
	var lagen := []
	for lage in 2:
		var oben := .275 if lage == 0 else .16
		var durchhang := .10 if lage == 0 else .045
		for i in KETTEN_JE_LAGE:
			var winkel := TAU * (i + lage * .5) / KETTEN_JE_LAGE
			var aussen := Vector3(cos(winkel), 0, sin(winkel))
			var punkte := []
			for k in 121:
				var t := k / 120.0
				var radius := lerpf(oben, .05, pow(t, 1.35))
				var y := lerpf(1.345, KETTENRING, t) - durchhang * sin(t * PI) * .55
				punkte.append(aussen * radius + Vector3(0, y, 0))
			_haenge_glieder(lagen, punkte, aussen, ort)
	return lagen


## Reiht Glieder im festen Abstand auf, jedes gegen das vorige um 90 Grad gedreht.
static func _haenge_glieder(lagen: Array, punkte: Array, aussen: Vector3, ort: Vector3) -> void:
	var strecke := 0.0
	var nummer := 0
	for k in punkte.size() - 1:
		strecke += punkte[k].distance_to(punkte[k + 1])
		if strecke <= GLIEDABSTAND:
			continue
		strecke = 0
		nummer += 1
		var richtung: Vector3 = (punkte[k + 1] - punkte[k]).normalized()
		var seite := richtung.cross(aussen.rotated(Vector3.UP, .3)).normalized()
		var quer := seite.cross(richtung)
		var form := Basis(quer * .8, seite, richtung * 1.25)
		if nummer % 2 == 0:
			form = Basis(seite * .8, quer, richtung * 1.25)
		lagen.append(Transform3D(form, ort + punkte[k]))
