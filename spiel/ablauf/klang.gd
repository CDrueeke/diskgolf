# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Klang
extends Node3D
## Spielt Geräusche ab. Die Dateien in ton/ erzeugt werkzeuge/toene.py.

## Einzelne Geräusche, Namen wie in Flugbahn.Ereignis.klang.
const GERAEUSCHE := ["kette", "kette_leicht", "band", "boden", "holz", "laub", "platsch", "wurf"]
const TONSPUREN := ["Natur", "Wurf"]

var _geraeusche := {}
## Surren der fliegenden Scheibe.
var _surren := AudioStreamPlayer3D.new()


func _init() -> void:
	for bezeichnung in TONSPUREN:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bezeichnung)
	for bezeichnung in GERAEUSCHE:
		var spieler := AudioStreamPlayer3D.new()
		spieler.stream = load("res://ton/%s.wav" % bezeichnung)
		spieler.unit_size = 14
		spieler.max_db = 3
		spieler.bus = "Wurf"
		add_child(spieler)
		_geraeusche[bezeichnung] = spieler
	_surren.stream = _lade_schleife("surren")
	_surren.unit_size = 5
	_surren.bus = "Wurf"
	add_child(_surren)
	var natur := AudioStreamPlayer.new()
	natur.stream = _lade_schleife("natur")
	natur.volume_db = -9.5
	natur.bus = "Natur"
	natur.autoplay = true
	add_child(natur)


func beginne_flug(ort: Vector3) -> void:
	_geraeusche.wurf.global_position = ort
	_geraeusche.wurf.play()
	_surren.play()


## Surren passend zum Tempo der Scheibe in m/s.
func begleite_flug(ort: Vector3, tempo: float) -> void:
	_surren.global_position = ort
	_surren.pitch_scale = clampf(.5 + tempo / 26, .5, 1.6)
	_surren.volume_db = linear_to_db(clampf(tempo / 28, .001, 1)) - 6


func beende_flug() -> void:
	_surren.stop()


func spiele(ereignis: Flugbahn.Ereignis, ort: Vector3) -> void:
	var spieler: AudioStreamPlayer3D = _geraeusche[ereignis.klang]
	spieler.global_position = ort
	spieler.volume_db = linear_to_db(ereignis.staerke)
	# Leicht verstimmt, damit Wiederholungen nicht auffallen
	spieler.pitch_scale = randf_range(.95, 1.05)
	spieler.play()


static func _lade_schleife(bezeichnung: String) -> AudioStreamWAV:
	var ton: AudioStreamWAV = load("res://ton/%s.wav" % bezeichnung).duplicate()
	ton.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ton.loop_end = int(ton.get_length() * ton.mix_rate)
	return ton
