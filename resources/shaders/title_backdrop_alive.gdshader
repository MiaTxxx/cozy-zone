shader_type canvas_item;

uniform float anim_time = 0.0;
uniform float w_spring = 1.0;
uniform float w_summer = 0.0;
uniform float w_autumn = 0.0;
uniform float w_winter = 0.0;

void fragment() {
	vec2 center = vec2(0.5, 0.5);
	float zoom = 0.962 - 0.010 * sin(anim_time * 0.35);
	vec2 pan = vec2(sin(anim_time * 0.28) * 0.013, cos(anim_time * 0.21) * 0.008);
	vec2 uv = (UV - center) * zoom + center + pan;

	// Quantized pixel coordinate helper matching 480x270 source art
	vec2 px_grid = vec2(480.0, 270.0);
	vec4 probe = texture(TEXTURE, uv);

	// 1. Cherry blossom canopy & foreground meadow gentle breeze sway
	bool in_right_cherry = (uv.x > 0.72 && uv.y < 0.46) && (probe.r > probe.g + 0.05);
	bool in_mid_cherry = (uv.x > 0.45 && uv.x < 0.63 && uv.y > 0.24 && uv.y < 0.52) && (probe.r > probe.g + 0.05);
	bool in_meadow_foliage = (uv.y > 0.73) && (probe.g > probe.b + 0.04) && (probe.g > probe.r * 0.88);

	vec2 sample_uv = uv;
	if (in_right_cherry || in_mid_cherry) {
		float sway = sin(anim_time * 1.65 + uv.y * 18.0 + uv.x * 9.0) * (1.15 / px_grid.x);
		float lift = cos(anim_time * 1.25 + uv.x * 14.0) * (0.55 / px_grid.y);
		sample_uv += vec2(sway, lift);
	} else if (in_meadow_foliage) {
		float grass_wave = sin(anim_time * 1.9 + uv.x * 22.0 + uv.y * 8.0) * (0.95 / px_grid.x);
		sample_uv.x += grass_wave * smoothstep(0.73, 0.95, uv.y);
	}

	// 2. Flowing waterfall & stream ripples
	bool in_river_box = (uv.x > 0.08 && uv.x < 0.64 && uv.y > 0.60);
	bool is_water = in_river_box && (probe.b > probe.r + 0.03 && probe.g > probe.r - 0.02);
	bool in_waterfall = is_water && (uv.x > 0.155 && uv.x < 0.258 && uv.y > 0.675 && uv.y < 0.775);

	if (in_waterfall) {
		float fall_shift = fract(anim_time * 1.35 + uv.x * 11.0);
		sample_uv.y -= (sin(fall_shift * 6.28318) * 0.85) / px_grid.y;
	} else if (is_water) {
		float ripple = sin(anim_time * 2.8 - uv.y * 42.0 + uv.x * 26.0);
		sample_uv.x += (ripple * 0.95) / px_grid.x;
	}

	vec4 col = texture(TEXTURE, clamp(sample_uv, vec2(0.002), vec2(0.998)));

	// Animated water highlights / sparkles on waterfall & stream
	if (in_waterfall) {
		vec2 wf_cell = floor(uv * px_grid);
		float foam = sin(wf_cell.x * 3.7 + wf_cell.y * 0.9 - anim_time * 7.5);
		if (foam > 0.72) {
			col.rgb = mix(col.rgb, vec3(0.96, 0.99, 1.0), 0.32 * (foam - 0.72) / 0.28);
		}
	} else if (is_water) {
		vec2 w_cell = floor(uv * px_grid * 0.5);
		float glint = sin(w_cell.x * 5.3 + w_cell.y * 7.1 - anim_time * 3.4) * cos(w_cell.x * 2.9 - w_cell.y * 4.3 + anim_time * 2.3);
		if (glint > 0.78) {
			col.rgb += vec3(0.14, 0.16, 0.18) * ((glint - 0.78) / 0.22);
		}
	}

	// 3. Breathing golden sun halo & diagonal crepuscular sunbeams
	vec2 sun_pos = vec2(0.169, 0.169);
	vec2 d_sun = (uv - sun_pos) * vec2(1.777, 1.0);
	float dist_sun = length(d_sun);
	float sun_pulse = 0.5 + 0.5 * sin(anim_time * 0.9);
	float halo = exp(-dist_sun * 5.2) * (0.07 + 0.04 * sun_pulse);

	// Diagonal sunbeams casting toward bottom-right across valley
	float ray_angle = atan(d_sun.y, d_sun.x);
	float ray_mask = smoothstep(-0.15, 0.35, d_sun.x) * smoothstep(-0.08, 0.35, d_sun.y) * exp(-dist_sun * 1.45);
	float rays = 0.5 + 0.5 * sin(ray_angle * 11.0 - anim_time * 0.55 + sin(ray_angle * 5.0 + anim_time * 0.3));
	col.rgb += vec3(1.0, 0.92, 0.72) * (halo + ray_mask * pow(rays, 3.0) * 0.075);

	// 4. Warm cozy flicker on cottage wall lantern & windows
	float lantern_dist = length((uv - vec2(0.730, 0.442)) * vec2(1.777, 1.0));
	float win_dist = length((uv - vec2(0.676, 0.456)) * vec2(1.777, 1.0));
	float flicker = 0.78 + 0.22 * sin(anim_time * 3.1 + sin(anim_time * 5.7));
	float warm_glow = (exp(-lantern_dist * 18.0) * 0.11 + exp(-win_dist * 16.0) * 0.06) * flicker;
	col.rgb += vec3(1.0, 0.74, 0.38) * warm_glow;

	// 5. Seasonal palette transformation on TitleScreen backdrop
	// Same degenerate-weight guard as the world shader: normalising an all-zero
	// set used to blank the title backdrop to black.
	vec4 raw_w = max(vec4(w_spring, w_summer, w_autumn, w_winter), vec4(0.0));
	float w_sum = raw_w.x + raw_w.y + raw_w.z + raw_w.w;
	vec4 sw = w_sum > 0.001 ? raw_w / w_sum : vec4(1.0, 0.0, 0.0, 0.0);
	vec3 base_c = col.rgb;
	float lum = dot(base_c, vec3(0.299, 0.587, 0.114));
	float not_dark = smoothstep(0.07, 0.15, lum);
	float m_green = smoothstep(0.025, 0.075, base_c.g - base_c.r) * smoothstep(0.035, 0.09, base_c.g - base_c.b) * not_dark * step(0.22, uv.y);
	// smoothstep(0.26, 0.05, y) has edge0 > edge1, which GLSL leaves undefined
	// (Metal and some ANGLE paths read it as 0). Use the equivalent forward ramp.
	float sky_gate = 1.0 - smoothstep(0.05, 0.26, uv.y);
	float m_blossom = smoothstep(0.03, 0.085, base_c.r - base_c.g) * smoothstep(-0.04, 0.03, base_c.b - base_c.g) * smoothstep(0.55, 0.68, base_c.r) * not_dark * (1.0 - sky_gate * (1.0 - step(0.70, uv.x)));
	float m_roof = smoothstep(0.62, 0.74, base_c.r) * smoothstep(0.18, 0.28, base_c.r - base_c.g) * smoothstep(0.10, 0.20, base_c.g - base_c.b) * not_dark;

	vec3 s_spr = base_c;
	vec3 s_sum = mix(base_c, vec3(base_c.r * 0.75, min(1.0, base_c.g * 1.05), base_c.b * 0.78), m_green);
	s_sum = mix(s_sum, mix(vec3(0.24, 0.54, 0.22), vec3(0.58, 0.84, 0.38), clamp((lum - 0.50) / 0.45, 0.0, 1.0)), m_blossom);

	vec3 s_aut = mix(base_c, mix(vec3(0.68, 0.42, 0.19), vec3(0.93, 0.75, 0.33), clamp((lum - 0.32) / 0.46, 0.0, 1.0)), m_green);
	s_aut = mix(s_aut, mix(vec3(0.70, 0.19, 0.15), vec3(0.97, 0.50, 0.22), clamp((lum - 0.50) / 0.45, 0.0, 1.0)), m_blossom);
	s_aut *= vec3(1.03, 0.97, 0.90);

	vec3 s_win = base_c * vec3(0.94, 0.97, 1.04);
	float bg_snow_t = smoothstep(0.42, 0.62, lum);
	vec3 bg_win_green = mix(vec3(0.32, 0.46, 0.52), mix(vec3(0.80, 0.87, 0.96), vec3(0.95, 0.98, 1.0), clamp((lum - 0.52) / 0.30, 0.0, 1.0)), bg_snow_t);
	s_win = mix(s_win, bg_win_green, m_green);
	s_win = mix(s_win, mix(vec3(0.54, 0.58, 0.72), vec3(0.96, 0.98, 1.0), smoothstep(0.56, 0.84, lum)), m_blossom);
	s_win = mix(s_win, mix(base_c, vec3(0.96, 0.98, 1.0), smoothstep(0.32, 0.55, lum) * 0.90), m_roof);
	if (is_water) {
		s_win = mix(s_win, vec3(0.88, 0.95, 1.0), smoothstep(0.58, 0.72, lum) * 0.65);
	}

	col.rgb = clamp(s_spr * sw.x + s_sum * sw.y + s_aut * sw.z + s_win * sw.w, vec3(0.0), vec3(1.0));
	COLOR = col;
}
