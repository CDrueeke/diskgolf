# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Wurfhand
extends RefCounted
## Was der Spieler beim Zielen mit Maus und Tasten einstellt.

## Umrechnung von Mausweg in Winkel: Zielen im Bogenmaß, Neigung in Grad je Punkt.
const ZIELTEMPO := .0011
const KIPPTEMPO := .09
## Kleinster und größter Abwurfwinkel im Bogenmaß.
const HOEHE_MIN := -.25
const HOEHE_MAX := .75
## Vorgabe für den Abwurfwinkel beim Wurf und beim Putt.
const HOEHE_WURF := .13
const HOEHE_PUTT := .21
## Größte Neigung in Grad.
const NEIGUNG_MAX := 35.0
## Seitlicher Mausweg, der noch nichts neigt: fester Teil und Anteil am Weg nach hinten.
## Niemand zieht die Maus ganz gerade zurück, die Scheibe soll dabei flach bleiben.
const RUHEZONE := 40.0
const RUHEZONE_ANTEIL := .2
## Bereich des Nasenwinkels in Grad.
const NASE_MIN := -6.0
const NASE_MAX := 8.0
## Weniger Kraft gilt als Abbruch.
const KRAFT_MIN := .06

## Richtung im Grundriss und Abwurfwinkel, beide im Bogenmaß.
var richtung := 0.0
var hoehe := HOEHE_WURF
## 0 bis 1.
var kraft := 0.0
## Neigung (rechts positiv) und Nasenwinkel in Grad.
var neigung := 0.0
var nase := 0.0
var vorhand := false
var linkshaender := false
## Stelle in Scheibe.ALLE.
var scheibe := Scheibe.DRIVER
## Wird die Scheibe gerade zurückgezogen?
var zieht := false
## Mausweg seit Beginn des Ziehens.
var _zug := Vector2.ZERO


## Richtet die Hand vor einem Wurf auf den Korb aus.
func ziele_auf(korb: Vector3, lage: Vector3, putt: bool) -> void:
	lass_los()
	richtung = atan2(korb.x - lage.x, lage.z - korb.z)
	hoehe = HOEHE_PUTT if putt else HOEHE_WURF
	if putt:
		scheibe = Scheibe.PUTTER


func beginne_zug() -> void:
	lass_los()
	zieht = true
	_zug = Vector2.ZERO


## Beendet das Ziehen und nimmt Kraft und Neigung zurück.
func lass_los() -> void:
	zieht = false
	kraft = 0
	neigung = 0


## Beendet das Ziehen. Liefert true, wenn genug Kraft für einen Wurf da ist.
func schliesse_zug_ab() -> bool:
	if zieht and kraft > KRAFT_MIN:
		zieht = false
		return true
	lass_los()
	return false


func bewege_maus(weg: Vector2) -> void:
	var w := Einstellungen.werte
	if zieht:
		_zug += weg * w.maus
		kraft = clampf(_zug.y / w.zugweg, 0, 1)
		var ruhezone := RUHEZONE + RUHEZONE_ANTEIL * absf(_zug.y)
		var seitlich := signf(_zug.x) * maxf(0, absf(_zug.x) - ruhezone)
		neigung = clampf(seitlich * KIPPTEMPO * w.kippen, -NEIGUNG_MAX, NEIGUNG_MAX)
		return
	richtung += weg.x * ZIELTEMPO * w.maus
	var auf_und_ab: float = weg.y * ZIELTEMPO * w.maus * (-1 if w.umkehr == 1 else 1)
	hoehe = clampf(hoehe - auf_und_ab, HOEHE_MIN, HOEHE_MAX)


func wechsle_scheibe(schritte: int) -> void:
	scheibe = posmod(scheibe + schritte, Scheibe.ALLE.size())


func kippe_nase(grad: float) -> void:
	nase = clampf(nase + grad, NASE_MIN, NASE_MAX)


## -1 im Uhrzeigersinn: Rückhand mit rechts oder Vorhand mit links.
func drehsinn() -> float:
	if linkshaender != vorhand:
		return Wurf.GEGEN_UHRZEIGERSINN
	return Wurf.IM_UHRZEIGERSINN


## Der Wurf, der bei dieser Haltung entsteht.
func wurf(lage: Vector3, wind: Vector3, putt: bool, p_kraft: float) -> Wurf:
	var w := Wurf.neu(
		Wurf.abwurfort(lage, richtung, linkshaender),
		scheibe,
		Flug.abwurftempo(scheibe, p_kraft, putt),
		richtung,
		hoehe,
		deg_to_rad(neigung),
		wind
	)
	w.nase = deg_to_rad(nase)
	w.drehsinn = drehsinn()
	return w


## Die Hand ist nie ganz ruhig: weicht zufällig ab, bei viel Kraft stärker.
## Der Abwurfort bleibt unverändert. staerke: 1 entspricht der Vorgabe.
func verwackle(w: Wurf, staerke: float) -> void:
	w.richtung += randfn(0, .008 + .018 * kraft) * staerke
	w.neigung += randfn(0, .03) * staerke
	w.hoehe += randfn(0, .005 + .010 * kraft) * staerke
	w.nase += randfn(0, .012) * staerke
	w.tempo *= 1 + randfn(0, .015) * staerke


## Alles, wovon die Flugvorschau abhängt.
func haltung() -> Array:
	return [richtung, hoehe, kraft, neigung, scheibe, nase, vorhand]
