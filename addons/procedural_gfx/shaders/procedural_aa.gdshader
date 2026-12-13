shader_type canvas_item;

uniform vec4 fill_color : source_color = vec4(0.95, 0.95, 0.98, 1.0);
uniform vec4 border_color : source_color = vec4(0.2, 0.6, 1.0, 1.0);
uniform float border_width : hint_range(0.0, 0.2) = 0.02;
uniform float corner_radius : hint_range(0.0, 0.5) = 0.12;
uniform float aa_softness : hint_range(0.5, 2.5) = 1.0;

float sd_round_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = UV - vec2(0.5);
	float dist = sd_round_box(p, vec2(0.46), corner_radius);

	float px_width = fwidth(dist) * aa_softness;
	float outer_alpha = 1.0 - smoothstep(-px_width, px_width, dist);

	float inner_mask = 1.0 - smoothstep(-border_width - px_width, -border_width + px_width, dist);
	vec4 col = mix(border_color, fill_color, inner_mask);

	COLOR = vec4(col.rgb, col.a * outer_alpha);
}
