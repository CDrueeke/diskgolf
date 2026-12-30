# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends SceneTree
## Misst die Trefferquote beim Putten mit der Streuung der Vorschau "Realistisch".
## Gezielt wird auf die Mitte des größten Bereichs, in dem Würfe treffen.
## Aufruf: godot --headless --path . --script tests/putts.gd [-- links]
## Ohne Angabe wird mit rechts geworfen.

const VERSUCHE := 100
const KRAFTSTUFEN := 20.0
const HOEHENSTUFE := .05
const RICHTUNGSSTUFE := .015

var _gelaende: Gelaende


func _init() -> void:
	var welt := Welt.new()
	root.add_child(welt)
	welt.baue()
	_gelaende = welt.gelaende
	seed(3)
	for meter in [3.0, 5.0, 8.0, 11.0]:
		_miss(meter, "links" in OS.get_cmdline_user_args())
	quit()


func _miss(meter: float, links: bool) -> void:
	var korb := _gelaende.korb
	var lage := _gelaende.bodenpunkt(korb.x + meter * .2, korb.z + meter * .98)
	var hand := Wurfhand.new()
	hand.linkshaender = links
	hand.ziele_auf(korb, lage, true)
	var geradeaus := hand.richtung
	var ziel := _bestes_ziel(hand, lage)
	hand.kraft = ziel.x / KRAFTSTUFEN
	hand.hoehe = ziel.y * HOEHENSTUFE
	hand.richtung = geradeaus + ziel.z * RICHTUNGSSTUFE
	var treffer := 0
	for i in VERSUCHE:
		var wurf := hand.wurf(lage, Vector3.ZERO, true, hand.kraft)
		hand.verwackle(wurf, 1)
		if Flug.rechne(_gelaende, wurf).ende == Flugbahn.Ende.KORB:
			treffer += 1
	var angaben := ["links" if links else "rechts", meter, treffer, VERSUCHE, hand.kraft]
	print("%s, %d m: %d von %d bei Kraft %.2f" % angaben)


## Treffer mit den meisten Treffern in der Nachbarschaft, in Stufen: Kraft, Höhe, Richtung.
func _bestes_ziel(hand: Wurfhand, lage: Vector3) -> Vector3i:
	var geradeaus := hand.richtung
	var treffer := {}
	for kraft in range(4, 20):
		for hoehe in range(0, 10):
			for seite in range(-6, 7):
				hand.hoehe = hoehe * HOEHENSTUFE
				hand.richtung = geradeaus + seite * RICHTUNGSSTUFE
				var wurf := hand.wurf(lage, Vector3.ZERO, true, kraft / KRAFTSTUFEN)
				if Flug.rechne(_gelaende, wurf).ende == Flugbahn.Ende.KORB:
					treffer[Vector3i(kraft, hoehe, seite)] = true
	var bestes := Vector3i.ZERO
	var meiste := 0
	for a in treffer:
		var nachbarn := 0
		for kraft in range(-1, 2):
			for hoehe in range(-1, 2):
				for seite in range(-2, 3):
					nachbarn += int(treffer.has(a + Vector3i(kraft, hoehe, seite)))
		if nachbarn > meiste:
			meiste = nachbarn
			bestes = a
	return bestes
