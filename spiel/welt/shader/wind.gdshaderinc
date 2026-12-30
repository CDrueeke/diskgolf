// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
// Gemeinsame Windfunktionen für Gras, Laub und Wasser.
// Beide Werte setzt das Spiel vor jedem Wurf, siehe Wind.bewege_pflanzen().
global uniform float wind_staerke;
global uniform vec2 wind_richtung;

// Windrichtung im Koordinatensystem eines Modells, als Einheitsvektor im Grundriss.
vec2 wind_im_modell(mat4 modell) {
	vec3 welt = vec3(wind_richtung.x, 0.0, wind_richtung.y);
	return normalize((transpose(mat3(modell)) * welt).xz + 1e-5);
}
