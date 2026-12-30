# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Einstellungstexte
extends RefCounted
## Aufbau des Einstellungsmenüs: Seiten mit Schlüssel, Bezeichnung und Erläuterung je Punkt.
## Jeder Schlüssel aus Einstellungen.VORGABE steht hier genau einmal, nur der Bahnrekord fehlt.

const SEITEN := [
	{
		name = "Grafik",
		punkte =
		[
			{
				schluessel = "groesse",
				name = "Auflösung",
				text =
				(
					"So groß wird das Bild ausgegeben: 1280 × 720, 1600 × 900, 1920 × "
					+ "1080, 2560 × 1440 oder 3840 × 2160. Mehr Bildpunkte zeigen feinere "
					+ "Blätter und Gräser, kosten aber am meisten Leistung."
				),
			},
			{
				schluessel = "skalierung",
				name = "Hochskalierung",
				text =
				(
					"Berechnet die Landschaft kleiner und vergrößert sie mit FSR 2. "
					+ "Qualität rechnet mit zwei Dritteln der Kantenlänge, Leistung mit "
					+ "der Hälfte. Der einfachste Weg zu mehr Bildern pro Sekunde, vor "
					+ "allem in 4K."
				),
			},
			{
				schluessel = "fenster",
				name = "Fenster",
				text =
				(
					"Vollbild nutzt den ganzen Bildschirm. Im Fenster bleibt die "
					+ "Auflösung gleich, das Bild wird passend verkleinert. F11 wechselt "
					+ "jederzeit."
				),
			},
			{
				schluessel = "bildrate",
				name = "Bildrate begrenzen",
				text =
				(
					"Höchstzahl der Bilder pro Sekunde. Eine Grenze hält Grafikkarte und "
					+ "Lüfter ruhig. Unabhängig davon wird das Bild mit dem Monitor "
					+ "abgeglichen."
				),
			},
			{
				schluessel = "stufe",
				name = "Detailgrad",
				text =
				(
					"Setzt alle folgenden Punkte auf einmal. Wer einen davon einzeln "
					+ "ändert, landet bei „Eigene“."
				),
			},
			{
				schluessel = "gras",
				name = "Grasdichte",
				text =
				(
					"Anteil der Grasbüschel: 25, 50, 75 oder 100 Prozent. Wirkt nur auf "
					+ "das Aussehen, nicht auf die Scheibe."
				),
			},
			{
				schluessel = "weite",
				name = "Sichtweite Details",
				text =
				(
					"Entfernung, bis zu der Gras, Unterholz und fein ausgearbeitete "
					+ "Bäume gezeichnet werden. Dahinter stehen vereinfachte Bäume."
				),
			},
			{
				schluessel = "schatten",
				name = "Schatten",
				text = "Schärfe und Reichweite der Sonnenschatten, von 70 bis 200 m.",
			},
			{
				schluessel = "licht",
				name = "Umgebungslicht",
				text =
				(
					"Dunkelt Ecken und Bodennähe natürlich ab. Voll rechnet zusätzlich "
					+ "farbiges Streulicht von Flächen in der Nähe mit."
				),
			},
			{
				schluessel = "spiegel",
				name = "Spiegelungen",
				text =
				(
					"Wald und Berge spiegeln sich im See. Ausgeschaltet spiegelt das "
					+ "Wasser nur den Himmel."
				),
			},
			{
				schluessel = "kanten",
				name = "Kantenglättung",
				text =
				(
					"Glättet Treppenstufen an Ästen und Gras. Bei eingeschalteter "
					+ "Hochskalierung übernimmt FSR 2 diese Aufgabe, dann ist der Punkt "
					+ "ohne Wirkung."
				),
			},
			{
				schluessel = "textur",
				name = "Texturschärfe",
				text = "Schärfe von Boden und Abschlag bei flachem Blick. Kostet kaum Leistung.",
			},
		],
	},
	{
		name = "Umgebung",
		punkte =
		[
			{
				schluessel = "windart",
				name = "Windvorgabe",
				text =
				(
					"Zufällig würfelt in jeder Runde einen Wind bis zur eingestellten "
					+ "Stärke. Fest nimmt genau diese Stärke. Gilt ab der nächsten Runde."
				),
			},
			{
				schluessel = "wind",
				name = "Windstärke",
				text =
				(
					"Höchste oder feste Windstärke. 3 m/s bewegt Blätter, ab 8 m/s wird "
					+ "ein Driver schwer zu kontrollieren. Gilt ab der nächsten Runde."
				),
			},
			{
				schluessel = "windher",
				name = "Windrichtung",
				text =
				(
					"Woher der Wind am Abschlag kommt. Wind von vorn lässt die Scheibe "
					+ "steigen und nach rechts drehen, Wind von hinten drückt sie nach "
					+ "unten. Gilt ab der nächsten Runde."
				),
			},
			{
				schluessel = "boeen",
				name = "Böen",
				text =
				(
					"So stark schwankt der Wind von Wurf zu Wurf. Die Anzeige zeigt "
					+ "immer den Wind, mit dem gerechnet wird."
				),
			},
			{
				schluessel = "pflanzen",
				name = "Bewegung der Pflanzen",
				text =
				(
					"Wie stark Äste, Gras und Wellen auf den Wind reagieren. Wirkt nur "
					+ "auf das Aussehen."
				),
			},
			{
				schluessel = "voegel",
				name = "Vögel",
				text =
				(
					"Wenige zeigt kreisende Greifvögel, Viele zusätzlich einen Schwarm "
					+ "über dem See."
				),
			},
			{
				schluessel = "flugzeuge",
				name = "Flugzeuge",
				text = "Wie oft ein Flugzeug mit Kondensstreifen über die Berge zieht.",
			},
			{
				schluessel = "helligkeit",
				name = "Helligkeit",
				text = "Belichtung der Landschaft. 100 Prozent entspricht einem sonnigen Tag.",
			},
			{
				schluessel = "dunst",
				name = "Dunst",
				text = "Trübung der Luft. Mehr Dunst lässt Berge und fernen Wald verblassen.",
			},
		],
	},
	{
		name = "Simulation",
		punkte =
		[
			{
				schluessel = "hilfe",
				name = "Flugvorschau",
				text =
				(
					"Ganz zeigt die berechnete Flugbahn beim Zielen, Halb nur ihren "
					+ "Anfang. Realistisch zeigt keine Linie, und jeder Wurf streut wie "
					+ "bei einer echten Hand."
				),
			},
			{
				schluessel = "streuung",
				name = "Streuung",
				text =
				(
					"Größe der zufälligen Abweichung bei Richtung, Höhe, Neigung und "
					+ "Tempo. Wirkt nur bei „Realistisch“. 0 Prozent wirft genau wie "
					+ "gezielt."
				),
			},
			{
				schluessel = "wurfkraft",
				name = "Wurfkraft",
				text =
				(
					"Abwurftempo bei vollem Zug. 100 Prozent sind beim Driver 103 km/h, "
					+ "ein geübter Freizeitwerfer. Anfänger liegen bei etwa 70 Prozent."
				),
			},
			{
				schluessel = "drehung",
				name = "Drehzahl",
				text =
				(
					"Wie schnell sich die Scheibe dreht. Viel Drehung hält sie stabil, "
					+ "wenig lässt sie stärker abkippen."
				),
			},
			{
				schluessel = "gewicht",
				name = "Scheibengewicht",
				text =
				(
					"Leichte Scheiben sind anfälliger für Wind und drehen stärker, "
					+ "schwere fliegen ruhiger. Im Wettkampf üblich sind 165 bis 175 g."
				),
			},
			{
				schluessel = "seehoehe",
				name = "Höhe über dem Meer",
				text =
				(
					"Oben ist die Luft dünner: weniger Auftrieb und weniger Widerstand, "
					+ "die Scheibe kippt früher nach links ab. Der Spiegelsee liegt auf "
					+ "1000 m."
				),
			},
			{
				schluessel = "waerme",
				name = "Lufttemperatur",
				text =
				"Kalte Luft ist dichter als warme. Sie bremst und trägt die Scheibe stärker.",
			},
			{
				schluessel = "kette",
				name = "Ketten im Korb",
				text =
				(
					"Wie sicher die Ketten halten. Streng wirft schnelle und außen "
					+ "treffende Scheiben eher wieder aus."
				),
			},
		],
	},
	{
		name = "Steuerung",
		punkte =
		[
			{
				schluessel = "maus",
				name = "Mausempfindlichkeit",
				text = "Tempo beim Zielen und beim Ziehen.",
			},
			{
				schluessel = "zugweg",
				name = "Weg bis volle Kraft",
				text =
				(
					"So weit muss die Maus zurückgezogen werden, bis 100 Prozent Kraft "
					+ "erreicht sind. Ein längerer Weg erlaubt feinere Dosierung."
				),
			},
			{
				schluessel = "kippen",
				name = "Empfindlichkeit Neigung",
				text =
				(
					"Wie stark seitliches Ziehen die Scheibe neigt. Leicht schräges "
					+ "Zurückziehen bleibt flach, danach bringen bei 100 Prozent je "
					+ "100 Punkte 9 Grad."
				),
			},
			{
				schluessel = "umkehr",
				name = "Zielen auf und ab",
				text = "Umgekehrt: Maus nach vorn senkt den Abwurf, Maus zurück hebt ihn.",
			},
			{
				schluessel = "sichtfeld",
				name = "Sichtfeld beim Zielen",
				text =
				(
					"Bildwinkel vom Abschlag und von der Bahn. Kleine Werte holen den "
					+ "Korb heran, große zeigen mehr Umgebung. Beim Putten ist das Bild 10 "
					+ "Grad enger."
				),
			},
			{
				schluessel = "abstand",
				name = "Kameraabstand im Flug",
				text = "So weit folgt die Kamera hinter der fliegenden Scheibe.",
			},
			{
				schluessel = "sicht",
				name = "Freie Sicht im Wald",
				text =
				(
					"Blendet Zweige dicht vor der Kamera und vor der Scheibe aus. Auf den "
					+ "Flug hat das keinen Einfluss: Laub und Stämme bremsen trotzdem."
				),
			},
			{
				schluessel = "fahrt",
				name = "Kameraflug zu Beginn",
				text =
				(
					"Zeigt vor dem ersten Wurf die Bahn vom Korb zum Abschlag. Die "
					+ "mittlere Maustaste startet ihn jederzeit."
				),
			},
		],
	},
	{
		name = "Anzeige und Ton",
		punkte =
		[
			{
				schluessel = "einheit",
				name = "Einheiten",
				text =
				"Entfernungen und Tempo in Metern und km/h oder in Fuß und Meilen pro Stunde.",
			},
			{
				schluessel = "marke",
				name = "Korbmarke",
				text = "Pfeil mit Entfernung über dem Korb.",
			},
			{
				schluessel = "windpfeil",
				name = "Windanzeige",
				text =
				(
					"Pfeil und Windstärke oben rechts. Ausgeschaltet muss der Wind an "
					+ "Gras und Bäumen abgelesen werden."
				),
			},
			{
				schluessel = "daten",
				name = "Wurfdaten",
				text =
				(
					"Nach jedem Wurf Abwurftempo, Drehzahl, Scheitelhöhe, Flugzeit und "
					+ "seitlicher Versatz."
				),
			},
			{
				schluessel = "laut",
				name = "Gesamtlautstärke",
				text = "Alle Töne zusammen.",
			},
			{
				schluessel = "laut_natur",
				name = "Natur",
				text = "Vogelstimmen, Wind und Wasser im Hintergrund.",
			},
			{
				schluessel = "laut_wurf",
				name = "Wurf und Aufprall",
				text = "Scheibe im Flug, Bäume, Boden und Ketten.",
			},
		],
	},
]
