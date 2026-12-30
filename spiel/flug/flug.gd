# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Flug
extends RefCounted
## Berechnet einen Wurf vollständig im Voraus. Gleiche Eingaben ergeben immer denselben
## Flug, unabhängig von der Bildrate.
##
## Modell: Die Scheibe ist ein Kreisel im Luftstrom. Auftrieb, Widerstand und Kippmoment
## hängen vom Anstellwinkel ab. Das Kippmoment kippt die Scheibe nicht nach vorn oder
## hinten, sondern dreht ihre Achse zur Seite (Präzession). Daraus entstehen Turn, Fade,
## Hyzer und die Wirkung des Windes, ohne dass sie einzeln vorgegeben wären.
## Ausführlich in docs/FLUGMODELL.md.

## Rechenschritte je Sekunde für den Wurf und für die Vorschau beim Zielen.
const TAKT := 120.0
const TAKT_VORSCHAU := 60.0
## Längste Dauer in Sekunden.
const DAUER := 20.0
const DAUER_VORSCHAU := 12.0
const ERDANZIEHUNG := 9.81
## Bis zu dieser Entfernung vom Korb wird geputtet, in Metern.
const PUTTWEITE := 12.0
## Trägheitsmoment um die Hochachse je Kilogramm, in m².
const TRAEGHEIT := .00674
## Höhe der liegenden Scheibe über dem Boden.
const AUFLAGE := .02
## Grenzen des Spielfelds.
const AUS_X := 150.0
const AUS_Z_VORN := -215.0
const AUS_Z_HINTEN := 120.0

# Einstellungen der Seite "Simulation", siehe uebernimm()
static var masse := .175
static var luftdichte := dichte(1000, 15)
static var kraftfaktor := 1.0
static var drehfaktor := 1.0

# Zustand während einer Berechnung
var _gelaende: Gelaende
var _wurf: Wurf
var _bahn := Flugbahn.new()
var _vorschau := false
var _dt := 0.0
var _zeit := 0.0
var _ort := Vector3.ZERO
var _tempo := Vector3.ZERO
## Drehachse der Scheibe, zeigt aus ihrer Oberseite.
var _achse := Vector3.UP
## Winkelgeschwindigkeit in 1/s.
var _drehzahl := 0.0
var _rutscht := false
var _baumtreffer: Baumtreffer
var _korbtreffer: Korbtreffer


## Luftdichte in kg/m³ aus der Höhe über dem Meer (m) und der Temperatur (°C).
static func dichte(hoehe: float, waerme: float) -> float:
	return 1.225 * exp(-hoehe / 8400.0) * 288.15 / (273.15 + waerme)


## Übernimmt die Werte der Einstellungsseite "Simulation".
static func uebernimm(werte: Dictionary) -> void:
	masse = werte.gewicht / 1000.0
	luftdichte = dichte(werte.seehoehe, werte.waerme)
	kraftfaktor = werte.wurfkraft
	drehfaktor = werte.drehung
	Korbtreffer.kettenhalt = Korbtreffer.HALTESTUFEN[werte.kette]


## Abwurftempo in m/s. kraft: 0 bis 1.
static func abwurftempo(scheibe: int, kraft: float, putt: bool) -> float:
	if putt:
		return 4.0 + kraft * 9.0
	return Scheibe.ALLE[scheibe].tempo * (.42 + .58 * kraft) * kraftfaktor


## Berechnet den Wurf bis zum Liegenbleiben.
static func rechne(gelaende: Gelaende, wurf: Wurf) -> Flugbahn:
	return Flug.new(gelaende, wurf, false)._laufe()


## Gröbere Berechnung bis zum ersten Bodenkontakt, ohne Bäume, Korb und Wasser.
static func rechne_vorschau(gelaende: Gelaende, wurf: Wurf) -> Flugbahn:
	return Flug.new(gelaende, wurf, true)._laufe()


## Um wie viel der Wind das Ziel verschiebt: x nach rechts, y nach vorn, in Metern und bezogen
## auf die Abwurfrichtung. Verglichen werden zwei Flüge ohne Hindernisse, mit und ohne Wind.
static func windwirkung(gelaende: Gelaende, wurf: Wurf) -> Vector2:
	var ruhig := Wurf.neu(
		wurf.start, wurf.scheibe, wurf.tempo, wurf.richtung, wurf.hoehe, wurf.neigung
	)
	ruhig.nase = wurf.nase
	ruhig.drehsinn = wurf.drehsinn
	var weg := rechne_vorschau(gelaende, wurf).ziel - rechne_vorschau(gelaende, ruhig).ziel
	return Vector2(weg.x, -weg.z).rotated(wurf.richtung)


func _init(gelaende: Gelaende, wurf: Wurf, vorschau: bool) -> void:
	_gelaende = gelaende
	_wurf = wurf
	_vorschau = vorschau
	_dt = 1.0 / (TAKT_VORSCHAU if vorschau else TAKT)
	_ort = wurf.start
	var bug := Vector3(
		sin(wurf.richtung) * cos(wurf.hoehe), sin(wurf.hoehe), -cos(wurf.richtung) * cos(wurf.hoehe)
	)
	_tempo = bug * wurf.tempo
	bug = _tempo / wurf.tempo
	# Achse senkrecht zur Flugrichtung, dann um Nasenwinkel und Neigung gedreht
	_achse = bug.cross(Vector3.UP).normalized().cross(bug)
	_achse = (_achse * cos(wurf.nase) - bug * sin(wurf.nase)).rotated(bug, wurf.neigung)
	_achse = _achse.normalized()
	# Die Scheibe rollt gleichsam aus der Hand: Randtempo gleich halbes Abwurftempo
	_drehzahl = .5 * wurf.tempo / Scheibe.RADIUS * drehfaktor
	_bahn.abwurftempo = wurf.tempo
	_bahn.umdrehungen = _drehzahl * 60 / TAU
	_bahn.takt = 1.0 / _dt
	_baumtreffer = Baumtreffer.new(gelaende, wurf)
	_korbtreffer = Korbtreffer.new(gelaende.korb)


func _laufe() -> Flugbahn:
	var hoechster := _ort.y
	var dauer := DAUER_VORSCHAU if _vorschau else DAUER
	_bahn.fuege_bild_an(_ort, _achse)
	while _zeit < dauer:
		_zeit += _dt
		var weiter := _rutsche() if _rutscht else _fliege()
		if not weiter:
			break
		_bahn.fuege_bild_an(_ort, _achse)
		hoechster = maxf(hoechster, _ort.y)
	if absf(_ort.x) > AUS_X or _ort.z < AUS_Z_VORN or _ort.z > AUS_Z_HINTEN:
		_bahn.ende = Flugbahn.Ende.AUS
	_bahn.ziel = _ort
	_bahn.scheitel = hoechster - _wurf.start.y
	_bahn.dauer = _zeit
	return _bahn


## Ein Schritt in der Luft. Liefert false, wenn der Flug zu Ende ist.
func _fliege() -> bool:
	var flugrichtung := _wirke_luftkraefte()
	var vorher := _ort
	_ort += _tempo * _dt
	if not _vorschau:
		_pruefe_baeume(vorher, flugrichtung)
		if not _pruefe_korb(vorher):
			return false
		if _ort.y < Gelaende.WASSERSPIEGEL and _gelaende.ist_wasser(_ort.x, _ort.z):
			_ort.y = Gelaende.WASSERSPIEGEL
			return _versinke(1.0)
	return _pruefe_boden()


## Luftkräfte, Schwerkraft und Präzession. Liefert die Richtung gegenüber der Luft.
func _wirke_luftkraefte() -> Vector3:
	var scheibe: Dictionary = Scheibe.ALLE[_wurf.scheibe]
	var luft := _tempo - _wurf.wind
	var betrag := maxf(luft.length(), .01)
	var richtung := luft / betrag
	var anteil := richtung.dot(_achse)
	var anstellwinkel := asin(clampf(-anteil, -1, 1))
	var flaeche := PI * Scheibe.RADIUS * Scheibe.RADIUS
	# Staudruck mal Fläche: Kraft in Newton bei einem Beiwert von 1
	var kraft := .5 * luftdichte * betrag * betrag * flaeche

	# Auftrieb wirkt senkrecht zur Anströmung, Widerstand ihr entgegen
	var auftriebsrichtung := _einheit(_achse - richtung * anteil)
	var auftrieb: float = scheibe.auftrieb[0] + scheibe.auftrieb[1] * anstellwinkel
	var schraege := anstellwinkel + .05
	var widerstand: float = scheibe.widerstand[0] + scheibe.widerstand[1] * schraege * schraege
	var beschleunigung := (
		(auftriebsrichtung * clampf(auftrieb, -.9, 1.1) - richtung * widerstand) * kraft / masse
	)
	beschleunigung.y -= ERDANZIEHUNG
	_tempo += beschleunigung * _dt

	# Der Kreisel weicht dem Kippmoment zur Seite aus, umso langsamer, je schneller er dreht
	var quer := _einheit(richtung.cross(_achse))
	var moment: float = scheibe.kippmoment[0] + scheibe.kippmoment[1] * anstellwinkel
	moment *= kraft * Scheibe.RADIUS * 2
	var drehimpuls := masse * TRAEGHEIT * _drehzahl
	_achse = (_achse + quer * _dt * _wurf.drehsinn * moment / drehimpuls).normalized()
	_drehzahl *= exp(-.04 * _dt)
	return richtung


func _pruefe_baeume(vorher: Vector3, flugrichtung: Vector3) -> void:
	var stamm := _baumtreffer.stammtreffer(vorher, _ort, _tempo)
	if stamm:
		if stamm.wucht > 0:
			_bahn.melde("holz", clampf(stamm.wucht / 15, .2, 1))
		_tempo = stamm.tempo
		_ort = stamm.ort
		_drehzahl *= .6
		_achse = (_achse + stamm.normale * .25).normalized()
	var war_im_laub := _baumtreffer.im_laub
	if _baumtreffer.pruefe_laub(_ort):
		if not war_im_laub:
			_bahn.melde("laub", clampf(_tempo.length() / 20, .2, 1))
		var ablenkung := _baumtreffer.ablenkung
		_tempo *= exp(-_dt * 3.2)
		_tempo += Vector3(-_tempo.z, 0, _tempo.x) * ablenkung * .35 * _dt
		_achse = _achse.rotated(flugrichtung, ablenkung * _dt * .8)


## Liefert false, wenn die Scheibe im Korb liegt.
func _pruefe_korb(vorher: Vector3) -> bool:
	var treffer := _korbtreffer.pruefe(vorher, _ort, _tempo, _zeit)
	if treffer == null:
		return true
	_bahn.melde(treffer.klang, treffer.lautstaerke)
	_ort = treffer.ort
	_tempo = treffer.tempo
	if not treffer.gefangen:
		return true
	_bahn.ende = Flugbahn.Ende.KORB
	_bahn.fuege_bild_an(_ort, _achse)
	_korbtreffer.lass_fallen(_bahn, 1.0 / _dt)
	return false


## Liefert false, wenn die Vorschau am Boden endet.
func _pruefe_boden() -> bool:
	var boden := _gelaende.boden(_ort.x, _ort.z) + AUFLAGE
	if _ort.y > boden:
		return true
	_ort.y = boden
	if _vorschau:
		_bahn.fuege_bild_an(_ort, _achse)
		return false
	var normale := _gelaende.bodennormale(_ort.x, _ort.z)
	var aufprall := _tempo.dot(normale)
	_bahn.melde("boden", clampf(-aufprall / 6, .15, 1))
	var entlang := _tempo - normale * aufprall
	_tempo = entlang * .62 - normale * aufprall * .24
	# Springt sie kaum noch, rutscht sie weiter
	_rutscht = _tempo.dot(normale) < .7
	return true


## Ein Schritt am Boden. Liefert false, wenn die Scheibe liegt oder im Wasser ist.
func _rutsche() -> bool:
	var normale := _gelaende.bodennormale(_ort.x, _ort.z)
	_tempo -= normale * _tempo.dot(normale)
	var hangabtrieb := Vector3.DOWN * ERDANZIEHUNG + normale * ERDANZIEHUNG * normale.y
	_tempo += hangabtrieb * _dt * .35
	var betrag := _tempo.length()
	_tempo = _tempo.normalized() * maxf(0, betrag - 5.5 * _dt)
	_ort += _tempo * _dt
	var boden := _gelaende.boden(_ort.x, _ort.z)
	if _gelaende.ist_wasser(_ort.x, _ort.z) and boden < Gelaende.WASSERSPIEGEL - .05:
		return _versinke(.7)
	_ort.y = boden + AUFLAGE
	_achse = _achse.lerp(normale, _dt * 9).normalized()
	# Am Mast des Korbs bleibt sie liegen
	if Vector2(_ort.x - _gelaende.korb.x, _ort.z - _gelaende.korb.z).length() < .13:
		_tempo = Vector3.ZERO
	if betrag < .15:
		_bahn.fuege_bild_an(_ort, _achse)
		return false
	return true


func _versinke(lautstaerke: float) -> bool:
	_bahn.ende = Flugbahn.Ende.WASSER
	_bahn.melde("platsch", lautstaerke)
	_bahn.fuege_bild_an(_ort, _achse)
	return false


## Einheitsvektor, bei verschwindender Länge null.
static func _einheit(v: Vector3) -> Vector3:
	return v.normalized() if v.length() > 1e-4 else Vector3.ZERO
