# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Bereitet das Himmelsbild auf, siehe ../QUELLEN.md.

Aufruf: python3 himmel.py <Himmel.hdr>

Dreht die Sonne auf die Lichtrichtung des Spiels und dämpft ihren Kern, denn das
Sonnenlicht kommt aus der Szene.
"""

import sys

import cv2
import numpy as np

import ablage

# Lage der Sonne im Bild in Grad. Gehört zur Drehung von -42 Grad in welt/tageslicht.gd
SONNENRICHTUNG = -138
HELLIGKEIT_MAX = 12.0
IMPORTANGABEN = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://tex/himmel.hdr"

[params]

compress/mode=2
compress/hdr_compression=1
mipmaps/generate=false
detect_3d/compress_to=0
"""


def richte_aus(himmel: np.ndarray) -> np.ndarray:
    hoehe, breite = himmel.shape[:2]
    helligkeit = cv2.GaussianBlur(himmel.sum(2), (0, 0), 4)
    zeile, spalte = np.unravel_index(helligkeit.argmax(), helligkeit.shape)
    print(f"Sonnenhöhe {90 - 180 * zeile / hoehe:.1f} Grad")
    ziel = (SONNENRICHTUNG / 360 + 0.5) * breite
    return np.minimum(np.roll(himmel, int(round(ziel - spalte)), 1), HELLIGKEIT_MAX)


def nenne_farben(himmel: np.ndarray) -> None:
    """Gibt die Farben aus, auf die Dunst und Umgebungslicht im Spiel abgestimmt sind."""
    hoehe = himmel.shape[0]
    horizont = himmel[int(hoehe * 0.47) : int(hoehe * 0.495)].mean((0, 1))
    zenit = himmel[: hoehe // 6].mean((0, 1))
    print("Horizont RGB", horizont[::-1].round(3), "Zenit RGB", zenit[::-1].round(3))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    bild = cv2.imread(sys.argv[1], cv2.IMREAD_UNCHANGED)
    if bild is None:
        raise SystemExit(f"Bild fehlt oder ist unlesbar: {sys.argv[1]}")
    bild = richte_aus(bild)
    nenne_farben(bild)
    cv2.imwrite(str(ablage.TEXTUREN / "himmel.hdr"), bild)
    (ablage.TEXTUREN / "himmel.hdr.import").write_text(IMPORTANGABEN)
