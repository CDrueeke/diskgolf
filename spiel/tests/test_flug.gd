# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends Pruefung
## Flugverhalten ohne Hindernisse und Wirkung der Simulationseinstellungen.
## Aufruf: godot --headless --path . --script tests/test_flug.gd

## Abwurf vom Abschlag, Höhe wird in pruefe() gesetzt.
var start := Vector3(0, 0, -1.7)
var gelaende := Gelaende.new()


func pruefe() -> void:
	gelaende.berechne()
	start.y = gelaende.boden(0, 0) + 1.28
	_pruefe_weiten()
	_pruefe_kurven()
	_pruefe_seitenwind()
	_pruefe_fade()
	_pruefe_einstellungen()
	_miss_rechenzeit()


func _wirf(
	scheibe: int, tempo: float, neigung := 0.0, wind := Vector3.ZERO, nase := 0.0, drehsinn := -1.0
) -> Flugbahn:
	var wurf := Wurf.neu(start, scheibe, tempo, 0, .12, neigung, wind)
	wurf.nase = nase
	wurf.drehsinn = drehsinn
	return Flug.rechne(gelaende, wurf)


func _weite(scheibe: int, kraft: float, wind := Vector3.ZERO) -> float:
	var ziel := _wirf(scheibe, Flug.abwurftempo(scheibe, kraft, false), 0, wind).ziel
	return Vector2(ziel.x, ziel.z).length()


func _pruefe_weiten() -> void:
	var driver := _weite(Scheibe.DRIVER, 1)
	var midrange := _weite(Scheibe.MIDRANGE, 1)
	var putter := _weite(Scheibe.PUTTER, 1)
	var plausibel := driver > 100 and driver < 190 and putter > 45
	erwarte(
		"Weiten: Driver > Midrange > Putter",
		plausibel and driver > midrange and midrange > putter,
		"%.0f, %.0f, %.0f m" % [driver, midrange, putter]
	)
	var gegenwind := Vector3(0, 0, 4)
	erwarte(
		"Gegenwind verkürzt",
		_weite(Scheibe.DRIVER, .8, gegenwind) < _weite(Scheibe.DRIVER, .8, -gegenwind)
	)
	var erster := _wirf(Scheibe.DRIVER, 24, .1)
	var zweiter := _wirf(Scheibe.DRIVER, 24, .1)
	erwarte("Gleicher Wurf, gleicher Flug", erster.orte == zweiter.orte)


func _pruefe_kurven() -> void:
	var links := _wirf(Scheibe.DRIVER, 24, -.3).ziel.x
	var rechts := _wirf(Scheibe.DRIVER, 24, .3).ziel.x
	erwarte("Neigung lenkt", links < rechts - 10, "%.0f, %.0f m" % [links, rechts])
	erwarte("Langsamer Driver fadet nach links", _wirf(Scheibe.DRIVER, 18).ziel.x < -3)
	var vorhand := _wirf(Scheibe.DRIVER, 18, 0, Vector3.ZERO, 0, Wurf.GEGEN_UHRZEIGERSINN)
	erwarte("Vorhand spiegelt die Kurve", vorhand.ziel.x > 3)
	var still := _weiteste_auslenkung(Vector3.ZERO)
	var gegen := _weiteste_auslenkung(Vector3(0, 0, 5))
	erwarte("Gegenwind verstärkt den Turn", gegen > still + 3, "%.1f, %.1f m" % [gegen, still])
	var flach := _wirf(Scheibe.DRIVER, 28.5).scheitel
	var steil := _wirf(Scheibe.DRIVER, 28.5, 0, Vector3.ZERO, .087).scheitel
	erwarte("Hohe Nase steigt", steil > flach + 2)


## Größter Abstand nach rechts bei vollem Wurf mit dem Driver.
func _weiteste_auslenkung(wind: Vector3) -> float:
	var x := -INF
	for ort in _wirf(Scheibe.DRIVER, 28.5, 0, wind).orte:
		x = maxf(x, ort.x)
	return x


func _pruefe_einstellungen() -> void:
	# Je Regler: geänderter Wert und erwartete Mindestverschiebung des Ziels in Metern
	var faelle := {
		wurfkraft = [.7, 20.0],
		drehung = [.6, 2.0],
		gewicht = [150.0, 2.0],
		seehoehe = [3000.0, 2.0],
		waerme = [-10.0, .5],
	}
	var vorher := _ziel_mit(Einstellungen.VORGABE)
	for name in faelle:
		var werte := Einstellungen.VORGABE.duplicate()
		werte[name] = faelle[name][0]
		var weg := _ziel_mit(werte).distance_to(vorher)
		erwarte("Regler %s verändert den Flug" % name, weg > faelle[name][1], "%.1f m" % weg)
	Flug.uebernimm(Einstellungen.VORGABE)


func _ziel_mit(werte: Dictionary) -> Vector3:
	Flug.uebernimm(werte)
	return _wirf(Scheibe.DRIVER, Flug.abwurftempo(Scheibe.DRIVER, 1, false)).ziel


## Seitenwind schiebt in die Richtung, in die der Pfeil zeigt, bei jeder Abwurfrichtung.
func _pruefe_seitenwind() -> void:
	var nach_rechts := Vector3(3, 0, 0)
	for scheibe in Scheibe.ALLE.size():
		var still := _wirf(scheibe, 22).ziel.x
		var rechts := _wirf(scheibe, 22, 0, nach_rechts).ziel.x
		var links := _wirf(scheibe, 22, 0, -nach_rechts).ziel.x
		erwarte(
			"Seitenwind schiebt mit dem Wind: " + Scheibe.ALLE[scheibe].name,
			rechts > still + 2 and links < still - 2,
			"links %.1f, still %.1f, rechts %.1f m" % [links, still, rechts]
		)
	for richtung in [0.0, 1.0, -2.0]:
		var wind := nach_rechts.rotated(Vector3.UP, -richtung)
		var wurf := Wurf.neu(start, Scheibe.MIDRANGE, 22, richtung, .12, 0, wind)
		var wirkung := Flug.windwirkung(gelaende, wurf)
		erwarte("Windwirkung bei Richtung %.0f" % richtung, wirkung.x > 2, "%.1f m" % wirkung.x)
	var texte := [0.0, PI / 2, PI, -PI / 2].map(Anzeigetext.windherkunft)
	var erwartet := ["Rückenwind", "von links", "Gegenwind", "von rechts"]
	erwarte("Windherkunft in Worten", texte == erwartet)


## Ein flacher Wurf soll ungefähr dort landen, wohin gezielt wurde.
func _pruefe_fade() -> void:
	for scheibe in Scheibe.ALLE.size():
		var voll := _wirf(scheibe, Flug.abwurftempo(scheibe, 1, false)).ziel.x
		var mittel := _wirf(scheibe, Flug.abwurftempo(scheibe, .7, false)).ziel.x
		erwarte(
			"Flacher Wurf fadet mäßig: " + Scheibe.ALLE[scheibe].name,
			voll > -10 and voll < 5 and mittel > -16 and mittel < -1,
			"voll %.1f, 70 %% %.1f m" % [voll, mittel]
		)


func _miss_rechenzeit() -> void:
	var wurf := Wurf.neu(start, Scheibe.DRIVER, 26, .1, .13)
	var beginn := Time.get_ticks_usec()
	for i in 5:
		Flug.rechne(gelaende, wurf)
	var mitte := Time.get_ticks_usec()
	for i in 5:
		Flug.rechne_vorschau(gelaende, wurf)
	var ende := Time.get_ticks_usec()
	var zeiten := [(mitte - beginn) / 5000.0, (ende - mitte) / 5000.0]
	print("       Rechenzeit Wurf %.1f ms, Vorschau %.1f ms" % zeiten)
