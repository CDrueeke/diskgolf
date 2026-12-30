# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Zielanzeige
extends Control
## Anzeige beim Zielen: Wurfwerte, Scheibenwahl, Zwischenstand, Wind und Korbmarke.

const KASTENBREITE := 400.0
const SCHEIBENBREITE := 206.0
## Näher am Korb braucht es keine Marke mehr, in Metern.
const MARKE_AB := 6.0
## Ab diesem Abwurfwinkel (Bogenmaß) und dieser Neigung (Grad) erscheint ein Hinweis.
const STEIL_AB := .45
const SCHRAEG_AB := 12.0

var _bahn: Label
var _wurf: Label
var _abstand: Label
var _wind: Label
var _kraft: Label
var _balken: ProgressBar
var _neigung: Label
var _nase: Label
var _abwurf: Label
var _technik: Label
var _tipp: Label
var _wechsel: Label
var _tafel := RichTextLabel.new()
var _scheiben: Array[Panel] = []
## Zuletzt angezeigter Stand, null vor dem ersten.
var _stand: Zielstand


func _init() -> void:
	Baukasten.fuelle(self)
	Baukasten.text(self, "Bahn 4", 64, 60, 40, true)
	_bahn = Baukasten.text(self, "", 30, 60, 112)
	_wurf = Baukasten.text(self, "", 64, -60, 40, true)
	_abstand = Baukasten.text(self, "", 30, -60, 112)
	_wind = Baukasten.text(self, "", 30, -60, 190)
	_baue_wurfwerte()
	_wechsel = Baukasten.text_mittig(self, "", 64, 40, 120, true)
	_baue_tafel()
	_baue_scheibenwahl()
	_tipp = Baukasten.text(self, "", 26, 0, -60)
	_tipp.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_tipp.offset_left = -500
	_tipp.offset_right = 500
	_tipp.offset_top = -86
	_tipp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## Vor jedem Einblenden: alte Marken und Meldungen verschwinden.
func beginne() -> void:
	_bahn.text = "Par %d, %s" % [Bahn.PAR, Anzeigetext.strecke(Bahn.LAENGE)]
	_wechsel.text = ""
	_stand = null
	queue_redraw()


## Kündigt drei Sekunden lang den nächsten Spieler an.
func kuendige_an(spieler: Spieler) -> void:
	var text := "%s wirft" % spieler.name
	_wechsel.text = text
	_wechsel.add_theme_color_override("font_color", spieler.farbe)
	var raeume_weg := func() -> void:
		if _wechsel.text == text:
			_wechsel.text = ""
	get_tree().create_timer(3.0, false).timeout.connect(raeume_weg)


func zeige(stand: Zielstand) -> void:
	_stand = stand
	var hand := stand.hand
	_wurf.text = "%d. Wurf" % stand.wurfnummer
	_abstand.text = "%s zum Korb" % Anzeigetext.entfernung(stand.abstand)
	_kraft.text = "%d %%" % roundi(hand.kraft * 100)
	_balken.value = hand.kraft
	_neigung.text = "flach"
	if hand.neigung != 0:
		_neigung.text = "%d° %s" % [absi(roundi(hand.neigung)), Anzeigetext.seite(hand.neigung)]
	_nase.text = Anzeigetext.winkel(hand.nase)
	_abwurf.text = Anzeigetext.winkel(rad_to_deg(hand.hoehe))
	_technik.text = "Vorhand" if hand.vorhand else "Rückhand"
	if hand.linkshaender:
		_technik.text += ", links"
	_zeige_tafel(stand)
	var mit_wind: bool = Einstellungen.werte.windpfeil == 1
	_wind.text = Anzeigetext.wind(stand.wind.length()) if mit_wind else ""
	if mit_wind and stand.wind.length() >= .5:
		_wind.text += "\n" + Anzeigetext.windherkunft(_windwinkel())
	_tipp.text = _finde_tipp(hand)
	for i in _scheiben.size():
		var rand := Baukasten.ORANGE if i == hand.scheibe else Color.TRANSPARENT
		_scheiben[i].add_theme_stylebox_override(
			"panel", Baukasten.stil(Baukasten.dunkel(.88), rand)
		)
	queue_redraw()


## Hinweis zur Bedienung, bei ungewöhnlicher Haltung mit deren Folge.
func _finde_tipp(hand: Wurfhand) -> String:
	if hand.hoehe > STEIL_AB:
		return "Sehr steiler Abwurf: Die Scheibe steigt hoch und kommt kaum voran"
	if not hand.zieht:
		return "Linke Maustaste halten und zurückziehen"
	if absf(hand.neigung) >= SCHRAEG_AB:
		var seite := Anzeigetext.seite(hand.neigung)
		return "Scheibe nach %s geneigt: Für einen flachen Wurf gerade zurückziehen" % seite
	return "Loslassen wirft, rechte Maustaste bricht ab"


func _baue_wurfwerte() -> void:
	var k := Baukasten.kasten(self, 60, -296, KASTENBREITE, 236)
	_kraft = _baue_zeile(k, "Kraft", 14)
	_balken = Baukasten.balken(k, 24, 56, KASTENBREITE - 48)
	_neigung = _baue_zeile(k, "Neigung", 78)
	_nase = _baue_zeile(k, "Nasenwinkel (W, S)", 114)
	_abwurf = _baue_zeile(k, "Abwurfwinkel", 150)
	_technik = _baue_zeile(k, "Technik (F)", 186)


## Bezeichnung links, Wert rechts. Liefert das Feld für den Wert.
func _baue_zeile(eltern: Control, bezeichnung: String, y: float) -> Label:
	Baukasten.text(eltern, bezeichnung, 28, 24, y)
	return Baukasten.text(eltern, "", 28, -24, y, true)


func _baue_tafel() -> void:
	_tafel.bbcode_enabled = true
	_tafel.add_theme_constant_override("outline_size", 8)
	_tafel.add_theme_color_override("font_outline_color", Baukasten.dunkel(.75))
	_tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tafel.position = Vector2(60, 180)
	_tafel.size = Vector2(560, 420)
	add_child(_tafel)


func _baue_scheibenwahl() -> void:
	for i in Scheibe.ALLE.size():
		var x := -60 - (2 - i) * (SCHEIBENBREITE + 20) - SCHEIBENBREITE
		var k := Baukasten.kasten(self, x, -150, SCHEIBENBREITE, 90)
		var werte := []
		for wert in Scheibe.ALLE[i].werte:
			werte.append(Anzeigetext.zahl(wert))
		Baukasten.text(k, Scheibe.ALLE[i].name, 32, 20, 8, true)
		Baukasten.text(k, " / ".join(werte), 24, 20, 48)
		_scheiben.append(k)


## Zwischenstand aller Spieler. Allein gibt es keinen.
func _zeige_tafel(stand: Zielstand) -> void:
	var text := ""
	if stand.runde.spieler.size() > 1:
		for spieler in stand.runde.spieler:
			var lage := "eingelocht"
			if not spieler.fertig:
				lage = Anzeigetext.strecke(spieler.abstand_zu(stand.korb))
			text += (
				"[color=#%s]●[/color] [color=%s]%s  %d, %s[/color]\n"
				% [
					spieler.farbe.to_html(false),
					"#ffffff" if spieler == stand.am_zug else "#ffffffd0",
					# Eckige Klammern im Namen wären sonst Formatbefehle
					spieler.name.replace("[", "("),
					spieler.wurfzahl(),
					lage
				]
			)
	if _tafel.text != text:
		_tafel.text = text


func _draw() -> void:
	if _stand == null:
		return
	if Einstellungen.werte.marke == 1 and _stand.abstand > MARKE_AB:
		_zeichne_korbmarke()
	if Einstellungen.werte.windpfeil == 1 and _stand.wind.length() >= .5:
		_zeichne_windpfeil()


func _zeichne_korbmarke() -> void:
	var p := _stand.korb_im_bild * (size / get_viewport_rect().size)
	if p.x <= 0 or p.y <= 0:
		return
	draw_colored_polygon([p, p + Vector2(-11, -18), p + Vector2(11, -18)], Color.WHITE)
	draw_string(
		Baukasten.FETT,
		p + Vector2(-80, -28),
		Anzeigetext.strecke(_stand.abstand),
		HORIZONTAL_ALIGNMENT_CENTER,
		160,
		28,
		Color.WHITE
	)


## Wohin der Wind weht, bezogen auf die Blickrichtung: 0 nach vorn, positiv nach rechts.
func _windwinkel() -> float:
	return atan2(_stand.wind.x, -_stand.wind.z) - _stand.hand.richtung


## Der Pfeil zeigt, wohin der Wind weht. Nach oben heißt Rückenwind.
func _zeichne_windpfeil() -> void:
	var winkel := _windwinkel()
	var mitte := Vector2(size.x - 104, 328)
	var r := Vector2(sin(winkel), -cos(winkel))
	var quer := r.orthogonal()
	draw_circle(mitte, 42, Baukasten.dunkel(.7))
	draw_line(mitte - r * 26, mitte + r * 12, Color.WHITE, 5, true)
	var spitze := [mitte + r * 30, mitte + r * 8 + quer * 13, mitte + r * 8 - quer * 13]
	draw_colored_polygon(spitze, Color.WHITE)
