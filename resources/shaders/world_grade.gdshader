shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float daylight_warmth = 1.0;
uniform float dusk_factor = 0.0;

void fragment() {
	vec4 src = texture(screen_texture, SCREEN_UV);
	vec3 c = src.rgb;

	// Lightweight 4-neighbor soft highlight glow for blossoms, water glints & warm lanterns
	vec2 px = SCREEN_PIXEL_SIZE * 2.5;
	vec3 n0 = texture(screen_texture, clamp(SCREEN_UV + vec2(px.x, 0.0), vec2(0.0), vec2(1.0))).rgb;
	vec3 n1 = texture(screen_texture, clamp(SCREEN_UV - vec2(px.x, 0.0), vec2(0.0), vec2(1.0))).rgb;
	vec3 n2 = texture(screen_texture, clamp(SCREEN_UV + vec2(0.0, px.y), vec2(0.0), vec2(1.0))).rgb;
	vec3 n3 = texture(screen_texture, clamp(SCREEN_UV - vec2(0.0, px.y), vec2(0.0), vec2(1.0))).rgb;
	vec3 avg_n = (n0 + n1 + n2 + n3) * 0.25;
	float hi_mask = smoothstep(0.72, 0.95, dot(avg_n, vec3(0.299, 0.587, 0.114)));
	c += avg_n * hi_mask * 0.065;

	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(luma), c, 1.06);
	c = (c - 0.5) * 1.03 + 0.5;

	// Directional upper-left sunlight warmth + dusk golden-rose atmosphere
	float sun_beam = clamp(1.0 - (SCREEN_UV.x * 0.55 + SCREEN_UV.y * 0.45), 0.0, 1.0);
	c += vec3(0.038, 0.022, -0.008) * sun_beam * daylight_warmth;
	c += vec3(0.042, 0.012, -0.014) * dusk_factor;

	float v = smoothstep(0.44, 0.96, distance(SCREEN_UV, vec2(0.5)));
	c *= 1.0 - 0.11 * v;
	COLOR = vec4(clamp(c, vec3(0.0), vec3(1.0)), src.a);
}
