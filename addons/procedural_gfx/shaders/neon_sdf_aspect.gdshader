shader_type canvas_item;

uniform vec2 size_px = vec2(256.0, 256.0);
uniform vec4 neon_color : source_color = vec4(0.15, 0.95, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(0.88, 1.0, 1.0, 1.0);

uniform float margin_px : hint_range(0.0, 120.0) = 24.0;
uniform float corner_radius_px : hint_range(0.0, 120.0) = 16.0;
uniform float line_thickness_px : hint_range(1.0, 20.0) = 3.0;
uniform float glow_size_px : hint_range(1.0, 140.0) = 28.0;
uniform float glow_intensity : hint_range(0.0, 3.0) = 1.35;
uniform float aa_px : hint_range(0.5, 3.0) = 1.15;

float sd_round_box_px(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = (UV - 0.5) * size_px;

	vec2 half_extents = max(size_px * 0.5 - vec2(margin_px), vec2(4.0));
	float r = clamp(corner_radius_px, 0.0, min(half_extents.x, half_extents.y));

	float sdf = sd_round_box_px(p, half_extents, r);
	float d = abs(sdf);

	float edge_aa = max(fwidth(d) * aa_px, aa_px * 0.6);

	float half_line = line_thickness_px * 0.5;
	float half_core = half_line * 0.45;

	float core_mask = 1.0 - smoothstep(half_core - edge_aa * 0.5, half_core + edge_aa * 0.5, d);
	float tube_mask = 1.0 - smoothstep(half_line - edge_aa, half_line + edge_aa, d);

	float dist_from_tube = max(d - half_line, 0.0);
	float glow = exp(-dist_from_tube / max(glow_size_px, 1.0)) * glow_intensity;

	vec3 col = neon_color.rgb * glow;
	col = mix(col, neon_color.rgb * 1.35, tube_mask);
	col = mix(col, core_color.rgb, core_mask);

	float alpha = clamp(max(glow * 0.75, tube_mask), 0.0, 1.0);
	COLOR = vec4(col, alpha);
}
