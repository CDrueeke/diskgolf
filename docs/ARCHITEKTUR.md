# Aufbau des Quellcodes

Das Spiel ist ein Godot-Projekt im Ordner `spiel/`. Es besteht aus einer einzigen Szene (`spiel.tscn`), alles Weitere entsteht beim Start im Code.

## Ordner

| Ordner | Aufgabe |
|---|---|
| `ablauf/` | Was wann geschieht: Zustände, Runde, Eingaben, Kamera, Wind, Klang |
| `flug/` | Berechnung eines Wurfs, siehe [FLUGMODELL.md](FLUGMODELL.md) |
| `welt/` | Landschaft: Gelände, Pflanzen, Korb, Licht, Tiere. Shader in `welt/shader/` |
| `oberflaeche/` | Menüs und Anzeigen |
| `einstellungen/` | Werte, Erläuterungen und Wirkung der Einstellungen |
| `tests/` | Testprogramme und automatische Bildschirmfotos |
| `werkzeuge/` | Skripte, die Texturen, Modelle und Töne erzeugen. Zum Spielen nicht nötig |
| `tex/`, `modelle/`, `ton/`, `schrift/` | Fertige Daten |

## Abhängigkeiten

`Spiel` kennt alle Bereiche und verbindet sie. Die Bereiche kennen `Spiel` nicht.

```
                Spiel (ablauf/spiel.gd)
      ┌───────────┬──────────┬──────────────┐
      ▼           ▼          ▼              ▼
 Oberflaeche   Kamera      Flug           Welt
  (meldet      Klang        │              │
  Signale)     Wind         └──► Gelaende ◄┘
```

- `Gelaende` beschreibt Boden, See und Bäume nur als Zahlen. Dadurch lässt sich ein Flug ohne sichtbare Welt rechnen und testen.
- `Welt` baut daraus die sichtbare Landschaft und trägt beim Pflanzen die Bäume in `Gelaende` ein.
- `Oberflaeche` meldet Wünsche des Nutzers über Signale und ändert den Spielablauf nie selbst.
- `Einstellungen` ist überall lesbar. Nur die Einstellungsseite, der Fotomodus und die Tests ändern Werte.

## Ablauf eines Wurfs

`Spiel` ist immer in genau einem Zustand:

```
LADEN → MENUE → UEBERFLUG → ZIELEN → FLUG → NACH_FLUG ─┬→ ZIELEN (nächster Spieler)
                                                       └→ FERTIG → MENUE
```

1. **Zielen:** `Wurfhand` setzt Mausbewegungen in Richtung, Kraft und Neigung um. `Zielanzeige` zeigt sie über einen `Zielstand` an.
2. **Loslassen:** Aus der Handhaltung entsteht ein `Wurf`. `Flug.rechne()` berechnet daraus sofort die ganze `Flugbahn`, mit allen Orten, Klängen und dem Ergebnis.
3. **Flug:** Das Spiel spielt die Flugbahn nur noch ab. Vorspulen und die Bildrate ändern deshalb nie das Ergebnis.
4. **Wertung:** `Runde` trägt den Wurf ein und bestimmt, wer als Nächstes wirft. Sie kennt nur Regeln und hat keinen Bezug zur Grafik.

## Landschaft

- Das Gelände ist ein Höhenraster aus einem Rauschen mit festem Startwert. Jeder Start ergibt dieselbe Bahn.
- Pflanzen liegen in Feldern aus `MultiMesh`, die in der Ferne ausgeblendet werden (`Streuer`).
- Bäume nahe der Bahn gibt es fein und grob. Die Grafikkarte zeigt je nach Entfernung eine Fassung.
- Die Reihenfolge der Zufallsaufrufe beim Aufbau bestimmt, wo etwas steht. Wer sie ändert, verändert die Bahn.
- Wind und freie Sicht wirken über globale Shaderwerte (`wind_*`, `sicht_*` in `project.godot`).

### Freie Sicht im Wald

Liegt die Scheibe unter einer Fichte, stünde die Kamera mitten in den Zweigen. `welt/shader/sicht.gdshaderinc` lässt deshalb Laub dicht vor der Kamera und auf der Linie zur Scheibe weg. Die Schatten bleiben, und die Flugberechnung merkt davon nichts. Kommt die Scheibe zur Ruhe, dreht sich die Kamera zusätzlich um Stämme herum.

## Einstellungen ergänzen

1. In `einstellungen.gd` den Schlüssel in `WAHL` oder `REGLER` und in `VORGABE` eintragen. Beeinflusst er den Flug, auch in `WERTUNGSRELEVANT`.
2. In `einstellungstexte.gd` Bezeichnung und Erläuterung ergänzen.
3. Den Wert dort auswerten, wo er gebraucht wird. Was Fenster, Grafik oder Ton betrifft, gehört in `einstellungswirkung.gd`.

`tests/test_einstellungen.gd` meldet vergessene Texte und Vorgaben. Schlüssel stehen auch in der gespeicherten Datei und sollten nicht umbenannt werden.
