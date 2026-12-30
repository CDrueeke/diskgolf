# Mitarbeiten

Fehlerberichte und Vorschläge sind als Issue willkommen. Hilfreich sind die Version, die Grafikkarte, was zu sehen war und was stattdessen erwartet wurde.

Wer Code beiträgt, stellt ihn unter dieselbe Lizenz wie das Projekt: GPL-3.0-or-later.

## Einrichten

Godot 4.8 (Standardversion) genügt zum Starten und Testen. Für Formatierung und Regelprüfung: `pip install "gdtoolkit==4.*"`.

## Tests

Einmalig importieren, danach laufen die Tests ohne Fenster:

```sh
cd spiel
godot --headless --path . --import
for t in flug bahn runde einstellungen ablauf; do
    godot --headless --path . --script tests/test_$t.gd || echo "$t fehlgeschlagen"
done
```

| Programm | Prüft |
|---|---|
| `test_flug.gd` | Weiten, Kurven, Wind, Simulationseinstellungen |
| `test_bahn.gd` | Korb, Bäume, Wasser, Boden, Grasdichte |
| `test_runde.gd` | Reihenfolge, Strafwürfe, Rangliste |
| `test_einstellungen.gd` | Laden, Grenzen, Texte |
| `test_ablauf.gd` | Eine ganze Runde mit simulierten Eingaben |
| `putts.gd` | Misst Trefferquoten beim Putten, ohne Urteil |

Bildschirmfotos für die Sichtprüfung: `godot --path . -- --fotos <Ordner>`. Die Gruppen stehen in `tests/fotos.gd`.

## Stil

- Bezeichner und Kommentare sind deutsch. Bezeichner ohne Umlaute, Kommentare mit.
- Formatiert wird mit `gdformat -l 100`, geprüft mit `gdlint`.
- Jede Klasse beginnt mit einem Satz zu ihrer Aufgabe (`##`). Kommentare erklären das Warum, Einheiten und Vorzeichen.
- Variablen, Parameter und Rückgabewerte haben einen Typ.
- Zahlen mit Bedeutung sind benannte Konstanten.
- Jede Codedatei beginnt mit Lizenzkennung und Copyright.

## Werkzeuge

Nur nötig, wenn Texturen, Modelle oder Töne neu entstehen sollen. Python 3 mit `numpy`, `opencv-python` und `pillow`. Alle Aufrufe im Ordner `spiel/`:

| Aufruf | Erzeugt |
|---|---|
| `python3 werkzeuge/toene.py` | Alle Geräusche |
| `python3 werkzeuge/flaechen.py` | Bodenmuster, Wellen, Schild, Scheiben |
| `python3 werkzeuge/aufbereiten.py <Rohdaten>` | Texturen und Astkarten aus den Scans |
| `python3 werkzeuge/himmel.py <Himmel.hdr>` | Himmel, auf die Sonne ausgerichtet |
| `godot --headless --path . --script werkzeuge/modelle.gd -- <glTF-Ordner>` | Modelle mit Detailstufen |

Die Rohdaten liegen nicht im Repository. Ihre Namen bei Poly Haven stehen in `spiel/QUELLEN.md`.
