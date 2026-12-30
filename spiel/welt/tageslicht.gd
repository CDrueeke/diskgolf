# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Tageslicht
extends RefCounted
## Sonne, Himmel, Dunst und Bildabstimmung.

## Belichtung und Dunst bei 100 Prozent in den Einstellungen.
const BELICHTUNG := 1.32
const DUNST := .0009

var sonne := DirectionalLight3D.new()
var umgebung := Environment.new()


func _init(eltern: Node3D) -> void:
	_richte_sonne_ein()
	eltern.add_child(sonne)
	_richte_umgebung_ein()
	var knoten := WorldEnvironment.new()
	knoten.environment = umgebung
	eltern.add_child(knoten)


func _richte_sonne_ein() -> void:
	# Die Richtung passt zur Sonne im Himmelsbild, siehe werkzeuge/himmel.py
	sonne.rotation_degrees = Vector3(-48, -42, 0)
	sonne.light_color = Color(1, .94, .84)
	sonne.light_energy = 2.6
	sonne.light_angular_distance = .5
	sonne.shadow_enabled = true
	sonne.directional_shadow_max_distance = 150
	sonne.directional_shadow_split_1 = .06
	sonne.directional_shadow_split_2 = .17
	sonne.directional_shadow_split_3 = .42
	sonne.shadow_bias = .04
	sonne.shadow_normal_bias = 1.2


func _richte_umgebung_ein() -> void:
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = load("res://tex/himmel.hdr")
	panorama.energy_multiplier = 1.15
	var himmel := Sky.new()
	himmel.sky_material = panorama
	himmel.radiance_size = Sky.RADIANCE_SIZE_256
	himmel.process_mode = Sky.PROCESS_MODE_QUALITY
	umgebung.background_mode = Environment.BG_SKY
	umgebung.sky = himmel
	umgebung.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	umgebung.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	# Bildabstimmung
	umgebung.tonemap_mode = Environment.TONE_MAPPER_AGX
	umgebung.tonemap_exposure = BELICHTUNG
	umgebung.adjustment_enabled = true
	umgebung.adjustment_contrast = 1.09
	umgebung.adjustment_saturation = 1.13
	# Verdunkelte Ecken, eingeschaltet über die Einstellungen
	umgebung.ssao_radius = 1.6
	umgebung.ssao_intensity = 2.4
	# Dunst
	umgebung.fog_enabled = true
	umgebung.fog_density = DUNST
	umgebung.fog_light_color = Color(.56, .62, .70)
	umgebung.fog_sun_scatter = .18
	umgebung.fog_aerial_perspective = .35
	umgebung.fog_sky_affect = 0
