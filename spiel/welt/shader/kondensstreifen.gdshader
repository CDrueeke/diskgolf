// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Kondensstreifen, der hinter dem Flugzeug länger wird und ausläuft.

uniform float laenge = 0.0; // sichtbarer Anteil, 0 bis 1

void fragment() {
	float quer = 1.0 - abs(UV.x * 2.0 - 1.0);
	ALBEDO = vec3(1.0);
	ALPHA = 0.62 * smoothstep(0.0, 0.8, quer) * smoothstep(1.0, 0.35, UV.y / max(laenge, 0.001));
}
