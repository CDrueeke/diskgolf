# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Bereitet die CC0-Scans von Poly Haven für das Spiel auf, siehe ../QUELLEN.md.

Aufruf: python3 aufbereiten.py <Ordner mit Rohdaten>

Erwartet im Ordner:
    r/  Flächen und Rinden in 2K:   <Name>__Diffuse.jpg, <Name>__nor_gl.jpg, <Name>__arm.jpg
    z/  Pflanzen, Felsen, Totholz:  <Name>__Diffuse.jpg, <Name>__nor_gl.jpg, <Name>__Alpha.jpg
"""

import random
import sys
from pathlib import Path

import numpy as np

import ablage
import astkarten

# Name im Spiel: (Vorlage, Breite)
FLAECHEN = {
    "gras_a": ("leafy_grass", 2048),
    "gras_b": ("sparse_grass", 2048),
    "wald_a": ("forest_leaves_02", 2048),
    "wald_b": ("forest_leaves_03", 2048),
    "kies": ("gravel_ground_01", 1024),
    "beton": ("concrete_floor_02", 1024),
    "fels": ("mossy_rock", 2048),
    "rinde_laub": ("bark_brown_02", 1024),
    "rinde_moos": ("jolcham_oak_bark_01", 1024),
    "gebirge": ("aerial_rocks_02", 2048),
    "holz": ("rough_wood", 1024),
}
PFLANZEN = {
    "farn": "fern_02",
    "loewenzahn": "dandelion_01",
    "scharbockskraut": "celandine_01",
    "staude": "shrub_03",
}
FELSEN_UND_TOTHOLZ = {
    "moosfels_a": "rock_moss_set_01",
    "moosfels_b": "rock_moss_set_02",
    "stumpf": "tree_stump_01",
    "totholz": "dead_tree_trunk",
}
GUETE_NORMALEN = 92
KLEIN = (1024, 1024)


def bereite_flaechen_auf(ordner: Path) -> None:
    for name, (vorlage, breite) in FLAECHEN.items():
        farbe = ablage.lies(ordner / f"{vorlage}__Diffuse.jpg")
        # Rotkanal: Umgebungsverdeckung. Sie wird anteilig in die Farbe gerechnet
        verdeckung = ablage.lies(ordner / f"{vorlage}__arm.jpg")[..., 2:3] / 255
        normalen = ablage.lies(ordner / f"{vorlage}__nor_gl.jpg")
        groesse = (breite, int(breite * farbe.shape[0] / farbe.shape[1]))
        if name == "beton":
            farbe = farbe * 0.35 + farbe.mean(2, keepdims=True) * 0.65 + 38
        farbe = farbe * (0.4 + 0.6 * verdeckung)
        ablage.sichere(name, ablage.verkleinere(farbe, groesse))
        ablage.sichere(name + "_n", ablage.verkleinere(normalen, groesse), GUETE_NORMALEN)

    farbe = ablage.lies(ordner / "fir_tree_01__bark_diff.jpg") * 1.15
    normalen = ablage.lies(ordner / "fir_tree_01__bark_nor_gl.jpg")
    ablage.sichere("rinde_fichte", ablage.verkleinere(farbe, KLEIN))
    ablage.sichere("rinde_fichte_n", ablage.verkleinere(normalen, KLEIN), GUETE_NORMALEN)


def bereite_modelltexturen_auf(ordner: Path) -> None:
    for name, vorlage in PFLANZEN.items():
        farbe = ablage.lies(ordner / f"{vorlage}__Diffuse.jpg")
        deckung = ablage.lies(ordner / f"{vorlage}__Alpha.jpg")[..., :1]
        normalen = ablage.lies(ordner / f"{vorlage}__nor_gl.jpg")
        ablage.sichere(name, ablage.verkleinere(np.dstack([farbe, deckung]), KLEIN))
        ablage.sichere(name + "_n", ablage.verkleinere(normalen, KLEIN), GUETE_NORMALEN)
    for name, vorlage in FELSEN_UND_TOTHOLZ.items():
        ablage.sichere(name, ablage.lies(ordner / f"{vorlage}__Diffuse.jpg"))
        normalen = ablage.lies(ordner / f"{vorlage}__nor_gl.jpg")
        ablage.sichere(name + "_n", normalen, GUETE_NORMALEN)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    rohdaten = Path(sys.argv[1])
    # Fester Startwert, damit immer dieselben Äste entstehen
    random.seed(8)
    bereite_flaechen_auf(rohdaten / "r")
    astkarten.baue_alle(rohdaten / "z")
    bereite_modelltexturen_auf(rohdaten / "z")
