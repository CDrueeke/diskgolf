# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Pruefung
extends SceneTree
## Grundlage der Testprogramme. Ein Test erbt davon und überschreibt pruefe().
## Rückgabewert des Programms: 0 bei Erfolg, 1 bei Fehlern.

var _fehler := 0


func _init() -> void:
	pruefe()
	print("FEHLER: ", _fehler)
	quit(mini(_fehler, 1))


## Von jedem Test zu überschreiben.
func pruefe() -> void:
	pass


## Hält ein Ergebnis fest. zusatz: Messwerte für die Ausgabe.
func erwarte(beschreibung: String, erfuellt: bool, zusatz := "") -> void:
	print("ok     " if erfuellt else "FEHLER ", beschreibung, "  ", zusatz)
	if not erfuellt:
		_fehler += 1


func baue_welt() -> Welt:
	var welt := Welt.new()
	root.add_child(welt)
	welt.baue()
	return welt
