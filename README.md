# Diskgolf

Eine Disc-Golf-Simulation für Windows, entwickelt mit [Godot 4.8](https://godotengine.org). Spielbar ist bisher eine Bahn: Spiegelsee, Bahn 4, Par 3, 97 m.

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
- **44 Einstellungen** mit Erläuterungen, darunter Auflösungen von HD bis 4K und vier Detailstufen.

## Steuerung

| Eingabe | Wirkung |
|---|---|
| Maus | Zielen, nach oben und unten den Abwurfwinkel |
| Linke Taste halten und zurückziehen | Kraft, deutlich seitlich die Neigung. Loslassen wirft |
| Rechte Taste | Abbrechen |
| Mausrad oder 1 bis 3 | Scheibe wählen |
| W und S | Nasenwinkel |
| F | Rückhand oder Vorhand |
| Mittlere Taste | Überflug |
| Leertaste halten | Vorspulen |
| Esc, F3, F11 | Pause, Bildrate, Fenster |

Ein flacher Wurf eines Rechtshänders mit der Rückhand zieht am Ende nach links. Das ist der normale Fade einer Scheibe und hat nichts mit dem Wind zu tun. Je schwächer der Wurf, desto früher setzt er ein. Wie viel der Wind beigetragen hat, steht nach der Landung bei den Wurfdaten.

## Aus dem Quellcode starten

Godot 4.8 (Standardversion) installieren, `spiel/project.godot` öffnen und starten. Über die Kommandozeile:

```sh
cd spiel
godot --headless --path . --import      # einmalig, bereitet die Texturen auf
godot --path .                          # starten
mkdir -p build
godot --headless --path . --export-release Windows build/Diskgolf.exe   # benötigt die Exportvorlagen 4.8
```

## Dokumentation

- [Aufbau des Quellcodes](docs/ARCHITEKTUR.md)
- [Flugmodell](docs/FLUGMODELL.md)
- [Mitarbeiten: Tests, Stil, Werkzeuge](CONTRIBUTING.md)
- [Quellen der Materialien](spiel/QUELLEN.md)

## Bekannte Grenzen

- Eine Bahn, kein Spiel über das Netzwerk
- Entwickelt für Windows, andere Systeme sind nicht getestet

## Lizenz

Copyright (C) 2026 CDrueeke

Diskgolf ist freie Software: Sie können es unter den Bedingungen der GNU General Public License, wie von der Free Software Foundation veröffentlicht, weitergeben und verändern, entweder gemäß Version 3 der Lizenz oder (nach Ihrer Wahl) jeder späteren Version. Die Veröffentlichung erfolgt in der Hoffnung, dass sie nützlich ist, aber **ohne jede Gewährleistung**. Der vollständige Text steht in [`LICENSE`](LICENSE).

Einige Bestandteile stehen unter eigenen Lizenzen:

| Bestandteil | Lizenz |
|---|---|
| Vorlagen der Texturen, Modelle und des Himmels von [Poly Haven](https://polyhaven.com) | CC0, Einzelnachweise in [`spiel/QUELLEN.md`](spiel/QUELLEN.md) |
| Schrift Barlow Condensed | SIL Open Font License 1.1, siehe [`spiel/schrift/OFL.txt`](spiel/schrift/OFL.txt) |
| Godot Engine, in der Windows-Datei enthalten | MIT, siehe [godotengine.org/license](https://godotengine.org/license) |
