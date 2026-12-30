// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
// Boden aus gescannten Flächen. COLOR: r gemäht, g Waldboden, b Kies.

uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D wiese_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D wiese_normalen : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D halme_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D laub_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D laub_normalen : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nadeln_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nadeln_normalen : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D kies_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D kies_normalen : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fels_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 gruen : source_color = vec3(0.17, 0.32, 0.08);
uniform vec3 trocken : source_color = vec3(0.45, 0.42, 0.2);

varying vec3 ort;
varying vec4 art;

void vertex() {
	ort = VERTEX;
	art = COLOR;
}

void fragment() {
	// Zwei verdrehte Maßstäbe je Fläche, damit sich kein Muster wiederholt
	vec2 uv = ort.xz * 0.5;
	vec2 uv_gross = mat2(vec2(0.83, 0.56), vec2(-0.56, 0.83)) * ort.xz * 0.19 + 0.37;
	vec3 grob = texture(rauschen, ort.xz * 0.013).rgb;
	vec3 fein = texture(rauschen, ort.xz * 0.11).rgb;
	float wahl = smoothstep(0.42, 0.58, fein.r * 0.6 + grob.g * 0.4);

	// Wiese: Struktur aus den Scans, Farbton überwiegend aus gruen und trocken
	vec3 wiese = mix(texture(wiese_farbe, uv).rgb, texture(wiese_farbe, uv_gross * 1.7).rgb, wahl);
	float ferne = smoothstep(15.0, 70.0, -VERTEX.z);
	wiese = mix(wiese, texture(wiese_farbe, uv_gross).rgb, ferne * 0.6);
	vec3 halme = texture(halme_farbe, uv * 0.9 + 0.2).rgb * 1.7;
	float halmanteil = smoothstep(0.5, 0.66, grob.g * 0.5 + fein.g * 0.5) * 0.55 * (1.0 - art.r);
	vec3 scan = mix(wiese, halme, halmanteil);
	float helligkeit = dot(scan, vec3(0.3, 0.5, 0.2));
	float maehstreifen = smoothstep(-0.15, 0.15, sin((ort.x + ort.z * 0.25) * 1.6)) * 0.13 * art.r;
	float trockenheit = clamp((grob.r - 0.42) * 1.5 + (fein.g - 0.5) * 0.8, 0.0, 0.7);
	vec3 ton = mix(gruen, trocken, trockenheit) * helligkeit * 3.1;
	vec3 farbe = mix(scan * vec3(0.66, 0.95, 0.48), ton, 0.62) * (0.93 + maehstreifen);
	vec3 normale = mix(
		texture(wiese_normalen, uv).rgb, texture(wiese_normalen, uv_gross * 1.7).rgb, wahl);

	// Waldboden aus Laub und Nadeln
	float wald = art.g * 1.5 + (fein.g - 0.5) * 1.6 + (helligkeit - 0.25) * 0.8 - 0.25;
	wald = clamp(wald, 0.0, 1.0);
	if (wald > 0.01) {
		float mischung = smoothstep(0.4, 0.6, grob.b * 0.3 + fein.r * 0.7);
		vec3 laub = texture(laub_farbe, uv).rgb * 0.62;
		vec3 nadeln = texture(nadeln_farbe, uv * 1.25).rgb * 1.1;
		farbe = mix(farbe, mix(laub, nadeln, mischung), wald);
		vec3 n = mix(texture(laub_normalen, uv).rgb, texture(nadeln_normalen, uv * 1.25).rgb, mischung);
		normale = mix(normale, n, wald);
	}

	// Kies am Ufer und um den Abschlag
	float kies = art.b + (fein.g - 0.5) * 0.4 + (helligkeit - 0.25) * 0.6;
	kies = smoothstep(0.35, 0.65, kies);
	if (kies > 0.01) {
		farbe = mix(farbe, texture(kies_farbe, uv * 1.4).rgb * 0.95, kies);
		normale = mix(normale, texture(kies_normalen, uv * 1.4).rgb, kies);
	}

	// Fels an steilen Stellen
	vec3 normale_welt = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float fels = smoothstep(0.36, 0.5, (1.0 - normale_welt.y) + (fein.g - 0.5) * 0.25);
	farbe = mix(farbe, texture(fels_farbe, ort.xz * 0.3 + ort.y * 0.2).rgb * 0.8, fels);

	ALBEDO = farbe;
	ROUGHNESS = 0.93;
	SPECULAR = 0.2;
	NORMAL_MAP = normale;
	NORMAL_MAP_DEPTH = 1.1;
}
