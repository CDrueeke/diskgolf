// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
// Freie Sicht im Wald: Laub dicht vor der Kamera und zwischen Kamera und Scheibe entfällt.
// Die Werte setzt die Kamera, siehe Kamera._halte_sicht_frei(). Bei 0 bleibt alles stehen.
global uniform float sicht_radius; // so weit um die Kamera ist die Sicht frei
global uniform vec3 sicht_ziel; // Ort der fliegenden Scheibe
global uniform float sicht_breite; // so weit um die Linie zur Scheibe ist die Sicht frei

// ort: Punkt relativ zur Kamera. Pflanzen am Boden weichen nur der Linie zur Scheibe.
bool stoert_sicht(vec3 ort, mat4 ansicht, vec2 bildpunkt, bool ist_baum) {
	vec3 linie = (ansicht * vec4(sicht_ziel, 1.0)).xyz;
	float anteil = clamp(dot(ort, linie) / max(dot(linie, linie), 1e-4), 0.0, 1.0);
	float abstand = length(ort - linie * anteil) / max(sicht_breite, 1e-4);
	if (ist_baum) {
		abstand = min(abstand, length(ort) / max(sicht_radius, 1e-4));
	}
	// Am Rand löst sich das Laub in feine Punkte auf, statt hart zu enden
	float koernung = fract(52.9829189 * fract(dot(bildpunkt, vec2(0.06711056, 0.00583715))));
	return abstand < 0.75 + 0.25 * koernung;
}
