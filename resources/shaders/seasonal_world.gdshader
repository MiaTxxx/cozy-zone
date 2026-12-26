shader_type canvas_item;

uniform float w_spring = 1.0;
uniform float w_summer = 0.0;
uniform float w_autumn = 0.0;
uniform float w_winter = 0.0;
uniform float anim_time = 0.0;
uniform float wetness = 0.0;
uniform float cloud_dim = 0.0;
uniform float snow_frost = 0.0;
uniform float sun_dapple = 1.0;
uniform float accumulation = 0.0;
instance uniform int snow_surface = 0; // 1 terrain, 2 tree, 3 town
instance uniform bool flowing_water = false;

varying vec4 v_modulate;
varying vec2 v_world_pos;

void vertex() {
	v_modulate = COLOR;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float snow_seed(vec2 cell) {
	vec3 q = fract(cell.xyx * vec3(0.1031,0.1030,0.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

float snow_patch(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	return mix(mix(snow_seed(cell),snow_seed(cell+vec2(1,0)),f.x),
		mix(snow_seed(cell+vec2(0,1)),snow_seed(cell+vec2(1,1)),f.x),f.y);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a <= 0.005) {
		COLOR = tex * v_modulate;
	} else {
		vec3 c = tex.rgb;
		// A degenerate weight set (all zero, negative, or summing to almost
		// nothing) used to normalise straight to black and blank the whole
		// world; fall back to plain spring instead.
		vec4 raw_w = max(vec4(w_spring, w_summer, w_autumn, w_winter), vec4(0.0));
		float w_sum = raw_w.x + raw_w.y + raw_w.z + raw_w.w;
		vec4 w = w_sum > 0.001 ? raw_w / w_sum : vec4(1.0, 0.0, 0.0, 0.0);

		float lum = dot(c, vec3(0.299, 0.587, 0.114));
		float not_outline = smoothstep(0.07, 0.15, lum);

		// Pixel-accurate material masks for pastoral tileset & props
		float m_water = smoothstep(0.08, 0.16, c.b - c.r) * smoothstep(0.04, 0.12, c.g - c.r) * smoothstep(0.44, 0.58, c.b);
		float m_roof = smoothstep(0.62, 0.74, c.r) * smoothstep(0.18, 0.28, c.r - c.g) * smoothstep(0.10, 0.20, c.g - c.b) * not_outline;
		float m_dirt = smoothstep(0.62, 0.75, c.r) * smoothstep(0.05, 0.18, c.r - c.g) * smoothstep(0.12, 0.24, c.g - c.b) * (1.0 - m_roof) * not_outline;
		float m_green = smoothstep(0.02, 0.07, c.g - c.r) * smoothstep(-0.02, 0.05, c.g - c.b) * (1.0 - m_water) * not_outline;
		float m_pink_blossom = smoothstep(0.025, 0.08, c.r - c.g) * smoothstep(-0.04, 0.03, c.b - c.g) * smoothstep(0.36, 0.56, c.r);
		// Petals are red-dominant (g-b <= ~0.06); timber, fences, doors and dark
		// terracotta share the reddish signature but are brown-dominant
		// (g-b 0.12-0.23). Without the g-b term every wooden prop was read as a
		// flowering shrub and turned green in summer, crimson in autumn and
		// lavender in winter.
		float m_shrub_flower = smoothstep(0.16, 0.28, c.r - c.g) * smoothstep(0.48, 0.65, c.r) * (1.0 - smoothstep(0.06, 0.10, c.g - c.b)) * (1.0 - m_roof) * (1.0 - m_dirt);
		float m_blossom = clamp(m_pink_blossom + m_shrub_flower, 0.0, 1.0) * not_outline;
		vec3 c_spring = c;

		// 2. Summer: deep emerald grass & leafy green cherry trees + world-space sparkling turquoise water
		vec3 sum_col = c;
		vec3 sum_green = vec3(c.r * 0.74, min(1.0, c.g * 1.05), c.b * 0.76);
		vec3 sum_cherry_leaf = mix(vec3(0.24, 0.54, 0.22), vec3(0.58, 0.84, 0.38), clamp((lum - 0.50) / 0.45, 0.0, 1.0));
		float sum_shimmer = 0.5 + 0.5 * sin(anim_time * 3.0 + v_world_pos.x * 0.19 - v_world_pos.y * 0.15);
		vec3 sum_water = clamp(c * vec3(0.90, 1.06, 1.10) + vec3(0.02, 0.05, 0.06) * pow(sum_shimmer, 3.0), vec3(0.0), vec3(1.0));
		sum_col = mix(sum_col, sum_green, m_green);
		sum_col = mix(sum_col, sum_cherry_leaf, m_blossom);
		sum_col = mix(sum_col, sum_water, m_water);
		vec3 c_summer = clamp(sum_col * vec3(1.02, 1.02, 0.96), vec3(0.0), vec3(1.0));

		// 3. Autumn: golden harvest meadows, amber oaks, crimson maple/cherry canopies
		vec3 aut_col = c;
		vec3 aut_green = mix(vec3(0.68, 0.42, 0.19), vec3(0.93, 0.75, 0.33), clamp((lum - 0.32) / 0.46, 0.0, 1.0));
		vec3 aut_cherry = mix(vec3(0.70, 0.19, 0.15), vec3(0.97, 0.50, 0.22), clamp((lum - 0.50) / 0.45, 0.0, 1.0));
		vec3 aut_water = c * vec3(0.86, 0.94, 1.02);
		aut_col = mix(aut_col, aut_green, m_green);
		aut_col = mix(aut_col, aut_cherry, m_blossom);
		aut_col = mix(aut_col, aut_water, m_water);
		vec3 c_autumn = clamp(aut_col * vec3(1.04, 0.97, 0.89), vec3(0.0), vec3(1.0));

		// 4. Winter: textured snow meadows, frosted evergreen shrubs with white snow caps, snow-laden roofs & icy stream
		vec3 win_col = c * vec3(0.95, 0.98, 1.04);
		float snow_cap_t = smoothstep(0.43, 0.60, lum);
		vec3 win_shrub_under = mix(vec3(0.26, 0.40, 0.44), vec3(0.54, 0.68, 0.78), clamp((lum - 0.15) / 0.30, 0.0, 1.0));
		vec3 win_snow_top = mix(vec3(0.78, 0.85, 0.93), vec3(0.91, 0.95, 0.99), clamp((lum - 0.52) / 0.28, 0.0, 1.0));
		vec3 win_snow_grass = mix(win_shrub_under, win_snow_top, snow_cap_t);
		vec3 win_snow_bough = mix(vec3(0.54, 0.62, 0.76), vec3(0.94, 0.97, 1.0), smoothstep(0.46, 0.76, lum));
		float roof_snow = smoothstep(0.32, 0.55, lum) * 0.92;
		vec3 win_roof = mix(c * vec3(0.90, 0.93, 1.0), vec3(0.96, 0.98, 1.0), roof_snow);
		vec3 win_dirt = mix(c * vec3(0.88, 0.91, 0.97), vec3(0.85, 0.90, 0.96), 0.42);
		float ice_frost = smoothstep(0.58, 0.70, lum);
		vec3 win_water = mix(vec3(0.55, 0.76, 0.93), vec3(0.93, 0.97, 1.0), ice_frost * 0.78);

		win_col = mix(win_col, win_snow_grass, m_green);
		win_col = mix(win_col, win_snow_bough, m_blossom);
		win_col = mix(win_col, win_roof, m_roof);
		win_col = mix(win_col, win_dirt, m_dirt);
		win_col = mix(win_col, win_water, m_water);
		vec3 c_winter = clamp(win_col, vec3(0.0), vec3(1.0));
		vec3 blended = c_spring * w.x + c_summer * w.y + c_autumn * w.z + c_winter * w.w;

		// The painted river and lake replace animated atlas tiles. Keep highlights
		// moving across the water without shifting the banks, pier or stone path.
		if (flowing_water && m_water > 0.0) {
			vec2 p = floor(v_world_pos * 2.0) * 0.5;
			float wave = sin(p.y * 1.56 + p.x * 0.21 - anim_time * 2.4);
			float crest = sin(p.x * 0.43 - p.y * 0.32 + anim_time * 1.7);
			float glint = smoothstep(1.72, 1.98, wave + crest);
			blended += vec3(0.19, 0.22, 0.19) * (glint + wave * 0.1) * m_water * (1.0 - w.w);
		}

		// World-space grass micro-biome color variation (eliminates 16px tile repetition)
		float biome_wave = sin(v_world_pos.x * 0.018 + 0.7) * cos(v_world_pos.y * 0.022 - 0.4);
		vec3 biome_tint = mix(vec3(0.955, 0.992, 1.032), vec3(1.045, 1.028, 0.958), 0.5 + 0.5 * biome_wave);
		blended = mix(blended, blended * biome_tint, m_green * (1.0 - w.w * 0.65));

		// World-space dappled canopy sunlight & drifting breeze shadows
		if (sun_dapple > 0.001) {
			float d1 = sin(v_world_pos.x * 0.052 + v_world_pos.y * 0.036 + anim_time * 0.32);
			float d2 = cos(v_world_pos.x * 0.031 - v_world_pos.y * 0.062 - anim_time * 0.22);
			float d3 = sin((v_world_pos.x - v_world_pos.y) * 0.085 + anim_time * 0.42);
			float dapple = d1 * 0.45 + d2 * 0.35 + d3 * 0.20;
			float sun_fleck = smoothstep(0.18, 0.68, dapple) * sun_dapple;
			float canopy_shade = smoothstep(0.16, 0.66, -dapple) * sun_dapple;
			vec3 dapple_col = blended * (vec3(1.0) + vec3(0.062, 0.048, 0.014) * sun_fleck);
			dapple_col = mix(dapple_col, dapple_col * vec3(0.91, 0.94, 0.99), canopy_shade * 0.62);
			blended = mix(blended, dapple_col, not_outline * (1.0 - m_water * 0.45));
		}

		// Seamless world-space cloud shadow wave & gentle overcast cool desaturation
		if (cloud_dim > 0.001) {
			float cloud_wave = 0.5 + 0.5 * sin(v_world_pos.x * 0.014 + anim_time * 0.28) * cos(v_world_pos.y * 0.011 - anim_time * 0.19);
			float b_lum = dot(blended, vec3(0.299, 0.587, 0.114));
			vec3 cool_tint = mix(blended, vec3(b_lum) * vec3(0.92, 0.96, 1.05), 0.26 * cloud_dim);
			float shade_factor = 1.0 - cloud_dim * (0.12 + 0.10 * cloud_wave);
			blended = mix(blended, cool_tint * shade_factor, not_outline);
		}

		// Rain surface wetness: damp rich dirt paths & glistening wet roofs/stones
		if (wetness > 0.001) {
			float ripple_glint = 0.5 + 0.5 * sin(anim_time * 4.2 + v_world_pos.x * 0.28 + v_world_pos.y * 0.22);
			vec3 damp_dirt = blended * mix(vec3(1.0), vec3(0.74, 0.72, 0.78), wetness) + vec3(0.03, 0.04, 0.06) * wetness * pow(ripple_glint, 3.0);
			vec3 damp_roof = blended * mix(vec3(1.0), vec3(0.82, 0.83, 0.90), wetness) + vec3(0.05, 0.06, 0.08) * wetness * smoothstep(0.45, 0.75, lum);
			vec3 damp_grass = blended * mix(vec3(1.0), vec3(0.90, 0.95, 0.96), wetness * 0.65);
			blended = mix(blended, damp_grass, m_green * not_outline);
			blended = mix(blended, clamp(damp_dirt, vec3(0.0), vec3(1.0)), m_dirt * not_outline);
			blended = mix(blended, clamp(damp_roof, vec3(0.0), vec3(1.0)), m_roof * not_outline);
		}

		// Weather snow frost tint (light_snow / heavy_snow in any season)
		if (snow_frost > 0.001) {
			float frost_k = clamp(snow_frost * 0.45, 0.0, 0.45);
			vec3 frost_grass = mix(blended, vec3(0.84, 0.90, 0.98), frost_k);
			vec3 frost_roof = mix(blended, vec3(0.95, 0.97, 1.0), frost_k * 1.15);
			vec3 frost_dirt = mix(blended, vec3(0.86, 0.90, 0.96), frost_k * 0.72);
			vec3 frost_general = mix(blended, vec3(0.88, 0.93, 0.99), frost_k * 0.42);
			blended = mix(blended, frost_general, not_outline);
			blended = mix(blended, frost_grass, m_green * not_outline);
			blended = mix(blended, frost_roof, m_roof * not_outline);
			blended = mix(blended, frost_dirt, m_dirt * not_outline);
		}

		if (accumulation > 0.001 && snow_surface != 0) {
			vec2 p = floor(v_world_pos);
			float grain = fract(52.982 * fract(dot(p, vec2(0.06711, 0.00584))));
			float drift = 0.60*snow_patch(p/vec2(24.0,14.0))
				+ 0.33*snow_patch(p/vec2(6.0,4.0)) + grain*0.14;
			float depth = accumulation;
			if (snow_surface == 2) {
				// Light-catching clusters on the boughs. Keep bark and dark gaps.
				float foliage = max(smoothstep(-0.015,0.045,c.g-c.r), m_blossom);
				float ridge = lum + drift*0.22 + depth*0.27;
				float cap = smoothstep(0.86,0.95,ridge);
				vec3 ice = mix(vec3(0.43,0.58,0.72),vec3(0.96,0.985,1.0),smoothstep(0.78,1.10,ridge));
				blended = mix(blended,ice,foliage * smoothstep(0.0,0.38,depth)*(0.27*depth+0.73*cap));
			} else {
				bool town = snow_surface == 3;
				float path = smoothstep(0.03,0.12,c.r-c.g);
				float land = smoothstep(0.34,0.57,lum)*(1.0-smoothstep(0.02,0.11,c.b-c.r));
				land *= 1.0-smoothstep(0.22,0.32,c.r-c.g);
				if (town) {
					land = smoothstep(0.22,0.50,lum)*(1.0-m_roof)*(1.0-smoothstep(0.06,0.14,c.b-c.r));
					land *= mix(1.0,smoothstep(0.40,0.75,lum),smoothstep(0.23,0.44,c.g-c.b));
					path = 0.8;
				}
				float cover = smoothstep(0.91,1.06,drift+depth*0.94-path*0.14);
				float light = smoothstep(0.32,0.86,lum) * 0.72 + drift*0.28;
				vec3 powder = mix(vec3(0.58,0.71,0.86),vec3(1.0),light);
				powder += step(0.988,grain)*0.08;
				blended = mix(blended,powder,land * (1.0-path*0.23) * mix(0.52*depth,0.98,cover)*smoothstep(0.0,0.25,depth));
			}
		}

		COLOR = vec4(clamp(blended, vec3(0.0), vec3(1.0)), tex.a) * v_modulate;
	}
}
