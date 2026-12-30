# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Gelaende
extends RefCounted
## Form der Landschaft und alles, was die Flugberechnung über sie wissen muss.
##
## Die Klasse kennt keine Grafik. Sie liefert Bodenhöhen, Wasserflächen, Bäume und den
## Standort des Korbs. Koordinaten in Metern: x nach rechts, y nach oben, der Korb liegt
## vom Abschlag aus in Richtung -z. Der Abschlag steht im Ursprung.

## Wasserspiegel des Sees.
const WASSERSPIEGEL := -1.35
## Grundriss des begehbaren Geländes.
const X_MIN := -300.0
const X_MAX := 300.0
const Z_MIN := -320.0
const Z_MAX := 200.0
## Anzahl der Rasterfelder je Richtung und ihre Kantenlängen.
const FELDER := 420
const FELD_X := (X_MAX - X_MIN) / FELDER
const FELD_Z := (Z_MAX - Z_MIN) / FELDER
## Standort des Korbs im Grundriss (x, z).
const KORB := Vector2(12, -96)
## Kantenlänge der Zellen, in denen die Bäume für die Kollisionsprüfung abgelegt sind.
const BAUMZELLE := 8.0

## Rauschen, aus dem Hügel, Ränder und Bewuchs entstehen.
var rauschen := FastNoiseLite.new()
## Höhen an den Rasterpunkten, zeilenweise nach z geordnet.
var hoehen := PackedFloat32Array()
## Fußpunkt des Korbs.
var korb := Vector3.ZERO
## Bäume je Zelle: Vector2i -> Array[Baum].
var baeume := {}


func _init() -> void:
	rauschen.seed = 11
	rauschen.frequency = .012
	rauschen.fractal_octaves = 4


## Berechnet das Höhenraster und stellt den Korb auf den Boden.
func berechne() -> void:
	hoehen.clear()
	for j in FELDER + 1:
		for i in FELDER + 1:
			hoehen.append(hoehe_ungerastert(X_MIN + i * FELD_X, Z_MIN + j * FELD_Z))
	korb = Vector3(KORB.x, boden(KORB.x, KORB.y), KORB.y)


## Kopie mit gleichem Boden, aber ohne Bäume, für Vergleichswürfe in den Tests.
func ohne_baeume() -> Gelaende:
	var kopie := Gelaende.new()
	kopie.hoehen = hoehen
	kopie.korb = korb
	return kopie


## Seitliche Lage der Bahnmitte (x) an der Stelle z.
func bahnmitte(z: float) -> float:
	var t := clampf(-z / 96.0, -.3, 1.4)
	return -7.0 * sin(clampf(t, 0, 1) * PI) + 12.0 * t * t * (1.0 if t > 0 else 0.0)


## Abstand von der Bahnmitte.
func abseits(x: float, z: float) -> float:
	return absf(x - bahnmitte(z))


## Anteil gemähter Fläche: 1 auf der Bahn, 0 im hohen Gras.
func gemaeht(x: float, z: float) -> float:
	var breite := 11.0 + rauschen.get_noise_2d(x * 3, z * 3) * 3.0
	var quer := 1.0 - smoothstep(breite - 1.0, breite + 1.0, abseits(x, z))
	return quer * (1.0 - smoothstep(100, 112, -z)) * (1.0 - smoothstep(8, 14, z))


## Lage zum See: unter 1 im Becken, um 1 am Ufer, darüber an Land.
func seenaehe(x: float, z: float) -> float:
	var p := Vector2((x + 44) / 27.0, (z + 72) / 43.0)
	return p.length() + rauschen.get_noise_2d(x * 1.5, z * 1.5) * .22


## Bodenhöhe, passend zum sichtbaren Dreiecksnetz.
func boden(x: float, z: float) -> float:
	var u := clampf((x - X_MIN) / FELD_X, 0, FELDER - 1.001)
	var v := clampf((z - Z_MIN) / FELD_Z, 0, FELDER - 1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var zeile := FELDER + 1
	var a := hoehen[j * zeile + i]
	var b := hoehen[j * zeile + i + 1]
	var c := hoehen[(j + 1) * zeile + i]
	var d := hoehen[(j + 1) * zeile + i + 1]
	if u + v <= 1.0:
		return a + (b - a) * u + (c - a) * v
	return d + (c - d) * (1.0 - u) + (b - d) * (1.0 - v)


## Höhe eines Rasterpunkts, ohne Zwischenwerte.
func rasterhoehe(x: float, z: float) -> float:
	var i := roundi((x - X_MIN) / FELD_X)
	var j := roundi((z - Z_MIN) / FELD_Z)
	return hoehen[j * (FELDER + 1) + i]


## Punkt auf dem Boden.
func bodenpunkt(x: float, z: float) -> Vector3:
	return Vector3(x, boden(x, z), z)


## Senkrechte auf dem Boden.
func bodennormale(x: float, z: float) -> Vector3:
	var quer := boden(x - .6, z) - boden(x + .6, z)
	var laengs := boden(x, z - .6) - boden(x, z + .6)
	return Vector3(quer, 1.2, laengs).normalized()


## Liegt der Punkt im See?
func ist_wasser(x: float, z: float) -> bool:
	return boden(x, z) < WASSERSPIEGEL and absf(x + 50) < 45 and absf(z + 72) < 60


func fuege_baum_hinzu(baum: Baum) -> void:
	baeume.get_or_add(baumzelle(baum.x, baum.z), []).append(baum)


func baumzelle(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / BAUMZELLE), floori(z / BAUMZELLE))


## Bäume der eigenen und der acht angrenzenden Zellen.
func baeume_bei(ort: Vector3) -> Array:
	var mitte := baumzelle(ort.x, ort.z)
	var gefunden := []
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			gefunden.append_array(baeume.get(mitte + Vector2i(dx, dz), []))
	return gefunden


## Schiebt einen Ort, der in einem Stamm oder zu dicht davor liegt, zur Seite.
func neben_stamm(ort: Vector3, luft: float) -> Vector3:
	for baum: Baum in baeume_bei(ort):
		var weg := Vector2(ort.x - baum.x, ort.z - baum.z)
		var abstand := baum.stammradius + luft
		if weg.length() < abstand:
			weg = (weg.normalized() if weg.length() > .001 else Vector2.DOWN) * abstand
			return Vector3(baum.x + weg.x, ort.y, baum.z + weg.y)
	return ort


## Steht zwischen zwei nahen Orten ein Stamm? luft: Mindestabstand des zweiten Orts zur Rinde.
func ist_stamm_zwischen(von: Vector3, nach: Vector3, luft: float) -> bool:
	var a := Vector2(von.x, von.z)
	var b := Vector2(nach.x, nach.z)
	for baum: Baum in baeume_bei(von) + baeume_bei(nach):
		var stamm := Vector2(baum.x, baum.z)
		if stamm.distance_to(b) < baum.stammradius + luft:
			return true
		var naechster := Geometry2D.get_closest_point_to_segment(stamm, a, b)
		if stamm.distance_to(naechster) < baum.stammradius:
			return true
	return false


## Geländeform vor der Rasterung. Die Schritte bauen aufeinander auf, ihre Reihenfolge zählt.
func hoehe_ungerastert(x: float, z: float) -> float:
	# Hügel, die nach außen zu Bergflanken ansteigen
	var h := (
		rauschen.get_noise_2d(x * .55, z * .55) * 4.2
		+ rauschen.get_noise_2d(x * 2.5 + 90, z * 2.5) * .7
		+ .2
	)
	h += (
		smoothstep(45, 190, x) * 26.0
		+ smoothstep(120, 260, -z) * 24.0
		+ smoothstep(60, 200, z) * 12.0
	)
	h += smoothstep(80, 220, -x) * 22.0
	# Die Bahn fällt vom Abschlag zum Korb ab
	var bahn := 1.0 - smoothstep(12, 34, abseits(x, z))
	var gefaelle := lerpf(6.5, .45, smoothstep(2, 58, -z))
	var laengs := (1.0 - smoothstep(108, 140, -z)) * (1.0 - smoothstep(12, 40, z))
	h = lerpf(h, gefaelle + h * .12, bahn * laengs)
	# Flaches Ufer rund um den See
	var see := seenaehe(x, z)
	var ufer := minf(h, lerpf(4.0, -.5, smoothstep(12, 42, -z)))
	h = lerpf(h, ufer, 1.0 - smoothstep(1.1, 1.7, see))
	# Ebene Flächen für Abschlag und Korb
	var abschlag := 1.0 - smoothstep(3.5, 13, Vector2(x, z).length())
	h = lerpf(h, 6.5, abschlag)
	h = lerpf(h, .45, 1.0 - smoothstep(3, 14, Vector2(x, z).distance_to(KORB)))
	# Senken abflachen, danach das Seebecken ausheben
	h = maxf(h, lerpf(-.6, h, .35))
	h = lerpf(-3.4, h, smoothstep(.62, 1.22, see))
	# Kleine Unebenheiten, auf der gemähten Bahn schwächer
	h += (
		rauschen.get_noise_2d(x * 14, z * 14) * .12 * (1.0 - abschlag) * (1.0 - gemaeht(x, z) * .7)
	)
	return h
