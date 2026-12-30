# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke

"""Erzeugt alle Geräusche des Spiels. Es sind keine Aufnahmen darunter.

Aufruf: python3 toene.py

Die Reihenfolge der Aufrufe in erzeuge_alle() bestimmt den Zufall. Wer sie ändert, bekommt
andere, aber gleichwertige Klänge.
"""

import wave

import numpy as np

import ablage

RATE = 44100
# Obertöne einer Metallstange: Vielfaches des Grundtons und Lautstärke
STANGENTOENE = ((1, 1), (2.76, 0.6), (5.4, 0.35), (8.9, 0.18))

zufall = np.random.default_rng(3)


def sichere(name: str, klang: np.ndarray, spitze: float = 0.85) -> None:
    """Schreibt ton/<name>.wav. spitze: größter Ausschlag, 0 bis 1."""
    klang = klang / np.abs(klang).max() * spitze
    with wave.open(str(ablage.TOENE / f"{name}.wav"), "wb") as datei:
        datei.setnchannels(1)
        datei.setsampwidth(2)
        datei.setframerate(RATE)
        datei.writeframes((klang * 32767).astype("<i2").tobytes())


def zeit(sekunden: float) -> np.ndarray:
    return np.arange(int(RATE * sekunden)) / RATE


def sinus(phase: np.ndarray) -> np.ndarray:
    """phase in ganzen Schwingungen."""
    return np.sin(2 * np.pi * phase)


def rauschen(laenge: int, von: float, bis: float) -> np.ndarray:
    """Rauschen zwischen zwei Frequenzen in Hertz."""
    spektrum = np.fft.rfft(zufall.standard_normal(laenge))
    frequenz = np.fft.rfftfreq(laenge, 1 / RATE)
    hochpass = 1 / (1 + (von / np.maximum(frequenz, 1)) ** 4)
    return np.fft.irfft(spektrum * (hochpass / (1 + (frequenz / bis) ** 4)), laenge)


def metall(frequenz: float, daempfung: float, sekunden: float) -> np.ndarray:
    """Angeschlagenes Metall. Hohe Obertöne verklingen schneller."""
    t = zeit(sekunden)
    klang = 0
    for vielfaches, staerke in STANGENTOENE:
        phase = 2 * np.pi * frequenz * vielfaches * t + zufall.uniform(0, 6)
        klang = klang + np.sin(phase) * staerke * np.exp(-t * daempfung * (1 + vielfaches * 0.3))
    return klang


def kettenrasseln(schlaege: int, sekunden: float, streuung: float) -> np.ndarray:
    klang = np.zeros(int(RATE * sekunden))
    for _ in range(schlaege):
        beginn = int(RATE * min(sekunden - 0.35, zufall.exponential(streuung)))
        glied = metall(zufall.uniform(1500, 4200), zufall.uniform(14, 38), 0.33)
        glied = glied * zufall.uniform(0.2, 1) * np.exp(-beginn / RATE * 1.6)
        klang[beginn : beginn + len(glied)] += glied
    return klang


def schleife(klang: np.ndarray, blende: int) -> np.ndarray:
    """Blendet das Ende über den Anfang, damit der Klang nahtlos wiederholt werden kann."""
    anteil = np.linspace(0, 1, blende)
    klang = klang.copy()
    klang[:blende] = klang[:blende] * np.sqrt(anteil) + klang[-blende:] * np.sqrt(1 - anteil)
    return klang[:-blende]


def vogelstimmen(laenge: int) -> np.ndarray:
    klang = np.zeros(laenge)
    for _ in range(17):
        beginn = int(RATE * zufall.uniform(1.2, 18.5))
        grundton = zufall.uniform(2600, 4800)
        lautstaerke = zufall.uniform(0.04, 0.2)
        for _ in range(zufall.integers(2, 7)):
            t = zeit(zufall.uniform(0.05, 0.13))
            frequenz = grundton * (1 + zufall.uniform(-0.12, 0.12))
            # Der Ton gleitet nach oben oder unten
            ruf = sinus(frequenz * t + zufall.uniform(-4000, 4000) * t * t)
            ruf = ruf * np.sin(np.pi * t / t[-1]) ** 2 * lautstaerke
            klang[beginn : beginn + len(ruf)] += ruf
            beginn += int(RATE * zufall.uniform(0.09, 0.2))
    return klang


def erzeuge_alle() -> None:
    sichere("kette", kettenrasseln(150, 1.9, 0.33))
    sichere("kette_leicht", kettenrasseln(40, 1.1, 0.16), 0.6)

    t = zeit(0.5)
    klang = metall(410, 9, 0.5) + metall(655, 12, 0.5) * 0.6
    sichere("band", klang + rauschen(len(t), 200, 3000) * np.exp(-t * 60) * 2)

    t = zeit(0.35)
    klang = sinus((95 - 90 * t) * t) * np.exp(-t * 22)
    sichere("boden", klang + rauschen(len(t), 150, 1400) * np.exp(-t * 38) * 0.8, 0.7)

    t = zeit(0.4)
    klang = (sinus(310 * t) + 0.6 * sinus(735 * t)) * np.exp(-t * 34)
    sichere("holz", klang + rauschen(len(t), 300, 3500) * np.exp(-t * 70))

    t = zeit(0.6)
    rascheln = 0.5 + 0.5 * np.abs(np.sin(t * 70))
    sichere("laub", rauschen(len(t), 1800, 8500) * np.exp(-t * 7) * rascheln, 0.55)

    t = zeit(1.2)
    klang = rauschen(len(t), 250, 2600) * np.exp(-t * 5) * np.minimum(1, t * 90)
    sichere("platsch", klang + 0.4 * sinus((260 + 500 * t) * t) * np.exp(-t * 9))

    t = zeit(0.35)
    sichere("wurf", rauschen(len(t), 350, 2400) * np.sin(np.pi * t / 0.35) ** 2, 0.5)

    t = zeit(2.5)
    klang = rauschen(len(t), 260, 1100) * (1 + 0.35 * sinus(11 * t))
    sichere("surren", schleife(klang, RATE // 4), 0.5)

    t = zeit(21)
    schwankung = 0.55 + 0.3 * sinus(t / 9.3) + 0.15 * sinus(t / 3.7)
    wind = rauschen(len(t), 90, 620) * schwankung
    klang = wind / np.abs(wind).max() * 0.5 + vogelstimmen(len(t))
    sichere("natur", schleife(klang, RATE), 0.45)


if __name__ == "__main__":
    erzeuge_alle()
