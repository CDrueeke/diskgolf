// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 CDrueeke
shader_type spatial;
render_mode world_vertex_coords;
// Kettenglieder des Korbs. Nach einem Treffer schwingen sie aus.

uniform vec3 stoss = vec3(0.0); // Richtung und Stärke des Ausschlags in Metern
uniform float zeit = 0.0;

void vertex() {
	// Jedes Glied schwingt etwas versetzt
	float phase = dot(NODE_POSITION_WORLD - VERTEX, vec3(31.0, 0.0, 47.0));
	vec3 klirren = vec3(sin(phase), 0.0, cos(phase)) * length(stoss) * 0.35;
	VERTEX += stoss * sin(zeit * 21.0 + phase * 0.35) + klirren * sin(zeit * 33.0 + phase);
}

void fragment() {
	ALBEDO = vec3(0.72, 0.73, 0.74);
	METALLIC = 1.0;
	ROUGHNESS = 0.28;
}
