# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Einstellungswirkung
extends RefCounted
## Überträgt die Einstellungen auf Ton, Flugmodell, Landschaft, Fenster und Grafik.

## Tonspuren und ihre Regler.
const TONSPUREN := {"Master": "laut", "Natur": "laut_natur", "Wurf": "laut_wurf"}

# Bedeutung der Auswahlpunkte, in der Reihenfolge von Einstellungen.WAHL
const BILDRATEN := [60, 120, 0]
const GRASDICHTEN := [.25, .5, .75, 1.0]
const SICHTWEITEN := [.5, .75, 1.0, 1.6]
const SCHATTENWEITEN := [70.0, 110.0, 150.0, 200.0]
const SCHATTENGROESSEN := [2048, 4096, 4096, 8192]
const SCHATTENKANTEN := [
	RenderingServer.SHADOW_QUALITY_HARD,
	RenderingServer.SHADOW_QUALITY_SOFT_LOW,
	RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,
	RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
]
const KANTENGLAETTUNG := [
	Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X
]
const TEXTURSCHAERFE := [
	Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_8X, Viewport.ANISOTROPY_16X
]

## Zuletzt gesetzte Auflösung und Fensterart, damit das Fenster nicht unnötig springt.
static var _letztes_fenster := []


static func wende_an(fenster: Window, welt: Welt) -> void:
	var w := Einstellungen.werte
	for name in TONSPUREN:
		var spur := AudioServer.get_bus_index(name)
		if spur >= 0:
			AudioServer.set_bus_volume_db(spur, linear_to_db(maxf(w[TONSPUREN[name]], .0001)))
	Flug.uebernimm(w)
	if welt.ist_fertig():
		welt.tierwelt.stelle_ein(w.voegel, w.flugzeuge)
		welt.licht.umgebung.tonemap_exposure = Tageslicht.BELICHTUNG * w.helligkeit
		welt.licht.umgebung.fog_density = Tageslicht.DUNST * w.dunst
	if DisplayServer.get_name() == "headless":
		return
	if not _ist_fotomodus():
		_stelle_fenster(fenster)
	_stelle_grafik(fenster)
	if welt.ist_fertig():
		_stelle_landschaft(welt)


static func _ist_fotomodus() -> bool:
	return not OS.get_cmdline_user_args().is_empty()


static func _stelle_fenster(fenster: Window) -> void:
	var w := Einstellungen.werte
	if _letztes_fenster == [w.groesse, w.fenster]:
		return
	_letztes_fenster = [w.groesse, w.fenster]
	if w.fenster == 0:
		fenster.mode = Window.MODE_FULLSCREEN
		return
	fenster.mode = Window.MODE_WINDOWED
	# In voller Auflösung oder so groß, wie der Bildschirm es zulässt
	var ziel := Vector2(Einstellungen.AUFLOESUNGEN[w.groesse])
	var platz := DisplayServer.screen_get_usable_rect(fenster.current_screen)
	var faktor := minf(1.0, minf(platz.size.x * .95 / ziel.x, platz.size.y * .92 / ziel.y))
	fenster.size = Vector2i(ziel * faktor)
	fenster.position = platz.position + (platz.size - fenster.size) / 2


static func _stelle_grafik(fenster: Window) -> void:
	var w := Einstellungen.werte
	# Die 3D-Szene wird unabhängig vom Bildschirm in der gewählten Auflösung berechnet.
	# Der Fotomodus stellt selbst um und wärmt nur klein vor.
	var faktor := .25
	if not _ist_fotomodus():
		var hoehe := float(Einstellungen.rechengroesse().y)
		faktor = clampf(hoehe / maxf(fenster.size.y, 1), .25, 2.0)
	fenster.scaling_3d_scale = faktor
	if faktor < .99:
		# FSR 2 glättet Kanten selbst
		fenster.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		fenster.msaa_3d = Viewport.MSAA_DISABLED
	else:
		fenster.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		fenster.msaa_3d = KANTENGLAETTUNG[w.kanten]
	fenster.anisotropic_filtering_level = TEXTURSCHAERFE[w.textur]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = BILDRATEN[w.bildrate]
	RenderingServer.directional_shadow_atlas_set_size(SCHATTENGROESSEN[w.schatten], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SCHATTENKANTEN[w.schatten])


static func _stelle_landschaft(welt: Welt) -> void:
	var w := Einstellungen.werte
	welt.licht.umgebung.ssao_enabled = w.licht > 0
	welt.licht.umgebung.ssil_enabled = w.licht > 1
	welt.licht.sonne.directional_shadow_max_distance = SCHATTENWEITEN[w.schatten]
	welt.spiegel.visible = w.spiegel > 0
	welt.setze_grasdichte(GRASDICHTEN[w.gras])
	welt.setze_sichtweite(SICHTWEITEN[w.weite])
