shader_type canvas_item;
render_mode unshaded;

uniform bool mill;
uniform float seconds;
uniform float wet;
uniform float night;
uniform bool open;
uniform float turn;

const vec2 size = vec2(320.0, 192.0);

// Sample only the rigid wheel. The axle, load-bearing post and stone stay fixed.
void wheel(vec2 p, inout vec3 base, inout vec2 uv) {
	vec2 d = p - vec2(160.1, 35.65);
	float radius = length(d);
	if (radius < 6.45 || radius > 29.0 || p.y >= 55.5) {
		return;
	}
	float c = cos(turn);
	float s = sin(turn);
	vec2 q = mat2(vec2(c, -s), vec2(s, c)) * d;
	float spoke = min(min(abs(q.x), abs(q.y)), abs(abs(q.x) - abs(q.y)) * 0.707);
	if (radius < 23.5 && spoke > 2.95) {
		// Recessed planks seen between moving spokes.
		float joint = smoothstep(0.0, 0.7, mod(d.y, 6.3));
		base = mix(vec3(0.12, 0.065, 0.065), vec3(0.31, 0.175, 0.12), joint * (0.9 - radius / 70.0));
		return;
	}
	// Reuse the upper semicircle so the shaft never spins through the rim.
	q.y = -abs(q.y);
	uv = (q + vec2(160.1, 35.65)) / size;
}

void fragment() {
	vec2 p = UV * size;
	vec3 col = COLOR.rgb;
	if (mill) {
		vec2 uv = UV;
		wheel(p, col, uv);
		if (uv != UV) {
			col = texture(TEXTURE, uv).rgb;
		}
	}
	vec2 win = mill ? vec2(69.4, 27.0) : vec2(111.0, 32.0);
	if (p.x > 160.0) {
		win.x = mill ? 251.2 : 215.6;
	}
	vec2 d = p - win;
	float width = mill ? 15.6 : 8.1 + 7.7 * smoothstep(-17.0, 2.0, d.y);
	float edge = max(abs(d.x) / width, abs(d.y) / (mill ? 12.6 : 17.2));
	if (edge < 1.0) {
		float glass = smoothstep(0.34, 0.62, max(col.b, col.g));
		vec3 sky = mix(col, col * vec3(0.42, 0.61, 0.8) + vec3(0.05, 0.085, 0.13), wet);
		sky = mix(sky, sky * vec3(0.1, 0.16, 0.38), night);
		float seed = floor(p.x * 0.6);
		float drop = mod(p.y - seconds * (16.0 + mod(seed, 5.0)) + seed * 23.5, 31.0);
		sky += vec3(0.27) * wet * step(fract(p.x * 0.6), 0.21) * step(drop, 2.7);
		float pane = glass * (1.0 - smoothstep(0.87, 1.0, edge));
		col = mix(col, sky, pane);
	}
	if (p.y > 83.0 && p.y < 116.0 && abs(p.x - 160.0) > 65.0) {
		// Restore wood grain beneath the baked-in sunshafts on overcast days.
		float shaft = smoothstep(0.52, 0.68, col.g);
		vec3 plank = texture(TEXTURE, UV + vec2(0.0, 28.0 / size.y)).rgb;
		col = mix(col, plank, max(night, wet) * shaft);
	}
	col *= mix(vec3(1.0), vec3(0.84, 0.86, 0.94), wet);
	col *= mix(vec3(1.0), vec3(0.47, 0.46, 0.59), night);
	float dist = mill ? length(vec2(abs(p.x - 160.0) - 63.0, p.y - 30.0)) : length(p - vec2(278.0, 51.0));
	float flicker = 0.91 + 0.06 * sin(6.0 * seconds) + 0.03 * sin(13.0 * seconds);
	if (mill || open) {
		float light = 1.0 - smoothstep(2.0, 36.0, dist);
		col += vec3(1.0, 0.52, 0.16) * light * (0.2 + 0.43 * night) * flicker;
	} else {
		col *= mix(vec3(0.27, 0.18, 0.22), vec3(1.0), smoothstep(8.0, 14.0, dist));
	}
	COLOR = vec4(col, COLOR.a);
}
