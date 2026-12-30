# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Korbtreffer
extends RefCounted
## Prüft, was am Korb geschieht: Band, Ketten, Käfig oder ein Treffer.
## Die Maße entsprechen dem sichtbaren Modell in welt/korb.gd.

## Haltekraft der Ketten für die Einstellungen Streng, Normal und Nachsichtig.
const HALTESTUFEN := [14.0, 17.5, 22.0]
## Teilschritte je Rechenschritt, eine schnelle Scheibe legt darin 24 cm zurück.
const TEILSCHRITTE := 16
## Nach dem Durchschlagen reagieren die Ketten so lange nicht, in Sekunden.
const KETTENPAUSE := .25

static var kettenhalt := 17.5

var _korb: Vector3
var _ketten_frei_bis := 0.0


func _init(korb: Vector3) -> void:
	_korb = korb


## Prüft den Schritt von a nach b. Liefert null, wenn nichts getroffen wurde.
func pruefe(a: Vector3, b: Vector3, tempo: Vector3, zeit: float) -> Treffer:
	if b.distance_to(_korb + Vector3.UP) >= 2.5:
		return null
	for i in range(1, TEILSCHRITTE + 1):
		var ort := a.lerp(b, float(i) / TEILSCHRITTE)
		var hoehe := ort.y - _korb.y
		var abstand := Vector3(ort.x - _korb.x, 0, ort.z - _korb.z)
		var radius := abstand.length()
		var normale := abstand / maxf(radius, 1e-4)
		var nach_innen := tempo.dot(normale) < 0
		var rand := Scheibe.RADIUS * .8
		if hoehe > 1.32 and hoehe < 1.48:
			if radius < Korb.BAND_RADIUS + rand and radius > .2 and nach_innen:
				return _pralle_ab(ort, normale, tempo, .6)
		if hoehe > Korb.KAEFIG_OBEN and hoehe <= 1.32 and zeit >= _ketten_frei_bis:
			# Die Ketten laufen nach unten zusammen
			var weite := (hoehe - Korb.KAEFIG_OBEN) / .52
			if radius < lerpf(.06, .26, weite) + Scheibe.RADIUS * .5:
				return _triff_ketten(ort, abstand, tempo, zeit)
		if hoehe > .55 and hoehe <= Korb.KAEFIG_OBEN:
			if radius < .30 and tempo.y < 0 and a.y - _korb.y > .78:
				return _falle_hinein(ort, tempo)
			if radius < Korb.KAEFIG_RADIUS + rand and radius > .28 and nach_innen:
				return _pralle_ab(ort, normale, tempo, .55)
	return null


## Hängt den Fall von den Ketten in den Käfig an die Bahn an.
func lass_fallen(bahn: Flugbahn, takt: float) -> void:
	var ort := bahn.orte[-1]
	var achse := bahn.achsen[-1]
	var seite := Vector3(ort.x - _korb.x, 0, ort.z - _korb.z)
	seite = (seite.normalized() if seite.length() > .01 else Vector3.RIGHT) * .17
	var ziel := Vector3(_korb.x + seite.x, _korb.y + .60, _korb.z + seite.z)
	var fallen := 0.0
	for i in 90:
		fallen -= Flug.ERDANZIEHUNG / takt
		ort.x = lerpf(ort.x, ziel.x, .07)
		ort.z = lerpf(ort.z, ziel.z, .07)
		ort.y = maxf(ziel.y, ort.y + fallen / takt * .75)
		achse = achse.lerp(Vector3(.12, 1, 0), .05).normalized()
		bahn.fuege_bild_an(ort, achse)
		if ort.y == ziel.y and fallen < -1:
			bahn.melde("kette_leicht", .6)
			fallen = 0


## Band oder Käfig von außen. daempfung: Anteil des Tempos, der bleibt.
func _pralle_ab(ort: Vector3, normale: Vector3, tempo: Vector3, daempfung: float) -> Treffer:
	var t := Treffer.new()
	t.klang = "band"
	t.lautstaerke = clampf(tempo.length() / 12, .3, 1)
	t.ort = ort + normale * .02
	t.tempo = (tempo - normale * tempo.dot(normale) * 1.35) * daempfung
	return t


## Zu schnelle oder zu weit außen treffende Scheiben schlagen durch die Ketten.
func _triff_ketten(ort: Vector3, abstand: Vector3, tempo: Vector3, zeit: float) -> Treffer:
	var versatz := abstand.dot(Vector3(-tempo.z, 0, tempo.x).normalized())
	var wucht := tempo.length() * (1.0 + absf(versatz) * 3.2)
	var t := Treffer.new()
	t.klang = "kette"
	t.lautstaerke = clampf(tempo.length() / 12, .35, 1)
	t.ort = ort
	t.gefangen = wucht < kettenhalt
	t.tempo = tempo.rotated(Vector3.UP, signf(versatz) * -.5) * .42
	_ketten_frei_bis = zeit + KETTENPAUSE
	return t


func _falle_hinein(ort: Vector3, tempo: Vector3) -> Treffer:
	var t := Treffer.new()
	t.klang = "kette_leicht"
	t.lautstaerke = .5
	t.ort = ort
	t.tempo = tempo
	t.gefangen = true
	return t


## Was am Korb geschah und wie es weitergeht.
class Treffer:
	var klang := ""
	var lautstaerke := 0.0
	var ort := Vector3.ZERO
	var tempo := Vector3.ZERO
	var gefangen := false
