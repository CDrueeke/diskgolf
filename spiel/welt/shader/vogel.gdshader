// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
render_mode cull_disabled;
// Vogel mit schlagenden Flügeln. COLOR.r: Abstand vom Rumpf, 1 an der Flügelspitze.

uniform float schlag = 6.0; // Flügelschläge je Sekunde, mal zwei
uniform float halbe_spannweite = 0.3;
uniform float segelt = 0.0; // 1: schlägt nur zeitweise
uniform float phase = 0.0;

void vertex() {
	float t = TIME * schlag + phase;
	float antrieb = mix(1.0, smoothstep(0.75, 1.0, sin(TIME * 0.31 + phase)), segelt);
	float a = COLOR.r;
	float fluegelschlag = a * sin(t * 6.283 * 0.5) * 0.6 * antrieb;
	// Beim Segeln stehen die Flügelspitzen höher
	float woelbung = a * a * (0.16 + 0.2 * (1.0 - antrieb));
	VERTEX.y += halbe_spannweite * (fluegelschlag + woelbung);
}

void fragment() {
	ALBEDO = mix(vec3(0.05, 0.045, 0.04), vec3(0.11, 0.1, 0.09), COLOR.r);
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
}
