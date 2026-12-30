# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Baukasten
extends RefCounted
## Einheitliche Bausteine der Oberfläche: Seiten, Texte, Kästen und Knöpfe.
##
## Entworfen ist alles für 1920 x 1080, das Fenster skaliert mit. Negative Positionen
## zählen vom rechten beziehungsweise unteren Rand.

const ORANGE := Color("ff6a2e")
const DUNKELGRUEN := Color(.043, .11, .094)
const SCHRIFT_AUF_ORANGE := Color("190a03")
## Hinterlegung für Felder, die sich anklicken lassen.
const FELDGRAU := Color(1, 1, 1, .09)
const FETT: Font = preload("res://schrift/BarlowCondensed-SemiBold.ttf")
const NORMAL: Font = preload("res://schrift/BarlowCondensed-Medium.ttf")


static func dunkel(deckung: float) -> Color:
	return Color(DUNKELGRUEN, deckung)


## Lässt ein Element seinen ganzen Rahmen füllen, ohne Mausklicks abzufangen.
static func fuelle(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func setze(c: Control, x: float, y: float, breite: float, hoehe: float) -> void:
	c.anchor_left = 1.0 if x < 0 else 0.0
	c.anchor_right = c.anchor_left
	c.anchor_top = 1.0 if y < 0 else 0.0
	c.anchor_bottom = c.anchor_top
	c.offset_left = x
	c.offset_right = x + breite
	c.offset_top = y
	c.offset_bottom = y + hoehe


## Text mit weichem Schatten. Bei negativem x steht er rechtsbündig.
static func text(
	eltern: Control, inhalt: String, groesse: int, x: float, y: float, fett := false
) -> Label:
	var l := Label.new()
	l.text = inhalt
	l.add_theme_font_size_override("font_size", groesse)
	if fett:
		l.add_theme_font_override("font", FETT)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .45))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_outline_size", 6)
	eltern.add_child(l)
	if x < 0:
		setze(l, x - 900, y, 900, groesse * 1.2)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		setze(l, x, y, 1100, groesse * 1.2)
	return l


## Text in der Bildmitte zwischen den Höhen oben und unten.
static func text_mittig(
	eltern: Control, inhalt: String, groesse: int, oben: float, unten: float, fett := false
) -> Label:
	var l := text(eltern, inhalt, groesse, 0, 0, fett)
	l.anchor_left = 0
	l.anchor_right = 1
	l.offset_left = 0
	l.offset_right = 0
	l.anchor_top = 1.0 if oben < 0 else 0.0
	l.anchor_bottom = l.anchor_top
	l.offset_top = oben
	l.offset_bottom = unten
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Abgerundete Fläche mit Rahmen.
static func stil(farbe: Color, rand := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.set_corner_radius_all(9)
	s.set_border_width_all(3)
	s.border_color = rand
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 6
	s.content_margin_bottom = 8
	return s


static func kasten(eltern: Control, x: float, y: float, breite: float, hoehe: float) -> Panel:
	var k := Panel.new()
	k.add_theme_stylebox_override("panel", stil(dunkel(.88)))
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eltern.add_child(k)
	setze(k, x, y, breite, hoehe)
	return k


## Balken für Werte von 0 bis 1.
static func balken(eltern: Control, x: float, y: float, breite: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 1
	b.step = .001
	var fuellung := stil(ORANGE)
	fuellung.set_border_width_all(0)
	fuellung.set_corner_radius_all(6)
	var grund: StyleBoxFlat = fuellung.duplicate()
	grund.bg_color = Color(1, 1, 1, .2)
	b.add_theme_stylebox_override("fill", fuellung)
	b.add_theme_stylebox_override("background", grund)
	b.position = Vector2(x, y)
	b.size = Vector2(breite, 12)
	eltern.add_child(b)
	return b


## Legt einen dunklen Schleier über die Landschaft.
static func dunkle_ab(eltern: Control, deckung := .72) -> void:
	var c := ColorRect.new()
	c.color = dunkel(deckung)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	eltern.add_child(c)


static func knopf(
	eltern: Control, inhalt: String, x: float, y: float, aktion: Callable, groesse := 52
) -> Button:
	var b := Button.new()
	b.text = inhalt
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", FETT)
	b.add_theme_font_size_override("font_size", groesse)
	b.add_theme_stylebox_override("normal", stil(Color.TRANSPARENT))
	b.add_theme_stylebox_override("focus", stil(Color.TRANSPARENT, ORANGE))
	for zustand in ["hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(zustand, stil(ORANGE))
		b.add_theme_color_override("font_%s_color" % zustand, SCHRIFT_AUF_ORANGE)
	b.pressed.connect(aktion)
	eltern.add_child(b)
	b.position = Vector2(x, y)
	return b


## Knöpfe untereinander. eintraege: [[Beschriftung, Aktion], ...]
static func knopfliste(eltern: Control, eintraege: Array, x: float, y: float) -> void:
	for eintrag in eintraege:
		knopf(eltern, eintrag[0], x, y, eintrag[1])
		y += 86


## Entfernt alle Kinder, damit eine Seite neu aufgebaut werden kann.
static func leere(c: Control) -> void:
	for kind in c.get_children():
		c.remove_child(kind)
		kind.queue_free()
