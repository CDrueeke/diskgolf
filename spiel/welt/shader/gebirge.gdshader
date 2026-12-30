// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
// Berge am Horizont: unten Wald, darüber Fels, oben Schnee.

uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;
uniform sampler2D fels_farbe : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fels_normalen : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float schneegrenze = 210.0;
uniform vec3 waldfarbe : source_color = vec3(0.10, 0.15, 0.08);

varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec3 normale = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float grob = texture(rauschen, ort.xz * 0.004).g;
	float fein = texture(rauschen, ort.xz * 0.02).b;
	// Steile Wände von der Seite bekleben, flache Hänge von oben
	vec2 uv = abs(normale.x) > abs(normale.z) ? ort.zy : ort.xy;
	uv = mix(uv, ort.xz, smoothstep(0.75, 0.85, normale.y));
	vec3 fels = texture(fels_farbe, uv * 0.0065).rgb * 0.6;
	fels += texture(fels_farbe, uv * 0.0017 + 0.3).rgb * 0.5;
	float waldgrenze = smoothstep(100.0, 170.0, ort.y + (grob - 0.5) * 90.0);
	vec3 farbe = mix(waldfarbe * (0.45 + fein), fels * 0.85, waldgrenze);
	// Schnee liegt oben und nur, wo es nicht zu steil ist
	float hoch = smoothstep(-15.0, 15.0, ort.y - schneegrenze + (grob - 0.5) * 110.0);
	float halt = normale.y + (fein - 0.5) * 0.1 + (dot(fels, vec3(0.33)) - 0.3) * 0.5;
	float schnee = hoch * smoothstep(0.45, 0.62, halt);
	ALBEDO = mix(farbe, vec3(0.86, 0.89, 0.93), schnee);
	ROUGHNESS = 0.92;
	SPECULAR = 0.15;
	NORMAL_MAP = mix(texture(fels_normalen, uv * 0.0065).rgb, vec3(0.5, 0.5, 1.0), schnee * 0.7);
	NORMAL_MAP_DEPTH = 1.4;
}
