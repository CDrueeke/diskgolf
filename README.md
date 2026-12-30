# Diskgolf

Eine Disc-Golf-Simulation für Windows, entwickelt mit [Godot 4.8](https://godotengine.org). Version 0.2 ist eine Vorabversion mit einer spielbaren Bahn (Spiegelsee, Bahn 4, Par 3, 97 m).

![Bergsee mit Spiegelung des Waldes](bilder/see.jpg)

![Abschlag mit mehreren Teilnehmern](bilder/abschlag.jpg)

Weitere Bilder in Full HD: [Wald](bilder/wald.jpg), [Korb](bilder/korb.jpg), [Zielen](bilder/zielen.jpg), [Flug](bilder/flug.jpg), [Einstellungen](bilder/einstellungen.jpg)

## Herunterladen

Die fertige Windows-Datei liegt unter [Releases](../../releases). ZIP entpacken und `Diskgolf.exe` starten. Die Datei ist nicht signiert, deshalb warnt Windows beim ersten Start. Nötig ist ein 64-Bit-Windows mit einer Grafikkarte, die Vulkan unterstützt.

## Was es kann

- **Flugmodell:** Die Scheibe wird als Kreisel im Luftstrom gerechnet, mit Auftrieb, Widerstand, Kippmoment, Drehzahl und Wind. Die Beiwerte sind auf übliche Wurfweiten abgestimmt, nicht gemessen.
- **Würfe:** Driver, Midrange und Putter, Rück- und Vorhand, Rechts- und Linkshänder, einstellbarer Nasenwinkel.
- **1 bis 8 Spieler** nacheinander an einem Rechner. Nach dem Abschlag wirft, wer am weitesten vom Korb liegt.
- **Landschaft** aus fotogescannten Materialien, mit Wind in Pflanzen und Wasser.
- **43 Einstellungen** mit Erläuterungen, darunter Auflösungen von HD bis 4K und vier Detailstufen.

## Steuerung

| Eingabe | Wirkung |
|---|---|
| Maus | Zielen |
| Linke Taste halten und zurückziehen | Kraft, seitlich die Neigung. Loslassen wirft |
| Rechte Taste | Abbrechen |
| Mausrad oder 1 bis 3 | Scheibe wählen |
| W und S | Nasenwinkel |
| F | Rückhand oder Vorhand |
| Mittlere Taste | Überflug |
| Leertaste halten | Vorspulen |
| Esc, F3, F11 | Pause, Bildrate, Fenster |

## Aus dem Quellcode starten

Godot 4.8 (Standardversion) installieren, `spiel/project.godot` öffnen und starten. Über die Kommandozeile:

```sh
cd spiel
godot --headless --path . --import                        # einmalig, bereitet die Texturen auf
godot --path .                                            # starten
godot --headless --path . --script tests/test.gd          # Tests
mkdir -p build
godot --headless --path . --export-release Windows build/Diskgolf.exe   # benötigt die Exportvorlagen 4.8
```

Aufbau und Dateien sind in [`spiel/README.md`](spiel/README.md) beschrieben.

## Bekannte Grenzen

- Eine Bahn, kein Spiel über das Netzwerk
- Entwickelt für Windows, andere Systeme sind nicht getestet

## Rechte

- Fotogescannte Materialien und Himmel: [Poly Haven](https://polyhaven.com), CC0. Einzelnachweise in [`spiel/QUELLEN.md`](spiel/QUELLEN.md)
- Schrift Barlow Condensed: SIL Open Font License, siehe [`spiel/schrift/OFL.txt`](spiel/schrift/OFL.txt)
- Für den übrigen Inhalt ist noch keine Lizenz festgelegt
