# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
extends SceneTree
## Spielt eine Runde zu zweit mit simulierten Eingaben durch und öffnet alle Seiten.
## Aufruf: godot --headless --path . --script tests/test_ablauf.gd
##
## Eigenständig statt auf Pruefung aufgebaut, weil dieser Test mehrere Bilder braucht.

const HOECHSTDAUER := 60000
var _fehler := 0
var _spiel: Spiel


func _init() -> void:
	_laufe()


func _laufe() -> void:
	await process_frame
	Einstellungen.werte = Einstellungen.VORGABE.duplicate()
	Einstellungen.teilnehmer = [{name = "A", links = false}, {name = "B", links = true}]
	_spiel = load("res://spiel.tscn").instantiate()
	root.add_child(_spiel)
	while _spiel.zustand == Spiel.Zustand.LADEN:
		await process_frame
	# Nach dem Laden, sonst überschriebe die gespeicherte Datei die Testwerte
	Einstellungen.werte = Einstellungen.VORGABE.duplicate()
	Einstellungen.teilnehmer = [{name = "A", links = false}, {name = "B", links = true}]
	erwarte("Menü nach dem Laden", _spiel.zustand == Spiel.Zustand.MENUE)
	_pruefe_seiten()
	_spiel.set_process(false)
	_spiel.starte_runde()
	erwarte("Runde beginnt mit dem Überflug", _spiel.zustand == Spiel.Zustand.UEBERFLUG)
	_taste(KEY_SPACE)
	erwarte("Leertaste beendet den Überflug", _spiel.zustand == Spiel.Zustand.ZIELEN)
	_pruefe_zielen()
	_spiele_runde()
	erwarte("Runde wird zu Ende gespielt", _spiel.zustand == Spiel.Zustand.FERTIG)
	erwarte("Beide haben eingelocht", _spiel.runde.ist_beendet())
	_pruefe_ehre()
	print("FEHLER: ", _fehler)
	_spiel.queue_free()
	await process_frame
	quit(mini(_fehler, 1))


func erwarte(beschreibung: String, erfuellt: bool) -> void:
	print("ok     " if erfuellt else "FEHLER ", beschreibung)
	if not erfuellt:
		_fehler += 1


func _taste(taste: Key) -> void:
	var ereignis := InputEventKey.new()
	ereignis.keycode = taste
	ereignis.physical_keycode = taste
	ereignis.pressed = true
	_spiel._unhandled_input(ereignis)


func _maustaste(taste: MouseButton, gedrueckt: bool) -> void:
	var ereignis := InputEventMouseButton.new()
	ereignis.button_index = taste
	ereignis.pressed = gedrueckt
	_spiel._unhandled_input(ereignis)


func _mausweg(weg: Vector2) -> void:
	var ereignis := InputEventMouseMotion.new()
	ereignis.relative = weg
	_spiel._unhandled_input(ereignis)


func _pruefe_seiten() -> void:
	var o := _spiel.oberflaeche
	o.zeige_teilnehmer()
	erwarte("Teilnehmerseite öffnet sich", o.teilnehmer.visible)
	o.teilnehmer.verlasse()
	o.zeige_einstellungen()
	for i in Einstellungstexte.SEITEN.size():
		o.einstellungen.schlage_auf(i)
	erwarte("Alle Einstellungsseiten lassen sich öffnen", o.einstellungen.visible)
	o.einstellungen.schliesse()
	erwarte("Danach ist wieder das Menü zu sehen", not o.einstellungen.visible)


func _pruefe_zielen() -> void:
	var hand := _spiel.hand
	_taste(KEY_W)
	erwarte("W hebt die Nase", hand.nase == 1)
	_taste(KEY_S)
	_taste(KEY_F)
	erwarte("F wechselt zur Vorhand", hand.vorhand)
	_taste(KEY_F)
	_maustaste(MOUSE_BUTTON_WHEEL_DOWN, true)
	erwarte("Mausrad wechselt die Scheibe", hand.scheibe == Scheibe.MIDRANGE)
	_maustaste(MOUSE_BUTTON_LEFT, true)
	_mausweg(Vector2(60, 210))
	var flach := is_equal_approx(hand.kraft, .5) and hand.neigung == 0
	erwarte("Ziehen setzt die Kraft, leicht schräg bleibt flach", flach)
	_mausweg(Vector2(122, 0))
	erwarte("Seitliches Ziehen neigt die Scheibe", is_equal_approx(hand.neigung, 9))
	_maustaste(MOUSE_BUTTON_RIGHT, true)
	_maustaste(MOUSE_BUTTON_LEFT, false)
	var abgebrochen := _spiel.zustand == Spiel.Zustand.ZIELEN and hand.kraft == 0
	erwarte("Rechte Maustaste bricht ab", abgebrochen)
	_taste(KEY_ESCAPE)
	_spiel.pausiere()
	erwarte("Pause hält das Spiel an", paused)
	_spiel.setze_fort()
	erwarte("Weiter setzt das Spiel fort", not paused)


## Wirft abwechselnd. Beim ersten Wurf mit der Maus, danach legt der Test die Scheibe
## unter den Korb und trägt den Treffer ein, damit er nicht vom Zufall abhängt.
func _spiele_runde() -> void:
	for i in 2:
		var wer := _spiel.am_zug
		_maustaste(MOUSE_BUTTON_LEFT, true)
		_mausweg(Vector2(0, 300))
		_maustaste(MOUSE_BUTTON_LEFT, false)
		erwarte("%s wirft" % wer.name, _spiel.zustand == Spiel.Zustand.FLUG)
		_warte_bis_gewertet()
		erwarte("Der Wurf von %s zählt" % wer.name, wer.wuerfe == 1)
	while _spiel.zustand == Spiel.Zustand.ZIELEN:
		_spiel.wirf()
		_spiel.bahn.ende = Flugbahn.Ende.KORB
		_warte_bis_gewertet()


func _warte_bis_gewertet() -> void:
	for i in HOECHSTDAUER:
		if not _spiel.zustand in [Spiel.Zustand.FLUG, Spiel.Zustand.NACH_FLUG]:
			return
		_spiel._process(1 / 30.0)


## Der Sieger beginnt die nächste Runde.
func _pruefe_ehre() -> void:
	var sieger := _spiel.runde.rangliste()[0].spieler.name
	_spiel.starte_runde()
	erwarte("Der Sieger beginnt die nächste Runde", _spiel.am_zug.name == sieger)
