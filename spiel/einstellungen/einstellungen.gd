# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Einstellungen
extends RefCounted
## Alle Einstellungen: Werte, Grenzen, Vorgaben, Laden und Speichern.
##
## Die Werte liegen in einem Dictionary, dessen Schlüssel auch in der gespeicherten Datei
## stehen. Wer einen Schlüssel umbenennt, macht vorhandene Dateien ungültig.
## Bezeichnungen und Erläuterungen stehen in Einstellungstexte, die Wirkung auf Fenster,
## Grafik und Ton in Einstellungswirkung.

## Bedeutung der Auswahlpunkte, auf die der Spielablauf reagiert.
enum Flugvorschau { GANZ, HALB, REALISTISCH }
enum Windvorgabe { ZUFAELLIG, FEST }
enum Einheit { METRISCH, ANGLOAMERIKANISCH }

const DATEI := "user://einstellungen.json"
## Längster Name eines Teilnehmers.
const NAMENSLAENGE := 14
## Ausgabegrößen zum Punkt "groesse".
const AUFLOESUNGEN := [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
	Vector2i(3840, 2160),
]
## Teiler der Kantenlänge zum Punkt "skalierung".
const HOCHSKALIERUNG := [1.0, 1.5, 2.0]
## Auswahlpunkte mit ihren Bezeichnungen. Gespeichert wird die Stelle in der Liste.
const WAHL := {
	groesse = ["HD", "HD+", "Full HD", "WQHD", "4K"],
	skalierung = ["Aus", "Qualität", "Leistung"],
	fenster = ["Vollbild", "Fenster"],
	bildrate = ["60", "120", "Aus"],
	stufe = ["Niedrig", "Mittel", "Hoch", "Ultra", "Eigene"],
	gras = ["Wenig", "Mittel", "Viel", "Voll"],
	weite = ["Kurz", "Mittel", "Weit", "Sehr weit"],
	schatten = ["Niedrig", "Mittel", "Hoch", "Ultra"],
	licht = ["Aus", "Einfach", "Voll"],
	spiegel = ["Aus", "An"],
	kanten = ["Aus", "2×", "4×", "8×"],
	textur = ["2×", "4×", "8×", "16×"],
	hilfe = ["Ganz", "Halb", "Realistisch"],
	windart = ["Zufällig", "Fest"],
	windher = ["Zufall", "Vorn", "Hinten", "Links", "Rechts"],
	voegel = ["Keine", "Wenige", "Viele"],
	flugzeuge = ["Keine", "Selten", "Häufig"],
	kette = ["Streng", "Normal", "Nachsichtig"],
	umkehr = ["Normal", "Umgekehrt"],
	einheit = ["Meter, km/h", "Fuß, mph"],
	marke = ["Aus", "An"],
	windpfeil = ["Aus", "An"],
	daten = ["Aus", "An"],
	fahrt = ["Aus", "An"],
	sicht = ["Aus", "An"],
}
## Regler: Bereich, Schrittweite und Anzeige. Angezeigt wird Wert mal faktor.
const REGLER := {
	wind = {von = 0.0, bis = 12.0, schritt = .5, anzeige = "%s m/s", faktor = 1, stellen = 1},
	boeen = {von = 0.0, bis = .6, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	pflanzen = {von = 0.0, bis = 2.0, schritt = .1, anzeige = "%s %%", faktor = 100, stellen = 0},
	helligkeit = {von = .6, bis = 1.5, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	dunst = {von = 0.0, bis = 4.0, schritt = .1, anzeige = "%s %%", faktor = 100, stellen = 0},
	seehoehe = {von = 0.0, bis = 3000.0, schritt = 50.0, anzeige = "%s m", faktor = 1, stellen = 0},
	waerme = {von = -10.0, bis = 40.0, schritt = 1.0, anzeige = "%s °C", faktor = 1, stellen = 0},
	gewicht = {von = 140.0, bis = 180.0, schritt = 1.0, anzeige = "%s g", faktor = 1, stellen = 0},
	wurfkraft = {von = .6, bis = 1.2, schritt = .01, anzeige = "%s %%", faktor = 100, stellen = 0},
	drehung = {von = .5, bis = 1.5, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	streuung = {von = 0.0, bis = 2.0, schritt = .1, anzeige = "%s %%", faktor = 100, stellen = 0},
	maus = {von = .2, bis = 3.0, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	zugweg =
	{von = 200.0, bis = 900.0, schritt = 10.0, anzeige = "%s Punkte", faktor = 1, stellen = 0},
	kippen = {von = .3, bis = 2.5, schritt = .1, anzeige = "%s %%", faktor = 100, stellen = 0},
	sichtfeld = {von = 40.0, bis = 75.0, schritt = 1.0, anzeige = "%s°", faktor = 1, stellen = 0},
	abstand = {von = 2.0, bis = 9.0, schritt = .1, anzeige = "%s m", faktor = 1, stellen = 1},
	laut = {von = 0.0, bis = 1.0, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	laut_natur =
	{von = 0.0, bis = 1.0, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
	laut_wurf = {von = 0.0, bis = 1.0, schritt = .05, anzeige = "%s %%", faktor = 100, stellen = 0},
}
## Was die Detailstufen Niedrig bis Ultra im Einzelnen setzen.
const STUFEN := [
	{gras = 0, weite = 0, schatten = 0, licht = 0, spiegel = 0, kanten = 0, textur = 1},
	{gras = 1, weite = 1, schatten = 1, licht = 1, spiegel = 0, kanten = 1, textur = 2},
	{gras = 2, weite = 2, schatten = 2, licht = 2, spiegel = 1, kanten = 2, textur = 3},
	{gras = 3, weite = 3, schatten = 3, licht = 2, spiegel = 1, kanten = 3, textur = 3},
]
const VORGABE := {
	groesse = 2,
	skalierung = 0,
	fenster = 0,
	bildrate = 0,
	stufe = 2,
	gras = 2,
	weite = 2,
	schatten = 2,
	licht = 2,
	spiegel = 1,
	kanten = 2,
	textur = 3,
	windart = 0,
	wind = 5.0,
	windher = 0,
	boeen = .25,
	pflanzen = 1.0,
	voegel = 2,
	flugzeuge = 1,
	helligkeit = 1.0,
	dunst = 1.0,
	hilfe = 2,
	streuung = 1.0,
	wurfkraft = 1.0,
	drehung = 1.0,
	gewicht = 175.0,
	seehoehe = 1000.0,
	waerme = 15.0,
	kette = 1,
	maus = 1.0,
	zugweg = 420.0,
	kippen = 1.0,
	umkehr = 0,
	sichtfeld = 52.0,
	abstand = 3.5,
	sicht = 1,
	fahrt = 1,
	einheit = 0,
	marke = 1,
	windpfeil = 1,
	daten = 1,
	laut = .8,
	laut_natur = .6,
	laut_wurf = 1.0,
	bestwert = 0,
}
## Punkte, die den Flug beeinflussen. Weicht einer ab, zählt kein Bahnrekord.
const WERTUNGSRELEVANT := [
	"streuung", "wurfkraft", "drehung", "gewicht", "seehoehe", "waerme", "kette"
]

static var werte := VORGABE.duplicate()
## Teilnehmer der nächsten Runde: Name und ob mit links geworfen wird.
static var teilnehmer := [{name = "Spieler 1", links = false}]


## Ein Bahnrekord zählt nur, wenn Scheibe, Wurf und Korb den Vorgaben entsprechen.
static func ist_wertbar() -> bool:
	return WERTUNGSRELEVANT.all(func(k: String) -> bool: return werte[k] == VORGABE[k])


## Setzt eine Seite des Menüs auf die Vorgaben zurück.
static func setze_seite_zurueck(seite: int) -> void:
	for punkt in Einstellungstexte.SEITEN[seite].punkte:
		werte[punkt.schluessel] = VORGABE[punkt.schluessel]


## Wert eines Reglers als Text mit Einheit.
static func anzeige(schluessel: String, wert: float) -> String:
	var regler: Dictionary = REGLER[schluessel]
	return regler.anzeige % Anzeigetext.zahl(wert * regler.faktor, regler.stellen)


## Vorgabe eines Punkts als Text.
static func vorgabe_anzeige(schluessel: String) -> String:
	if WAHL.has(schluessel):
		return WAHL[schluessel][VORGABE[schluessel]]
	return anzeige(schluessel, VORGABE[schluessel])


## Setzt einen Auswahlpunkt. Eine Detailstufe zieht ihre Einzelwerte mit, ein Einzelwert
## sucht die passende Stufe oder landet bei "Eigene".
static func waehle(schluessel: String, stelle: int) -> void:
	werte[schluessel] = stelle
	if schluessel == "stufe":
		if stelle < STUFEN.size():
			werte.merge(STUFEN[stelle], true)
	elif STUFEN[0].has(schluessel):
		werte.stufe = _passende_stufe()


## Größe, in der die 3D-Szene berechnet wird, vor dem Hochskalieren.
static func rechengroesse() -> Vector2i:
	return Vector2i(Vector2(AUFLOESUNGEN[werte.groesse]) / HOCHSKALIERUNG[werte.skalierung])


static func lade() -> void:
	if FileAccess.file_exists(DATEI):
		uebernimm(JSON.parse_string(FileAccess.get_file_as_string(DATEI)))


static func sichere() -> void:
	var datei := FileAccess.open(DATEI, FileAccess.WRITE)
	if datei:
		datei.store_string(JSON.stringify(werte.merged({spieler = teilnehmer})))


## Übernimmt gelesene Daten. Fehlendes bleibt, Unsinniges wird übergangen oder begrenzt.
static func uebernimm(daten: Variant) -> void:
	if not daten is Dictionary:
		return
	for k in werte:
		if daten.has(k) and (daten[k] is float or daten[k] is int):
			werte[k] = float(daten[k]) if werte[k] is float else int(daten[k])
	# Datei aus Version 0.1: nur Full HD und 4K, und "hilfe" hatte eine andere Bedeutung
	if not daten.has("groesse") and daten.get("aufloesung") is float:
		werte.groesse = 4 if daten.aufloesung >= 1 else 2
		werte.hilfe = Flugvorschau.REALISTISCH
	for k in WAHL:
		werte[k] = clampi(werte[k], 0, WAHL[k].size() - 1)
	for k in REGLER:
		werte[k] = clampf(werte[k], REGLER[k].von, REGLER[k].bis)
	werte.bestwert = maxi(werte.bestwert, 0)
	if daten.get("spieler") is Array:
		_uebernimm_teilnehmer(daten.spieler)


## Ersetzt leere und doppelte Namen durch "Spieler 1", "Spieler 2" und so weiter.
static func vergib_namen() -> void:
	var vergeben := []
	for i in teilnehmer.size():
		var name: String = teilnehmer[i].name
		var nummer := i + 1
		while name == "" or name in vergeben:
			name = "Spieler %d" % nummer
			nummer += 1
		teilnehmer[i].name = name
		vergeben.append(name)


static func _uebernimm_teilnehmer(liste: Array) -> void:
	var neu := []
	for eintrag in liste:
		if eintrag is Dictionary and neu.size() < Runde.HOECHSTZAHL:
			var name := str(eintrag.get("name", "")).strip_edges().left(NAMENSLAENGE)
			var links: bool = eintrag.get("links") is bool and eintrag.links
			neu.append({name = name, links = links})
	if neu.size() > 0:
		teilnehmer = neu
	vergib_namen()


## Detailstufe, deren Einzelwerte alle gesetzt sind, sonst "Eigene".
static func _passende_stufe() -> int:
	for i in STUFEN.size():
		if STUFEN[i].keys().all(func(k: String) -> bool: return werte[k] == STUFEN[i][k]):
			return i
	return STUFEN.size()
