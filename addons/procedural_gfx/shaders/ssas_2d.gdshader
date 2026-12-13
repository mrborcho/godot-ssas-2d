shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float softness : hint_range(0.0, 2.0) = 0.65;
uniform float sharpen : hint_range(0.0, 1.0) = 0.25;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * softness;
	vec3 center = texture(screen_texture, SCREEN_UV).rgb;

	vec3 n = texture(screen_texture, SCREEN_UV + vec2(0.0, -px.y)).rgb;
	vec3 s = texture(screen_texture, SCREEN_UV + vec2(0.0,  px.y)).rgb;
	vec3 e = texture(screen_texture, SCREEN_UV + vec2( px.x, 0.0)).rgb;
	vec3 w = texture(screen_texture, SCREEN_UV + vec2(-px.x, 0.0)).rgb;

	float c_l = luma(center);
	float edge = max(
		max(abs(c_l - luma(n)), abs(c_l - luma(s))),
		max(abs(c_l - luma(e)), abs(c_l - luma(w)))
	);

	float mask = smoothstep(0.04, 0.28, edge);
	vec3 avg = (n + s + e + w) * 0.25;
	vec3 smoothed = mix(center, avg, mask * clamp(softness, 0.0, 1.0));

	vec3 sharpened = smoothed + (smoothed - avg) * sharpen;
	COLOR = vec4(sharpened, 1.0);
}
