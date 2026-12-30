# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Erzeugt die Texturen ohne fotografische Vorlage: Rauschen, Wasser, Schild und Scheiben.

Aufruf: python3 flaechen.py

Schild und Scheiben entstehen immer gleich. ground und water_n sind Zufallsmuster: Ein
neuer Lauf ergibt gleichwertige, aber andere Bilder als die mitgelieferten.
"""

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import ablage

MUSTERGROESSE = 1024
SCHEIBENGROESSE = 2048
SCHRIFT = Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf")
WEISS = (255, 255, 255)

zufall = np.random.default_rng(4)


def rauschen(abfall: float) -> np.ndarray:
    """Kachelbares Rauschen. abfall: je größer, desto gröber die Formen."""
    n = MUSTERGROESSE
    fx = np.fft.fftfreq(n)[None, :] * n
    fy = np.fft.fftfreq(n)[:, None] * n
    frequenz = np.sqrt(fx**2 + fy**2)
    frequenz[0, 0] = 1
    spektrum = np.fft.fft2(zufall.standard_normal((n, n))) / frequenz**abfall
    spektrum[0, 0] = 0
    bild = np.real(np.fft.ifft2(spektrum))
    return (bild - bild.mean()) / bild.std()


def normalen(hoehe: np.ndarray, staerke: float) -> np.ndarray:
    dx = (np.roll(hoehe, -1, 1) - np.roll(hoehe, 1, 1)) * staerke
    dy = (np.roll(hoehe, -1, 0) - np.roll(hoehe, 1, 0)) * staerke
    laenge = np.sqrt(dx**2 + dy**2 + 1)
    teile = [(-dx / laenge + 1) / 2, (dy / laenge + 1) / 2, (1 / laenge + 1) / 2]
    return np.stack(teile, -1)


def erzeuge_muster() -> None:
    # Rot grob, Grün mittel, Blau fein: Der Bodenshader mischt damit seine Flächen
    kanaele = [np.clip((rauschen(abfall) + 2.5) / 5, 0, 1) for abfall in (1.5, 0.9, 0.25)]
    sichere("ground", _als_bild(np.stack(kanaele, -1)))
    sichere("water_n", _als_bild(normalen(rauschen(1.7), 1.6)))


def erzeuge_scheiben() -> None:
    _praege("disc0", (226, 74, 30), (250, 236, 214), _zeichne_wellen)
    _praege("disc1", (236, 196, 40), (34, 42, 60), _zeichne_strahlen)
    _praege("disc2", (44, 132, 190), (240, 246, 250), _zeichne_berge)


def erzeuge_schild() -> None:
    bild = Image.new("RGB", (900, 1200), (24, 58, 44))
    stift = ImageDraw.Draw(bild)
    bahn = [(330, 1010), (300, 700), (360, 420), (520, 190)]
    bahn += [(640, 210), (620, 420), (560, 700), (520, 1010)]
    stift.polygon(bahn, fill=(120, 160, 82))
    stift.ellipse([110, 440, 330, 800], fill=(86, 146, 176))
    stift.line([(430, 960), (440, 640), (570, 270)], fill=WEISS, width=9)
    stift.ellipse([540, 240, 600, 300], fill=(240, 190, 40))
    stift.rectangle([395, 950, 465, 1040], fill=(210, 210, 205))
    stift.text((60, 50), "4", font=ImageFont.truetype(SCHRIFT, 190), fill=WEISS)
    stift.text((60, 1080), "PAR 3   97 m", font=ImageFont.truetype(SCHRIFT, 64), fill=WEISS)
    sichere("sign", bild)


def sichere(name: str, bild: Image.Image) -> None:
    # ablage erwartet die Kanäle in der Reihenfolge Blau, Grün, Rot
    ablage.sichere(name, np.asarray(bild)[..., ::-1])


def _als_bild(werte: np.ndarray) -> Image.Image:
    return Image.fromarray((np.clip(werte, 0, 1) * 255).astype("uint8"))


def _praege(name: str, grund: tuple, farbe: tuple, motiv) -> None:
    bild = Image.new("RGB", (SCHEIBENGROESSE, SCHEIBENGROESSE), grund)
    motiv(ImageDraw.Draw(bild), SCHEIBENGROESSE / 2, grund, farbe)
    # Doppelt so groß gezeichnet und verkleinert, das glättet die Kanten
    sichere(name, bild.resize((SCHEIBENGROESSE // 2, SCHEIBENGROESSE // 2), Image.LANCZOS))


def _zeichne_ring(stift, mitte: float, radius: float, farbe: tuple, breite: int) -> None:
    kasten = [mitte - radius, mitte - radius, mitte + radius, mitte + radius]
    stift.ellipse(kasten, outline=farbe, width=breite)


def _zeichne_wellen(stift, m: float, _grund: tuple, farbe: tuple) -> None:
    for i in range(9):
        punkte = []
        for k in range(41):
            welle = math.sin(k / 40 * 6.28 + i * 0.45) * 70 * (1 - i * 0.05)
            punkte.append((m - 560 + k * 28, m - 250 + i * 62 + welle))
        stift.line(punkte, fill=farbe, width=26 - i * 2, joint="curve")
    _zeichne_ring(stift, m, 660, farbe, 14)


def _zeichne_strahlen(stift, m: float, _grund: tuple, farbe: tuple) -> None:
    def punkt(winkel: float, radius: float) -> tuple[float, float]:
        return m + math.cos(winkel) * radius, m + math.sin(winkel) * radius

    for i in range(24):
        winkel = i * math.tau / 24
        spitze = 600 if i % 2 else 470
        ecken = [punkt(winkel - 0.05, 250), punkt(winkel + 0.05, 250), punkt(winkel, spitze)]
        stift.polygon(ecken, fill=farbe)
    stift.ellipse([m - 200, m - 200, m + 200, m + 200], fill=farbe)


def _zeichne_berge(stift, m: float, grund: tuple, farbe: tuple) -> None:
    kamm = [(-560, 280), (-170, -330), (30, -20), (170, -200), (560, 280)]
    schnee = [(-170, -330), (-270, -175), (-190, -120), (-120, -190), (-75, -165)]
    stift.polygon([(m + x, m + y) for x, y in kamm], fill=farbe)
    stift.polygon([(m + x, m + y) for x, y in schnee], fill=grund)
    _zeichne_ring(stift, m, 690, farbe, 18)


if __name__ == "__main__":
    erzeuge_muster()
    erzeuge_scheiben()
    erzeuge_schild()
