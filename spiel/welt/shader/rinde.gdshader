// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
// Rinde der Fichten. Kahle Äste weichen der freien Sicht, der Stamm bleibt immer stehen.

#include "sicht.gdshaderinc"

uniform sampler2D farbe_textur : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D normalen_textur : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 toenung : source_color = vec3(1.0);
uniform float relief = 1.0;
uniform float stammbereich = 0.5; // so weit um die Mitte gehört alles zum Stamm, in Metern

varying float mittenabstand;

void vertex() {
	mittenabstand = length(VERTEX.xz);
}

void fragment() {
	bool ist_ast = mittenabstand > stammbereich;
	if (!IN_SHADOW_PASS && ist_ast && stoert_sicht(VERTEX, VIEW_MATRIX, FRAGCOORD.xy, true)) {
		discard;
	}
	ALBEDO = texture(farbe_textur, UV).rgb * toenung;
	ROUGHNESS = 0.95;
	SPECULAR = 0.3;
	NORMAL_MAP = texture(normalen_textur, UV).rgb;
	NORMAL_MAP_DEPTH = relief;
}
