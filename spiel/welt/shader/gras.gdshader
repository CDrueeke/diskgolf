// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
render_mode cull_disabled;
// Einzelne Grashalme. UV.y: 0 am Fuß, 1 an der Spitze.
// INSTANCE_CUSTOM: x Trockenheit, y Unordnung, z Helligkeit.

#include "wind.gdshaderinc"

uniform vec3 fuss : source_color = vec3(0.10, 0.15, 0.04);
uniform vec3 spitze : source_color = vec3(0.34, 0.47, 0.15);
uniform vec3 trocken : source_color = vec3(0.66, 0.58, 0.32);
uniform float biegung = 0.03; // Ausschlag im Wind in Metern
uniform float licht_unten = 0.35; // Umgebungslicht am Fuß

varying float hoehe;
varying vec4 zufall;
varying vec3 oben;

void vertex() {
	hoehe = UV.y;
	zufall = INSTANCE_CUSTOM;
	vec3 welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h2 = hoehe * hoehe;
	VERTEX.x += sin(welt.x * 0.7 + welt.z * 0.4) * 0.10 * h2 * zufall.y;
	// Böen laufen als Wellen über die Wiese, dazu zittert jeder Halm
	float boe = 0.5 + 0.5 * sin(TIME * 1.1 - dot(welt.xz, wind_richtung) * 0.45);
	float zittern = 0.3 * sin(TIME * 4.0 + welt.x * 3.0 + welt.z * 2.0);
	VERTEX.xz += wind_im_modell(MODEL_MATRIX) * h2 * wind_staerke * biegung * (0.4 + boe + zittern);
	oben = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}

void fragment() {
	float h = clamp(hoehe, 0.0, 1.0);
	vec4 z = clamp(zufall, 0.0, 1.0);
	vec3 farbe = mix(fuss, mix(spitze, trocken, z.x), h) * (0.75 + 0.5 * z.z);
	ALBEDO = farbe;
	ROUGHNESS = 0.95;
	SPECULAR = 0.08;
	// Überwiegend nach oben gerichtet, damit die Wiese gleichmäßig beleuchtet ist
	NORMAL = normalize(mix(NORMAL, oben, 0.75));
	BACKLIGHT = farbe * 0.55;
	AO = mix(licht_unten, 1.0, h);
	AO_LIGHT_AFFECT = 0.6;
}
