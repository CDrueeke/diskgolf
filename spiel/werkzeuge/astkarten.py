# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Setzt aus einzelnen Zweigen und Blättern die Astkarten der Bäume zusammen."""

import math
import random
from pathlib import Path

from sprite import Leinwand, Sprite

GROESSE = 2048
FICHTE = ("fir_tree_01", "twig_diff", "twig_alpha", "twig_nor_gl")
FICHTENZWEIGE = [
    (1332, 78, 593, 681),
    (383, 91, 499, 551),
    (621, 815, 703, 777),
    (1294, 922, 671, 782),
]
LAUBBAUM = ("island_tree_02", "leaves_diff", "leaves_alpha", "leaves_nor_gl")
BLAETTER = [
    (30, 38, 271, 1011),
    (334, 38, 360, 768),
    (1056, 98, 277, 648),
    (441, 1178, 289, 870),
    (32, 1286, 344, 762),
]
GRAS = ("grass_medium_01", "Diffuse", "Alpha", "nor_gl")
GRASBUESCHEL = [
    (397, 1516, 590, 318),
    (485, 1816, 544, 190),
    (1177, 1762, 444, 236),
    (1195, 1546, 455, 205),
]
# Farben in der Reihenfolge Blau, Grün, Rot
FICHTENRINDE = (48, 62, 78)
LAUBRINDE = (44, 58, 74)


def baue_alle(ordner: Path) -> None:
    """ordner: Rohdaten der Pflanzen. Die Reihenfolge bestimmt den Zufall."""
    _baue_fichtenast([Sprite.schneide_aus(ordner, FICHTE, a) for a in FICHTENZWEIGE])
    blaetter = [Sprite.schneide_aus(ordner, LAUBBAUM, a) for a in BLAETTER]
    # Der lange Stiel des ersten Blatts stört beim Setzen
    blaetter[0].stiel = (150.0, 760.0)
    _baue_laubast("laub_a", blaetter, 0.135, (0.72, 1.0, 0.74))
    _baue_laubast("laub_b", blaetter, 0.11, (0.62, 1.08, 0.86))
    _baue_grasbueschel(ordner)


def _versetzt(ort: tuple[float, float], winkel: float, laenge: float) -> tuple[float, float]:
    return ort[0] + math.sin(winkel) * laenge, ort[1] - math.cos(winkel) * laenge


def _baue_fichtenast(zweige: list[Sprite]) -> None:
    bild = Leinwand(GROESSE, GROESSE)

    def wachse(fuss: tuple[float, float], winkel: float, laenge: float, hauptast: bool) -> None:
        spitze = _versetzt(fuss, winkel, laenge)
        bild.zeichne_ast(fuss, spitze, 16 if hauptast else 7, FICHTENRINDE)
        anzahl = int(laenge / (74 if hauptast else 62))
        seitenaeste = []
        for i in range(anzahl):
            t = (i + 0.6) / anzahl
            ort = (fuss[0] + (spitze[0] - fuss[0]) * t, fuss[1] + (spitze[1] - fuss[1]) * t)
            for seite in (-1, 1):
                if hauptast and 0.04 < t < 0.86:
                    richtung = winkel + seite * random.uniform(0.72, 0.95)
                    seitenlaenge = laenge * 0.44 * (1 - t) ** 0.75 * random.uniform(0.8, 1.1)
                    seitenaeste.append((ort, richtung, seitenlaenge))
                else:
                    bild.klebe(
                        random.choice(zweige),
                        ort,
                        winkel + seite * random.uniform(0.45, 0.8),
                        random.uniform(0.17, 0.25),
                        random.uniform(0.75, 1.15),
                        spiegeln=random.random() < 0.5,
                    )
        for ast in seitenaeste:
            wachse(*ast, False)
        bild.klebe(random.choice(zweige), _versetzt(spitze, winkel, -30), winkel, 0.26, 1.15)

    wachse((GROESSE / 2, GROESSE - 16), 0, GROESSE * 0.93 * 0.93, True)
    bild.sichere("ast_fichte")


def _baue_laubast(
    name: str,
    blaetter: list[Sprite],
    blattgroesse: float,
    toenung: tuple[float, float, float],
    dichte: float = 0.95,
) -> None:
    bild = Leinwand(GROESSE, GROESSE)
    ansaetze = []

    def wachse(ort: tuple[float, float], winkel: float, laenge: float, stufe: int) -> None:
        """stufe: 2 Hauptast, 1 Seitenast, 0 Zweig."""
        teile = 13
        for i in range(teile):
            winkel += random.uniform(-0.15, 0.15)
            weiter = _versetzt(ort, winkel, laenge / teile)
            bild.zeichne_ast(ort, weiter, (3, 7, 14)[stufe], LAUBRINDE)
            ort = weiter
            if stufe and 1 <= i <= 10 and random.random() < (0.9 if stufe > 1 else 0.5):
                abzweig = winkel + random.choice((-1, 1)) * random.uniform(0.5, 1.05)
                wachse(ort, abzweig, laenge * 0.54, stufe - 1)
            if stufe < 2:
                for seite in (-1, 1):
                    if random.random() < dichte:
                        ansaetze.append((ort, winkel + seite * random.uniform(0.45, 1.3)))

    wachse((GROESSE / 2, GROESSE - 20), 0, GROESSE * 0.66, 2)
    random.shuffle(ansaetze)
    # Einmal vorab verkleinern, das spart beim Kleben viel Zeit
    vorgroesse = blattgroesse * 1.2
    kleine = [blatt.skaliert(vorgroesse) for blatt in blaetter]
    for i, (ort, winkel) in enumerate(ansaetze):
        if not (150 < ort[0] < GROESSE - 150 and ort[1] > 170):
            continue
        # Später gesetzte Blätter liegen oben und sind heller
        helligkeit = random.uniform(0.72, 1.12) * (0.72 + 0.34 * i / len(ansaetze))
        bild.klebe(
            random.choice(kleine),
            ort,
            winkel,
            blattgroesse / vorgroesse * random.uniform(0.75, 1.15),
            helligkeit,
            toenung,
            random.random() < 0.5,
        )
    bild.sichere(name)


def _baue_grasbueschel(ordner: Path) -> None:
    """Vier Büschel nebeneinander, je 512 mal 512 Bildpunkte."""
    feld = 512
    bild = Leinwand(len(GRASBUESCHEL) * feld, feld)
    for i, ausschnitt in enumerate(GRASBUESCHEL):
        breite, hoehe = ausschnitt[2:]
        fuss = (breite / 2, hoehe - 1)
        bueschel = Sprite.schneide_aus(ordner, GRAS, ausschnitt, fuss, lueckenschluss=7)
        groesse = min(500 / breite, 500 / hoehe)
        bild.klebe(bueschel, (feld / 2 + i * feld, feld - 1), 0, groesse)
    bild.sichere("grasbueschel")
