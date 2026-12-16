shader_type sky;
render_mode use_debanding;

uniform vec3 sun_dir = vec3(0.35, 0.45, -0.82);
uniform vec3 moon_dir = vec3(-0.35, 0.55, 0.80);

uniform vec3 day_top_color : source_color = vec3(0.13, 0.38, 0.76);
uniform vec3 day_horizon_color : source_color = vec3(0.86, 0.75, 0.57);
uniform vec3 sunset_horizon_color : source_color = vec3(0.96, 0.42, 0.16);
uniform vec3 night_top_color : source_color = vec3(0.008, 0.013, 0.036);
uniform vec3 night_horizon_color : source_color = vec3(0.030, 0.045, 0.095);
uniform vec3 storm_color : source_color = vec3(0.68, 0.42, 0.18);

uniform vec3 sun_color : source_color = vec3(1.0, 0.91, 0.72);
uniform vec3 moon_color : source_color = vec3(0.82, 0.90, 1.0);

uniform float night_factor : hint_range(0.0, 1.0) = 0.0;
uniform float sunset_factor : hint_range(0.0, 1.0) = 0.0;
uniform float storm_factor : hint_range(0.0, 1.0) = 0.0;
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.38;
uniform float cloud_speed : hint_range(0.0, 2.0) = 0.10;
uniform float star_intensity : hint_range(0.0, 2.5) = 1.35;
uniform float time_sec = 0.0;

float hash31(vec3 p) {
	p = fract(p * vec3(443.897, 441.423, 437.195));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);

	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));

	return mix(
		mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
		mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y),
		u.z
	);
}

float fbm3(vec3 p) {
	float v = 0.0;
	float amp = 0.56;
	for (int i = 0; i < 3; i++) {
		v += amp * noise3(p);
		p = p * 2.05 + vec3(13.1, 7.3, 17.7);
		amp *= 0.47;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float up = clamp(dir.y, 0.0, 1.0);
	float horizon_band = pow(1.0 - up, 3.0);

	vec3 day_sky = mix(day_top_color, day_horizon_color, horizon_band);
	day_sky = mix(day_sky, sunset_horizon_color, sunset_factor * pow(1.0 - up, 2.2) * 0.80);

	vec3 night_sky = mix(night_top_color, night_horizon_color, pow(1.0 - up, 2.6));
	vec3 sky_col = mix(day_sky, night_sky, night_factor);

	// Subtle Milky Way dust band at night
	if (night_factor > 0.1 && storm_factor < 0.7) {
		float mw_band = exp(-pow((dir.y * 1.4 + dir.x * 0.65) * 3.2, 2.0));
		float mw_n = fbm3(dir * 5.5 + vec3(0.0, time_sec * 0.004, 0.0));
		sky_col += vec3(0.06, 0.08, 0.16) * mw_band * mw_n * night_factor * (1.0 - storm_factor);
	}

	// Crisp stars (masked cleanly above horizon)
	float cloud_mask_for_stars = 0.0;
	vec3 cloud_dir = normalize(vec3(dir.x, max(dir.y, 0.16), dir.z));
	vec3 c_coord = cloud_dir * 3.2 + vec3(time_sec * cloud_speed * 0.22, time_sec * 0.012, time_sec * cloud_speed * 0.10);
	float c_noise = fbm3(c_coord);
	float cov = clamp(cloud_coverage + storm_factor * 0.42, 0.0, 0.94);
	float cloud_alpha = smoothstep(1.0 - cov, 1.0 - cov + 0.30, c_noise) * smoothstep(0.0, 0.20, dir.y);
	cloud_mask_for_stars = cloud_alpha;

	if (night_factor > 0.05 && storm_factor < 0.75) {
		vec3 star_cell = floor(dir * 310.0);
		float s_rnd = hash31(star_cell);
		if (s_rnd > 0.9952) {
			float twinkle = 0.6 + 0.4 * sin(time_sec * 3.2 + s_rnd * 110.0);
			float star_mask = smoothstep(0.05, 0.40, dir.y) * night_factor * (1.0 - storm_factor) * (1.0 - cloud_mask_for_stars * 0.9);
			vec3 star_tint = mix(vec3(0.80, 0.90, 1.0), vec3(1.0, 0.93, 0.80), fract(s_rnd * 43.0));
			sky_col += star_tint * twinkle * star_intensity * 2.4 * star_mask;
		}
	}

	// 3D Noise Cloud Layer
	vec3 s_dir = normalize(sun_dir);
	float sun_align = max(dot(dir, s_dir), 0.0);
	vec3 cloud_lit = mix(vec3(0.98, 0.95, 0.90), sun_color * 1.18, sunset_factor * 0.75 + pow(sun_align, 4.0) * 0.35);
	vec3 cloud_dark = mix(vec3(0.42, 0.34, 0.27), vec3(0.03, 0.045, 0.09), night_factor);
	vec3 cloud_col = mix(cloud_dark, cloud_lit, (1.0 - night_factor * 0.88) * (0.62 + 0.38 * c_noise));
	cloud_col = mix(cloud_col, storm_color * 0.82, storm_factor * 0.80);
	sky_col = mix(sky_col, cloud_col, cloud_alpha * (0.52 + 0.40 * (1.0 - storm_factor * 0.35)));

	// Sun disc & corona
	float sun_dot = max(dot(dir, s_dir), 0.0);
	float sun_disc = smoothstep(0.9991, 0.99968, sun_dot) * (1.0 - night_factor * 0.96);
	float sun_halo = pow(sun_dot, 20.0) * (0.25 + sunset_factor * 0.38) * (1.0 - night_factor);
	sky_col += sun_color * (sun_disc * 4.8 + sun_halo) * (1.0 - storm_factor * 0.88);

	// Moon disc & soft halo
	vec3 m_dir = normalize(moon_dir);
	float moon_dot = max(dot(dir, m_dir), 0.0);
	float moon_disc = smoothstep(0.99925, 0.99972, moon_dot) * smoothstep(0.15, 0.85, night_factor);
	float moon_halo = pow(moon_dot, 32.0) * 0.14 * night_factor;
	sky_col += moon_color * (moon_disc * 3.0 + moon_halo) * (1.0 - storm_factor * 0.92);

	// Sandstorm horizon wrap
	sky_col = mix(sky_col, storm_color, storm_factor * (0.65 + 0.35 * horizon_band));

	if (dir.y < 0.0) {
		float g_t = clamp(-dir.y * 4.0, 0.0, 1.0);
		vec3 g_col = mix(night_horizon_color, day_horizon_color * 0.65, 1.0 - night_factor);
		g_col = mix(g_col, storm_color * 0.72, storm_factor);
		sky_col = mix(sky_col, g_col, g_t);
	}

	COLOR = sky_col;
}
