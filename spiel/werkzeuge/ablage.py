# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Lesen der Rohdaten und Ablegen fertiger Texturen samt Importangaben für Godot."""

from pathlib import Path

import cv2
import numpy as np

SPIEL = Path(__file__).resolve().parent.parent
TEXTUREN = SPIEL / "tex"
TOENE = SPIEL / "ton"

IMPORTANGABEN = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://tex/{name}.webp"

[params]

compress/mode=2
compress/high_quality=false
compress/normal_map={normalen}
mipmaps/generate=true
detect_3d/compress_to=0
"""


def lies(datei: Path) -> np.ndarray:
    """Liest ein Bild als Gleitkommazahlen, Kanäle in der Reihenfolge Blau, Grün, Rot."""
    bild = cv2.imread(str(datei))
    if bild is None:
        raise SystemExit(f"Bild fehlt oder ist unlesbar: {datei}")
    return bild.astype(np.float32)


def sichere(name: str, bild: np.ndarray, guete: int = 90) -> None:
    """Schreibt tex/<name>.webp. Namen auf "_n" gelten als Normalentexturen."""
    datei = TEXTUREN / f"{name}.webp"
    werte = np.clip(bild, 0, 255).astype(np.uint8)
    cv2.imwrite(str(datei), werte, [cv2.IMWRITE_WEBP_QUALITY, guete])
    # Godot: 1 heißt Normalentextur, 2 heißt keine
    angaben = IMPORTANGABEN.format(name=name, normalen=1 if name.endswith("_n") else 2)
    datei.with_name(datei.name + ".import").write_text(angaben)


def verkleinere(bild: np.ndarray, groesse: tuple[int, int]) -> np.ndarray:
    return cv2.resize(bild, groesse, interpolation=cv2.INTER_AREA)
