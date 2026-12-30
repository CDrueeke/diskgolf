# Flugmodell

Code: `spiel/flug/`. Einstieg ist `Flug.rechne()`.

## Grundidee

Eine Scheibe ist ein schnell drehender Kreisel, der von der Luft getragen wird. In jedem Schritt (120 je Sekunde) wirken auf sie:

- **Auftrieb** senkrecht zur Anströmung
- **Widerstand** gegen die Anströmung
- **Schwerkraft**
- **Kippmoment:** Der Auftrieb greift nicht genau in der Mitte an und will die Scheibe nach vorn oder hinten kippen. Weil sie sich dreht, weicht ihre Achse stattdessen zur Seite aus (Präzession).

Turn, Fade, Hyzer und die Wirkung des Winds sind nirgends einzeln programmiert. Sie folgen aus diesen vier Größen.

## Formeln

`α` ist der Anstellwinkel zwischen Scheibe und anströmender Luft im Bogenmaß, `v` das Tempo gegenüber der Luft, `ρ` die Luftdichte, `A` die Fläche, `d` der Durchmesser.

```
q          = ½ ρ v² A
Auftrieb   = q · (a₀ + a₁ α)            Beiwert begrenzt auf −0,9 bis 1,1
Widerstand = q · (w₀ + w₁ (α + 0,05)²)
Kippmoment = q · d · (k₀ + k₁ α)
Ausweichen der Achse je Sekunde = Kippmoment / (Trägheitsmoment · Drehzahl)
```

- Die Beiwerte `a`, `w` und `k` stehen je Scheibe in `scheibe.gd`.
- Das Trägheitsmoment wächst mit dem Gewicht, die Luftdichte folgt aus Höhe und Temperatur.
- Die Drehzahl beim Abwurf ergibt sich aus dem Tempo: Der Rand dreht halb so schnell, wie die Scheibe fliegt.

## Warum eine Scheibe nach links zieht

Die folgenden Angaben gelten für die Rückhand eines Rechtshänders. Linkshänder und Vorhand sind gespiegelt.

- **Schnell und flach** ist `α` klein. Das Kippmoment ist negativ, und die Scheibe dreht leicht nach rechts (Turn).
- **Langsam** sinkt sie, `α` wächst, das Kippmoment wird positiv. Die Scheibe kippt nach links (Fade).
- **Wind von links** schiebt sie nach rechts. Bei schwachem Wind überwiegt trotzdem der Fade.
- **Gegenwind** erhöht das Tempo gegenüber der Luft. Der Turn wird stärker und der Flug kürzer.

Gemessen mit flachem Abwurf, 7,4° Abwurfwinkel und 1000 m Höhe. Seitliche Abweichung in Metern, rechts positiv:

| Scheibe | Kraft | Abwurf | Weite | windstill | 3 m/s von links | 5 m/s Gegenwind |
|---|---|---|---|---|---|---|
| Driver | 100 % | 103 km/h | 137 m | -2.7 | 9.5 | 29.5 |
| Driver | 70 % | 85 km/h | 104 m | -13.8 | -4.2 | -2.1 |
| Driver | 45 % | 70 km/h | 77 m | -14.5 | -8.0 | -16.7 |
| Midrange | 100 % | 88 km/h | 94 m | -2.0 | 7.0 | 10.1 |
| Midrange | 70 % | 73 km/h | 74 m | -7.6 | -0.9 | -2.0 |
| Midrange | 45 % | 60 km/h | 56 m | -8.1 | -3.2 | -8.7 |
| Putter | 100 % | 74 km/h | 66 m | -2.5 | 4.9 | 3.1 |
| Putter | 70 % | 61 km/h | 52 m | -4.3 | 0.6 | -1.6 |
| Putter | 45 % | 50 km/h | 38 m | -3.1 | -0.4 | -3.4 |

## Genauigkeit

Die Beiwerte sind so abgestimmt, dass Weiten und Kurven zu üblichen Würfen passen. Sie sind **nicht im Windkanal gemessen** und bilden keine bestimmte Scheibe nach. Nicht berücksichtigt sind Flattern beim Abwurf, die Verformung der Scheibe und Windunterschiede in der Höhe.

Wer die Beiwerte ändert, prüft sie mit `tests/test_flug.gd`. `k₀` steuert vor allem den Turn, `k₁` den Fade.

## Hindernisse

- **Boden:** Die Scheibe springt, rutscht und bleibt durch Reibung liegen (`Flug`).
- **Stämme** sind Kegel. Die Scheibe prallt ab und verliert Tempo und Drehung (`Baumtreffer`).
- **Laub** bremst und lenkt zufällig ab. Der Zufall hängt nur vom Wurf ab, gleiche Würfe enden also gleich.
- **Korb:** Band, Ketten und Käfig werden getrennt geprüft. Ob die Ketten halten, hängt von Tempo und Abstand zur Mitte ab (`Korbtreffer`).
- **Wasser und Aus** beenden den Flug und kosten einen Strafwurf.

## Vorschau und Windanteil

`Flug.rechne_vorschau()` rechnet gröber (60 Schritte je Sekunde) und ohne Hindernisse, damit die Linie beim Zielen flüssig folgt. `Flug.windwirkung()` vergleicht zwei solche Flüge mit und ohne Wind. Der Unterschied steht nach der Landung bei den Wurfdaten.
