# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Welt
extends Node3D
## Bahn 4 am Spiegelsee. Baut die Landschaft vollständig aus Code auf.
##
## Die Form des Geländes steckt in Gelaende, der Bewuchs in Wald, Unterholz und Wiese.
## Diese Klasse setzt alles zusammen und nimmt die Grafikeinstellungen entgegen.

## Ebene, auf der nur der See liegt. Die Spiegelsonde wirkt allein auf sie.
const EBENE_SEE := 2

var gelaende := Gelaende.new()
var licht: Tageslicht
var tierwelt: Tierwelt
## Aufnahme der Umgebung, die sich im See spiegelt.
var spiegel: ReflectionProbe
## Material der Ketten, über das sie nach einem Treffer schwingen.
var ketten: ShaderMaterial
## Gras und Kräuter, deren Dichte sich einstellen lässt.
var graeser: Array[MultiMeshInstance3D] = []
var _streuer: Streuer


## Baut alles auf. Dauert einige Sekunden.
func baue() -> void:
	# Ein gemeinsamer Zufallsgenerator mit festem Startwert: Die Bahn sieht immer gleich aus
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 1
	_streuer = Streuer.new(self, zufall)
	gelaende.berechne()
	_baue_boden()
	_baue_gebirge()
	_baue_see()
	Wald.new(gelaende, zufall, _streuer).pflanze()
	var unterholz := Unterholz.new(gelaende, zufall, _streuer)
	unterholz.pflanze()
	var wiese := Wiese.new(gelaende, zufall, _streuer)
	wiese.pflanze()
	graeser = unterholz.kraeuter + wiese.graeser
	tierwelt = Tierwelt.new()
	add_child(tierwelt)
	ketten = Korb.baue(_streuer, gelaende.korb)
	Abschlag.baue(self, gelaende)
	licht = Tageslicht.new(self)


## Ist baue() durchgelaufen?
func ist_fertig() -> bool:
	return licht != null


## Anteil der gezeichneten Gräser und Kräuter, 0 bis 1.
func setze_grasdichte(anteil: float) -> void:
	for knoten in graeser:
		var menge := knoten.multimesh
		menge.visible_instance_count = int(menge.instance_count * anteil)


## Faktor auf die Entfernung, bis zu der Gras, Unterholz und feine Bäume zu sehen sind.
func setze_sichtweite(faktor: float) -> void:
	_streuer.setze_sichtweite(faktor)


func _baue_boden() -> void:
	var flaeche := Rect2(
		Gelaende.X_MIN,
		Gelaende.Z_MIN,
		Gelaende.X_MAX - Gelaende.X_MIN,
		Gelaende.Z_MAX - Gelaende.Z_MIN
	)
	var netz := Netzbau.raster(flaeche, Gelaende.FELDER, gelaende.rasterhoehe, _bodenart)
	var stoff := (
		Stoffe
		. shader(
			"boden",
			{
				rauschen = Stoffe.textur("ground"),
				wiese_farbe = Stoffe.textur("gras_a"),
				wiese_normalen = Stoffe.textur("gras_a_n"),
				halme_farbe = Stoffe.textur("gras_b"),
				laub_farbe = Stoffe.textur("wald_a"),
				laub_normalen = Stoffe.textur("wald_a_n"),
				nadeln_farbe = Stoffe.textur("wald_b"),
				nadeln_normalen = Stoffe.textur("wald_b_n"),
				kies_farbe = Stoffe.textur("kies"),
				kies_normalen = Stoffe.textur("kies_n"),
				fels_farbe = Stoffe.textur("fels"),
			}
		)
	)
	Netzbau.stelle_auf(self, netz, stoff)


## Eckenfarbe für den Bodenshader: rot gemäht, grün Waldboden, blau Kies.
func _bodenart(x: float, z: float) -> Color:
	var see := gelaende.seenaehe(x, z)
	var wald := smoothstep(13, 20, gelaende.abseits(x, z))
	if z < -114 or z > 16:
		wald = 1
	wald = clampf(wald, 0, 1) * smoothstep(1.1, 1.35, see)
	var ufer := 1.0 - smoothstep(.98, 1.08, see)
	var am_abschlag := 1.0 - smoothstep(1.3, 2.1, Vector2(x * 1.1, z * .75).length())
	return Color(gelaende.gemaeht(x, z), wald, maxf(ufer, am_abschlag))


func _baue_gebirge() -> void:
	var weiss := func(_x: float, _z: float) -> Color: return Color.WHITE
	var netz := Netzbau.raster(Rect2(-2600, -2600, 5200, 5200), 240, _gebirgshoehe, weiss)
	var stoff := (
		Stoffe
		. shader(
			"gebirge",
			{
				rauschen = Stoffe.textur("ground"),
				fels_farbe = Stoffe.textur("gebirge"),
				fels_normalen = Stoffe.textur("gebirge_n"),
				schneegrenze = 300.0,
				waldfarbe = Color(.09, .15, .07),
			}
		)
	)
	var knoten := Netzbau.stelle_auf(self, netz, stoff)
	knoten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Berge ab 260 m Entfernung. Dahinter liegt das Netz unter dem begehbaren Gelände.
func _gebirgshoehe(x: float, z: float) -> float:
	var rauschen := gelaende.rauschen
	var entfernung := Vector2(x, z).length()
	var masse := rauschen.get_noise_2d(x * .12 + 500, z * .12)
	var grat := pow(1.0 - absf(rauschen.get_noise_2d(x * .09 + 50, z * .09)) * 1.6, 2.0)
	var hoehe := smoothstep(260, 1500, entfernung) * (170 + grat * 330 + masse * 190)
	# Hinter dem Abschlag bleiben die Berge niedriger
	hoehe *= .55 + .45 * smoothstep(-1200, 900, -z)
	var rauheit := rauschen.get_noise_2d(x * .7, z * .7) * 34 * smoothstep(400, 900, entfernung)
	return -40.0 + hoehe + rauheit


func _baue_see() -> void:
	var flaeche := PlaneMesh.new()
	flaeche.size = Vector2(90, 120)
	var stoff := Stoffe.shader("wasser", {wellen = Stoffe.textur("water_n"), wellenhoehe = .2})
	var ort := Vector3(-50, Gelaende.WASSERSPIEGEL, -72)
	var see := Netzbau.stelle_auf(self, flaeche, stoff, Transform3D(Basis(), ort))
	see.layers = EBENE_SEE
	spiegel = ReflectionProbe.new()
	spiegel.position = Vector3(-46, Gelaende.WASSERSPIEGEL + 59.5, -72)
	spiegel.size = Vector3(110, 120, 130)
	# Aufgenommen wird dicht über dem Wasser, nicht in der Mitte des Kastens
	spiegel.origin_offset = Vector3(0, -58, 0)
	spiegel.box_projection = true
	spiegel.max_distance = 900
	spiegel.blend_distance = 0
	spiegel.update_mode = ReflectionProbe.UPDATE_ONCE
	spiegel.reflection_mask = EBENE_SEE
	spiegel.cull_mask = 1
	spiegel.enable_shadows = true
	spiegel.mesh_lod_threshold = 4
	add_child(spiegel)
