<div align="center">

# Diskgolf

**Eine Disc-Golf-Simulation für Windows**

![Bergsee mit Spiegelung des Waldes](bilder/see.jpg)

[![Stand: Vorabversion](bilder/schilder/stand.svg)](../../releases)
[![Windows, 64 Bit](bilder/schilder/system.svg)](#herunterladen)
[![Godot 4.8](bilder/schilder/godot.svg)](https://godotengine.org)
[![Lizenz: GPL v3 oder später](bilder/schilder/lizenz.svg)](LICENSE)

[**Herunterladen**](../../releases) · [Steuerung](#steuerung) · [Quellcode](#aus-dem-quellcode-starten) · [Mitarbeiten](CONTRIBUTING.md)

</div>

Diskgolf rechnet jeden Wurf als Kreisel im Luftstrom und setzt ihn in eine Berglandschaft aus fotogescannten Materialien. Spielbar ist bisher eine Bahn: Spiegelsee, Bahn 4, Par 3, 97 m.

<table>
  <tr>
    <td width="50%"><img src="bilder/abschlag.jpg" alt="Abschlag mit acht Teilnehmern"><br>Abschlag mit acht Teilnehmern</td>
    <td width="50%"><img src="bilder/flug.jpg" alt="Die Kamera folgt der fliegenden Scheibe"><br>Die Kamera folgt der Scheibe</td>
  </tr>
  <tr>
    <td><img src="bilder/korb.jpg" alt="Korb auf der Lichtung"><br>Der Korb auf der Lichtung</td>
    <td><img src="bilder/einstellungen.jpg" alt="Einstellungen der Simulation mit Erläuterung"><br>Einstellungen mit Erläuterung</td>
  </tr>
</table>

## Was es kann

- **Flugmodell:** Auftrieb, Widerstand, Kippmoment, Drehzahl und Wind bestimmen die Bahn. Die Werte sind auf übliche Wurfweiten abgestimmt, nicht gemessen. [Mehr dazu](docs/FLUGMODELL.md)
- **Würfe:** Driver, Midrange und Putter, Rück- und Vorhand, für Rechts- und Linkshänder, mit einstellbarem Nasenwinkel.
- **1 bis 8 Spieler** nacheinander an einem Rechner. Nach dem Abschlag wirft, wer am weitesten vom Korb liegt.
- **Lebendige Landschaft:** Wind in Pflanzen und Wasser, Vögel und Flugzeuge.
- **44 Einstellungen** mit Erläuterungen, darunter Auflösungen von HD bis 4K und vier Detailstufen.

## Herunterladen

1. Das ZIP der neuesten Version unter [**Releases**](../../releases) laden und entpacken.
2. `Diskgolf.exe` starten.
3. Windows warnt beim ersten Start, weil die Datei nicht signiert ist: „Weitere Informationen“, dann „Trotzdem ausführen“.

Nötig ist ein 64-Bit-Windows mit einer Grafikkarte, die Vulkan unterstützt. Läuft es zu langsam, hilft in den Einstellungen eine niedrigere Detailstufe oder die Hochskalierung.

## Steuerung

| Eingabe | Wirkung |
|---|---|
| **Maus** | Zielen, nach oben und unten den Abwurfwinkel |
| **Linke Taste** halten und zurückziehen | Kraft, deutlich seitlich die Neigung. Loslassen wirft |
| **Rechte Taste** | Abbrechen |
| **Mausrad** oder <kbd>1</kbd> bis <kbd>3</kbd> | Scheibe wählen |
| <kbd>W</kbd> und <kbd>S</kbd> | Nase der Scheibe heben und senken |
| <kbd>F</kbd> | Rückhand oder Vorhand |
| **Mittlere Taste** | Überflug |
| <kbd>Leertaste</kbd> halten | Vorspulen |
| <kbd>Esc</kbd> / <kbd>F3</kbd> / <kbd>F11</kbd> | Pause / Bildrate / Fenster |

> **Tipp zum Üben:** In den Einstellungen unter „Simulation“ die Flugvorschau auf „Ganz“ stellen. Dann ist die Flugbahn schon beim Zielen zu sehen.

> **Warum fliegt die Scheibe nach links?** Die Rückhand eines Rechtshänders zieht am Ende nach links. Das ist der normale Fade einer Scheibe, nicht der Wind. Je schwächer der Wurf, desto früher setzt er ein. Den Anteil des Winds zeigen die Wurfdaten nach der Landung, außer nach einem Baumtreffer.

## Aus dem Quellcode starten

[Godot 4.8](https://godotengine.org) (Standardversion) installieren, `spiel/project.godot` öffnen und starten.

<details>
<summary>Über die Kommandozeile</summary>

```sh
cd spiel
godot --headless --path . --import      # einmalig, bereitet die Texturen auf
godot --path .                          # starten
mkdir -p build
godot --headless --path . --export-release Windows build/Diskgolf.exe   # benötigt die Exportvorlagen 4.8
```

</details>

| Dokument | Inhalt |
|---|---|
| [Architektur](docs/ARCHITEKTUR.md) | Aufbau des Quellcodes und Ablauf eines Wurfs |
| [Flugmodell](docs/FLUGMODELL.md) | Formeln, Messwerte und Grenzen |
| [Mitarbeiten](CONTRIBUTING.md) | Tests, Stil und Werkzeuge |
| [Quellen](spiel/QUELLEN.md) | Herkunft der Materialien |

## Bekannte Grenzen

- Eine Bahn, kein Spiel über das Netzwerk
- Entwickelt für Windows, andere Systeme sind nicht getestet

Fehler gefunden oder eine Idee? Gern als [Issue](../../issues) melden.

## Lizenz

Copyright (C) 2026 CDrueeke

Diskgolf ist freie Software: Sie können es unter den Bedingungen der [GNU General Public License](LICENSE), wie von der Free Software Foundation veröffentlicht, weitergeben und verändern, entweder gemäß Version 3 der Lizenz oder (nach Ihrer Wahl) jeder späteren Version. Die Veröffentlichung erfolgt in der Hoffnung, dass sie nützlich ist, aber **ohne jede Gewährleistung**.

Einige Bestandteile stehen unter eigenen Lizenzen:

| Bestandteil | Lizenz |
|---|---|
| Vorlagen der Texturen, Modelle und des Himmels von [Poly Haven](https://polyhaven.com) | CC0, [Einzelnachweise](spiel/QUELLEN.md) |
| Schrift Barlow Condensed | [SIL Open Font License 1.1](spiel/schrift/OFL.txt) |
| Godot Engine, in der Windows-Datei enthalten | [MIT](https://godotengine.org/license) |
