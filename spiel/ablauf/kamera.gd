# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Kamera
extends Camera3D
## Alle Kameraeinstellungen: Menü, Überflug, Zielen und Verfolgung im Flug.

const AUGENHOEHE := 1.62
## Beim Putten ist das Bild um so viele Grad enger.
const PUTT_ENGER := 10.0
## Dauer des Überflugs in Sekunden.
const UEBERFLUG_DAUER := 9.0
## Freie Sicht im Wald: Umkreis beim Zielen und im Flug, Breite der Schneise zur Scheibe.
const SICHT_ZIELEN := 4.5
const SICHT_FLUG := 2.0
const SICHT_BREITE := .8
## Unter diesem Tempo weicht die Kamera Stämmen aus, die die Scheibe verdecken, in m/s.
const AUSWEICHTEMPO := 6.0
## Abstand der Kamera zur Rinde.
const STAMMABSTAND := .35
const MENUE_ORT := Vector2(-.5, 5.6)

var _gelaende: Gelaende
## Abstand zur Scheibe während der Verfolgung.
var _versatz := Vector3.ZERO


func _init(gelaende: Gelaende) -> void:
	_gelaende = gelaende
	near = .05
	far = 5000


## Stellt ein, wo Laub der Sicht weicht. Ohne Angaben bleibt alles stehen.
func _halte_sicht_frei(radius := 0.0, scheibe := Vector3.ZERO, breite := 0.0) -> void:
	var an: bool = Einstellungen.werte.sicht == 1
	RenderingServer.global_shader_parameter_set("sicht_radius", radius if an else 0.0)
	RenderingServer.global_shader_parameter_set("sicht_ziel", scheibe)
	RenderingServer.global_shader_parameter_set("sicht_breite", breite if an else 0.0)


## Ruhiger Blick vom Abschlag, der langsam hin und her schwenkt.
func zeige_menue(zeit: float) -> void:
	_halte_sicht_frei()
	fov = 54
	position = _gelaende.bodenpunkt(MENUE_ORT.x, MENUE_ORT.y) + Vector3.UP * 2.1
	rotation = Vector3(-.09, sin(zeit * .05) * .12 + .03, 0)


## Fliegt vom Korb zum Abschlag. Liefert true, wenn der Flug zu Ende ist.
func zeige_ueberflug(zeit: float) -> bool:
	_halte_sicht_frei()
	var t := clampf(zeit / UEBERFLUG_DAUER, 0, 1)
	var s := t * t * (3 - 2 * t)
	var z := lerpf(-112, 8, s)
	var x := _gelaende.bahnmitte(z)
	fov = 55
	position = Vector3(x - 3, lerpf(9, 15, sin(s * PI)) + _gelaende.boden(x, z), z)
	# Erst am Korb vorbei zum See, dann die Bahn hinauf
	var ziel := Vector3(12, 0, -96).lerp(Vector3(-4, 1, -45), smoothstep(.0, .5, s))
	if z < -90:
		ziel = Vector3(12, 1, -90).lerp(Vector3(-6, 1, -60), smoothstep(-112, -90, z))
	look_at(ziel)
	return t >= 1


## Blick des Spielers über die Hand hinweg.
func ziele(lage: Vector3, hand: Wurfhand, putt: bool, dt: float) -> void:
	var sichtfeld: float = Einstellungen.werte.sichtfeld - (PUTT_ENGER if putt else 0.0)
	fov = lerpf(fov, sichtfeld, 1 - exp(-dt * 6))
	position = _gelaende.neben_stamm(lage + Vector3.UP * AUGENHOEHE, STAMMABSTAND)
	_halte_sicht_frei(SICHT_ZIELEN)
	rotation = Vector3(clampf(hand.hoehe * .45 - .10, -.5, .4), -hand.richtung, 0)


func beginne_verfolgung(scheibe: Vector3) -> void:
	_versatz = position - scheibe


## Folgt der Scheibe weich und bleibt dabei über dem Boden. dt: Zeit mal Vorspulfaktor.
func folge(scheibe: Vector3, tempo: Vector3, dt: float) -> void:
	var vor := Vector3(tempo.x, 0, tempo.z)
	if vor.length() <= 1.5:
		vor = -Vector3(global_basis.z.x, 0, global_basis.z.z)
	vor = vor.normalized()
	var naeherung := 1 - exp(-dt * 3.5)
	var abstand: float = Einstellungen.werte.abstand
	var platz := (-vor * .967 + Vector3.UP * .256) * abstand
	if tempo.length() < AUSWEICHTEMPO:
		platz = _weiche_staemmen_aus(scheibe, platz)
	_versatz = _versatz.lerp(platz, naeherung)
	position = scheibe + _versatz
	position.y = maxf(position.y, _gelaende.boden(position.x, position.z) + .35)
	_halte_sicht_frei(SICHT_FLUG, scheibe, SICHT_BREITE)
	fov = lerpf(fov, 50, naeherung)
	var blick := Quaternion(Basis.looking_at(scheibe + vor * 2.0 - position))
	quaternion = quaternion.slerp(blick, 1 - exp(-dt * 9))


## Dreht den Platz der Kamera um die Scheibe, bis kein Stamm mehr dazwischen steht.
func _weiche_staemmen_aus(scheibe: Vector3, platz: Vector3) -> Vector3:
	for grad in [0, 25, -25, 50, -50, 80, -80, 115, -115, 150, -150]:
		var versuch := platz.rotated(Vector3.UP, deg_to_rad(grad))
		if not _gelaende.ist_stamm_zwischen(scheibe, scheibe + versuch, STAMMABSTAND):
			return versuch
	return platz


## Bildpunkt eines Orts, (-1, -1) wenn er hinter der Kamera liegt.
func bildpunkt(ort: Vector3) -> Vector2:
	if is_position_behind(ort):
		return Vector2(-1, -1)
	return unproject_position(ort)
