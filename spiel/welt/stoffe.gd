# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Stoffe
extends RefCounted
## Erzeugt die Materialien der Landschaft aus den Texturen in tex/.


## Lädt eine Textur nach ihrem Namen ohne Endung.
static func textur(name: String) -> Texture2D:
	return load("res://tex/" + name + ".webp")


## Einfarbiges Material.
static func einfarbig(farbe: Color, rauheit := .6, metall := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	m.metallic = metall
	return m


## Material aus einer gescannten Fläche: Farbtextur "name" und Normalentextur "name_n".
static func scan(
	name: String, rauheit := .9, toenung := Color.WHITE, tiefe := 1.0
) -> StandardMaterial3D:
	var m := einfarbig(toenung, rauheit)
	m.albedo_texture = textur(name)
	m.normal_enabled = true
	m.normal_texture = textur(name + "_n")
	m.normal_scale = tiefe
	m.metallic_specular = .3
	return m


## Material mit einem Shader aus welt/shader/.
static func shader(name: String, werte: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://welt/shader/" + name + ".gdshader")
	for schluessel in werte:
		m.set_shader_parameter(schluessel, werte[schluessel])
	return m


## Laub, Nadeln oder Kräuter mit durchscheinenden Blättern. Weitere Werte siehe laub.gdshader.
static func laub(name: String, werte: Dictionary) -> ShaderMaterial:
	var alle := {farbe_textur = textur(name), normalen_textur = textur(name + "_n")}
	alle.merge(werte)
	return shader("laub", alle)


## Gescannte Kräuter und Stauden am Boden.
static func pflanze(name: String, toenung := Color.WHITE) -> ShaderMaterial:
	return laub(
		name, {toenung = toenung, durchscheinen = .6, verdeckung = 0.0, relief = .7, wind = .0}
	)
