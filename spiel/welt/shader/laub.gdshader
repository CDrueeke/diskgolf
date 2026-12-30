// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
render_mode cull_disabled;
// Laub, Nadeln und Pflanzen auf Karten mit ausgeschnittener Textur.
// COLOR.r: Umgebungslicht. INSTANCE_CUSTOM: x Farbton, w Bildauswahl bei mehreren Feldern.

#include "wind.gdshaderinc"
#include "sicht.gdshaderinc"

uniform sampler2D farbe_textur : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D normalen_textur : repeat_disable, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec3 toenung : source_color = vec3(1.0);
uniform float durchscheinen = 0.6; // Licht von hinten
uniform float relief = 0.8; // Stärke der Normalentextur
uniform float verdeckung = 1.0; // 1: Umgebungslicht aus COLOR.r, 0: Pflanze am Boden
uniform float felder = 1.0; // Grasbüschel: Anzahl der Bilder nebeneinander
uniform float wind = 0.0; // Ausschlag im Wind

varying flat vec4 zufall;
varying vec3 normale_netz;

void vertex() {
	zufall = INSTANCE_CUSTOM;
	normale_netz = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (felder > 1.0) {
		UV.x = (UV.x * 0.98 + 0.01 + floor(zufall.w * felder * 0.999)) / felder;
	}
	vec3 welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float boe = 0.65 + 0.35 * sin(TIME * 0.55 - dot(welt.xz, wind_richtung) * 0.09);
	float schwanken = 0.8 + sin(TIME * 1.3 + welt.x * 0.35 + welt.z * 0.2);
	float zittern = 0.5 * sin(TIME * 3.1 + welt.x * 1.7 + welt.y);
	// Bäume schwanken nach oben stärker, Grasbüschel an der Spitze ihrer Karte
	float hebel = felder > 1.0 ? 1.0 - UV.y : clamp(VERTEX.y * 0.1, 0.0, 1.0);
	float ausschlag = wind * wind_staerke * boe * (schwanken + zittern) * hebel;
	VERTEX.xz += wind_im_modell(MODEL_MATRIX) * ausschlag;
}

void fragment() {
	if (!IN_SHADOW_PASS && stoert_sicht(VERTEX, VIEW_MATRIX, FRAGCOORD.xy, verdeckung > 0.5)) {
		discard;
	}
	vec4 bild = texture(farbe_textur, UV);
	vec2 groesse = vec2(textureSize(farbe_textur, 0));
	vec2 dx = dFdx(UV * groesse);
	vec2 dy = dFdy(UV * groesse);
	float mip = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	// In der Ferne die Deckung anheben, sonst werden die Kronen durchsichtig
	ALPHA = clamp(bild.a * (1.0 + mip * 0.2), 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * groesse;

	float licht = mix(1.0, clamp(COLOR.r, 0.0, 1.0), verdeckung);
	vec3 farbton = mix(vec3(0.82, 0.9, 0.82), vec3(1.16, 1.06, 0.9), zufall.x);
	vec3 farbe = bild.rgb * toenung * farbton * mix(0.42, 1.0, licht);

	// Tangentenraum aus den Ableitungen, die Astkarten bringen keine Tangenten mit
	vec3 px = dFdx(VERTEX);
	vec3 py = dFdy(VERTEX);
	vec2 ux = dFdx(UV);
	vec2 uy = dFdy(UV);
	float drehsinn = sign(ux.x * uy.y - ux.y * uy.x);
	vec3 tangente = (px * uy.y - py * ux.y) * drehsinn;
	vec3 bitangente = (py * ux.x - px * uy.x) * drehsinn;
	tangente /= max(length(tangente), 1e-6);
	bitangente /= max(length(bitangente), 1e-6);
	vec2 n = texture(normalen_textur, UV).xy * 2.0 - 1.0;
	float naehe = clamp(1.0 - mip * 0.3, 0.0, 1.0);

	// Kronen behalten außen wie innen die gewölbte Normale des Netzes
	float seite = verdeckung < 0.5 && !FRONT_FACING ? -1.0 : 1.0;
	vec3 normale = normalize(normale_netz) * seite;

	ALBEDO = farbe;
	ROUGHNESS = 0.68;
	SPECULAR = 0.16;
	NORMAL = normalize(normale + (tangente * n.x - bitangente * n.y) * relief * naehe);
	BACKLIGHT = farbe * durchscheinen;
	AO = licht;
	AO_LIGHT_AFFECT = 0.5;
}
