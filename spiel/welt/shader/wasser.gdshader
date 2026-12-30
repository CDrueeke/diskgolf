// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
// Seeoberfläche. Die Spiegelung kommt aus der Spiegelsonde in welt.gd.

#include "wind.gdshaderinc"

uniform sampler2D wellen : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tiefe : source_color = vec3(0.02, 0.05, 0.05);
uniform float rauheit = 0.04;
uniform float wellenhoehe = 0.22;

varying vec3 welt;

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Drei Wellenmuster: grob und fein wandernd, dazu ein großes, ruhendes
	vec2 zug = wind_richtung * TIME;
	vec3 n = texture(wellen, welt.xz * 0.05 - zug * 0.012).rgb * 0.5;
	n += texture(wellen, welt.zx * 0.13 + 0.3 - zug.yx * 0.021).rgb * 0.35;
	n += texture(wellen, welt.xz * 0.012).rgb * 0.15;
	// In der Ferne glatter und matter, sonst glitzert das Wasser unruhig
	float ferne = smoothstep(8.0, 70.0, length(VERTEX));
	ALBEDO = tiefe;
	ROUGHNESS = mix(rauheit, 0.16, ferne);
	SPECULAR = 0.6;
	METALLIC = 0.0;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = wellenhoehe * (1.0 - 0.75 * ferne) * (0.6 + 0.4 * wind_staerke);
}
