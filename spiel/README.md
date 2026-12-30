# Diskgolf, Simulation (Version 0.2)

Eine spielbare Bahn (Spiegelsee, Bahn 4, Par 3). Godot 4.8.

**Steuerung:** Maus zielt. Linke Taste halten, nach unten ziehen für Kraft, seitlich für die Neigung, loslassen wirft. Rechte Taste bricht ab. Mausrad oder 1 bis 3 wechselt die Scheibe, W und S ändern den Nasenwinkel, F wechselt zwischen Rück- und Vorhand, mittlere Taste zeigt den Überflug, Leertaste spult vor, Esc pausiert, F3 zeigt die Bildrate, F11 wechselt das Fenster.

**Simulation:** Die Scheibe wird als Kreisel im Luftstrom gerechnet (Auftrieb, Widerstand und Kippmoment über dem Anstellwinkel, Präzession, Drehzahl, Wind). Turn und Fade ergeben sich daraus. Die Beiwerte sind auf übliche Wurfweiten abgestimmt, nicht gemessen. In der Einstellung „Realistisch“ gibt es keine Flugvorschau, und jeder Wurf streut leicht.

**Teilnehmer:** 1 bis 8 an einem Rechner. Nach dem Abschlag wirft, wer am weitesten vom Korb liegt. Wasser und Aus kosten einen Strafwurf.

- `runde.gd` Reihenfolge und Wertung, `leben.gd` Vögel und Flugzeug
- `flug.gd` Flugmodell und Kollisionen, `welt.gd` Landschaft, `spiel.gd` Ablauf, `hud.gd` Oberfläche, `einst.gd` Einstellungen
- Tests: `godot --headless --path . --import`, dann `godot --headless --path . --script tests/test.gd`. Trefferquoten beim Putten: `--script tests/putts.gd`
- Windows-Datei: `godot --headless --path . --export-release Windows build/Diskgolf.exe` (Exportvorlagen 4.8 nötig)
- Materialien: Scans von Poly Haven (CC0), siehe `QUELLEN.md`. Töne aus `toene.py`. Schrift: Barlow Condensed (OFL)
