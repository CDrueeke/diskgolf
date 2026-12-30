# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Ausgeschnittene Zweige und Blätter und die Leinwand, auf der daraus Astkarten entstehen.

Jede Astkarte besteht aus drei Ebenen: Farbe, Deckung (0 bis 1) und Normalen.
"""

import math
from dataclasses import dataclass
from pathlib import Path

import cv2
import numpy as np

import ablage


@dataclass
class Sprite:
    farbe: np.ndarray
    deckung: np.ndarray
    normalen: np.ndarray
    # Punkt, an dem der Stiel ansetzt, in Bildpunkten
    stiel: tuple[float, float]

    @classmethod
    def schneide_aus(
        cls,
        ordner: Path,
        modell: tuple[str, str, str, str],
        ausschnitt: tuple[int, int, int, int],
        stiel: tuple[float, float] | None = None,
        lueckenschluss: int = 1,
    ) -> "Sprite":
        """Schneidet eine Form aus einem Scan.

        modell: Name und die Endungen von Farbe, Deckung und Normalen.
        ausschnitt: x, y, Breite, Höhe.
        lueckenschluss: so viele Bildpunkte dürfen Teile auseinanderliegen.
        """
        x, y, breite, hoehe = ausschnitt
        name, *endungen = modell
        farbe, deckung, normalen = (
            ablage.lies(ordner / f"{name}__{endung}.jpg")[y : y + hoehe, x : x + breite]
            for endung in endungen
        )
        deckung = _groesste_form(deckung[..., 0] / 255, lueckenschluss)
        if stiel is None:
            # Der Stiel ist die Mitte der untersten Bildzeilen
            zeilen, spalten = np.nonzero(deckung > 0.4)
            unten = zeilen.max()
            stiel = (float(np.median(spalten[zeilen > unten - 8])), float(unten))
        return cls(farbe, deckung, normalen, stiel)

    def gespiegelt(self) -> "Sprite":
        normalen = self.normalen[:, ::-1].copy()
        normalen[..., 2] = 255 - normalen[..., 2]
        breite = self.farbe.shape[1]
        stiel = (breite - self.stiel[0], self.stiel[1])
        return Sprite(self.farbe[:, ::-1], self.deckung[:, ::-1], normalen, stiel)

    def skaliert(self, faktor: float) -> "Sprite":
        def f(bild: np.ndarray) -> np.ndarray:
            return cv2.resize(bild, None, fx=faktor, fy=faktor, interpolation=cv2.INTER_AREA)

        stiel = (self.stiel[0] * faktor, self.stiel[1] * faktor)
        return Sprite(f(self.farbe), f(self.deckung), f(self.normalen), stiel)


def _groesste_form(deckung: np.ndarray, lueckenschluss: int) -> np.ndarray:
    """Behält nur die größte zusammenhängende Form, damit keine Nachbarn mitkommen."""
    kern = np.ones((lueckenschluss, lueckenschluss))
    maske = cv2.dilate((deckung > 0.35).astype(np.uint8), kern)
    _, nummern = cv2.connectedComponents(maske)
    groessen = np.bincount(nummern.ravel())
    groessen[0] = 0
    form = (nummern == groessen.argmax()).astype(np.uint8)
    return deckung * cv2.dilate(form, np.ones((5, 5)))


class Leinwand:
    # Weichzeichner, mit denen die Farbe in durchsichtige Bereiche wächst
    FARBRAENDER = (2, 5, 12, 30, 80, 200)

    def __init__(self, breite: int, hoehe: int):
        self.farbe = np.zeros((hoehe, breite, 3), np.float32)
        self.deckung = np.zeros((hoehe, breite), np.float32)
        self.normalen = np.zeros((hoehe, breite, 3), np.float32)
        self.normalen[:] = (255, 128, 128)

    def klebe(
        self,
        sprite: Sprite,
        ort: tuple[float, float],
        winkel: float,
        groesse: float,
        helligkeit: float = 1.0,
        toenung: tuple[float, float, float] = (1, 1, 1),
        spiegeln: bool = False,
    ) -> None:
        """Setzt ein Sprite mit dem Stiel auf "ort". winkel im Bogenmaß, 0 wächst nach oben."""
        if spiegeln:
            sprite = sprite.gespiegelt()
        x, y = ort
        stiel_x, stiel_y = sprite.stiel
        hoehe, breite = self.deckung.shape
        reichweite = math.hypot(*sprite.deckung.shape) * groesse + 3
        x0, x1 = max(0, int(x - reichweite)), min(breite, int(x + reichweite))
        y0, y1 = max(0, int(y - reichweite)), min(hoehe, int(y + reichweite))
        if x1 <= x0 or y1 <= y0:
            return

        kosinus, sinus = math.cos(winkel) * groesse, math.sin(winkel) * groesse
        abbildung = np.float32(
            [
                [kosinus, -sinus, x - x0 - (kosinus * stiel_x - sinus * stiel_y)],
                [sinus, kosinus, y - y0 - (sinus * stiel_x + kosinus * stiel_y)],
            ]
        )

        def drehe(bild: np.ndarray) -> np.ndarray:
            # Vor starkem Verkleinern glätten, sonst flimmern Nadeln
            if groesse < 0.8:
                bild = cv2.GaussianBlur(bild, (0, 0), max(0.01, 0.32 / groesse - 0.2))
            return cv2.warpAffine(bild, abbildung, (x1 - x0, y1 - y0), flags=cv2.INTER_LINEAR)

        rohdeckung = drehe(sprite.deckung)
        # Mit Deckung gewichtet, damit der Hintergrund des Scans nicht einfärbt
        farbe = drehe(sprite.farbe * sprite.deckung[..., None])
        farbe = farbe / np.maximum(rohdeckung, 1e-3)[..., None]
        farbe = farbe * helligkeit * np.float32(toenung)
        normalen = _drehe_normalen(drehe(sprite.normalen), winkel)

        deckung = np.clip(rohdeckung * 1.15, 0, 1)
        anteil = deckung[..., None]
        feld = (slice(y0, y1), slice(x0, x1))
        self.farbe[feld] = self.farbe[feld] * (1 - anteil) + farbe * anteil
        self.normalen[feld] = self.normalen[feld] * (1 - anteil) + normalen * anteil
        self.deckung[feld] = self.deckung[feld] * (1 - deckung) + deckung

    def zeichne_ast(
        self,
        von: tuple[float, float],
        nach: tuple[float, float],
        dicke: float,
        farbe: tuple[int, int, int],
    ) -> None:
        """Linie, die zur Spitze hin dünner wird."""
        teile = 24
        for i in range(teile):
            t = i / teile
            a = tuple(int(von[j] + (nach[j] - von[j]) * t) for j in (0, 1))
            b = tuple(int(von[j] + (nach[j] - von[j]) * (t + 1 / teile)) for j in (0, 1))
            breite = max(1, int(dicke * (1 - 0.75 * t)))
            cv2.line(self.farbe, a, b, farbe, breite, cv2.LINE_AA)
            cv2.line(self.deckung, a, b, 1.0, breite, cv2.LINE_AA)

    def sichere(self, name: str) -> None:
        """Legt Farbe mit Deckung und Normalen ab."""
        belegt = self.deckung > 0.02
        farbe = self.farbe * belegt[..., None]
        gewicht = belegt.astype(np.float32)
        ergebnis = farbe.copy()
        gefuellt = gewicht.copy()
        # Farbe in durchsichtige Bereiche ziehen, damit Mipmaps keine Säume zeigen
        for radius in self.FARBRAENDER:
            weich = cv2.GaussianBlur(farbe, (0, 0), radius)
            weiches_gewicht = cv2.GaussianBlur(gewicht, (0, 0), radius)
            neu = (gefuellt < 0.5) & (weiches_gewicht > 0.004)
            ergebnis[neu] = weich[neu] / weiches_gewicht[neu][..., None]
            gefuellt[neu] = 1
        ergebnis[gefuellt < 0.5] = farbe[gewicht > 0].mean(0)
        ablage.sichere(name, np.dstack([ergebnis, self.deckung * 255]), 90)
        ablage.sichere(name + "_n", self.normalen, 92)


def _drehe_normalen(normalen: np.ndarray, winkel: float) -> np.ndarray:
    """Dreht die Richtungen in einer Normalentextur mit dem Bild mit."""
    nx, ny = normalen[..., 2] - 128, normalen[..., 1] - 128
    kosinus, sinus = math.cos(winkel), math.sin(winkel)
    gruen = 128 + (-nx * sinus + ny * kosinus)
    rot = 128 + (nx * kosinus + ny * sinus)
    return np.dstack([normalen[..., 0], gruen, rot])
