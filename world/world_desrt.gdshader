shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms Noise_Map;
uniform sampler3D noise_tex : filter_linear, repeat_enable;
uniform float macro_scale = 0.018;      // Bade weather patches aur sand drifts ka size
uniform float medium_scale = 0.14;      // Kinaron par ret ke natural cuts
uniform float crack_scale = 0.38;       // Asphalt mein dararon (cracks) ka size
uniform float grain_scale = 3.6;        // Coarse road grit aur ret ke daane

group_uniforms DBH_Asphalt;
uniform vec3 asphalt_sunbleached : source_color = vec3(0.24, 0.22, 0.20); // Dhoop se fika grey-brown road
uniform vec3 asphalt_dark_tracks : source_color = vec3(0.14, 0.13, 0.13); // Tyre chalne ke gahre nishaan
uniform vec3 crack_tar_color : source_color = vec3(0.06, 0.06, 0.06);     // Kaale tar-sealed cracks
uniform float tire_track_strength : hint_range(0.0, 1.0) = 0.65;
uniform float crack_strength : hint_range(0.0, 1.0) = 0.78;
uniform float crack_width : hint_range(0.004, 0.05) = 0.018;

group_uniforms Faded_Road_Lines;
uniform bool double_center_line = false;                                  // ON = double yellow, OFF = DBH dashed yellow
uniform vec3 center_line_color : source_color = vec3(0.86, 0.64, 0.18);   // Purana faded yellow paint
uniform vec3 side_line_color : source_color = vec3(0.76, 0.73, 0.67);     // Dusty white edge line
uniform float center_line_width : hint_range(0.005, 0.06) = 0.022;
uniform float dash_frequency = 0.75;                                      // Dash ki lambai
uniform float dash_ratio : hint_range(0.1, 0.9) = 0.42;
uniform float side_line_offset : hint_range(0.28, 0.46) = 0.40;
uniform float side_line_width : hint_range(0.005, 0.05) = 0.015;
uniform float paint_chip_wear : hint_range(0.0, 1.0) = 0.52;              // Kitna paint ukhda hua dikhega

group_uniforms Windblown_Desert_Sand;
uniform vec3 sand_light : source_color = vec3(0.84, 0.65, 0.42);          // Terrain shader ke sand_light se match karein
uniform vec3 sand_dark : source_color = vec3(0.68, 0.47, 0.28);           // Terrain shader ke sand_dark se match karein
uniform vec2 wind_direction = vec2(0.85, 0.52);                           // Terrain ke ripple_direction jaisa rakhein
uniform float sand_edge_width : hint_range(0.05, 0.65) = 0.30;            // Kinaron par andar tak aayi hui ret
uniform float sand_edge_jagged : hint_range(0.0, 0.55) = 0.28;            // Natural tedhi-medhi ret ki border
uniform float sand_drift_across_road : hint_range(0.0, 0.9) = 0.38;       // Road ke beech hawa se udi ret ki pattiyan
uniform float bump_strength = 0.50;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// 1. 3D Noise Samples (World-space -> chunks ke beech zero joint)
	float n_macro = texture(noise_tex, world_pos * macro_scale).r;
	float n_med = texture(noise_tex, world_pos * medium_scale).r;
	float n_grain = texture(noise_tex, world_pos * grain_scale).r;

	// 2. DBH Sun-Bleached Asphalt + Dual Tyre Tracks + Oil Center Strip
	float lane_dist = abs(abs(UV.x - 0.5) - 0.21);
	float tire_tracks = (1.0 - smoothstep(0.03, 0.14, lane_dist)) * tire_track_strength;
	float center_oil = (1.0 - smoothstep(0.0, 0.09, abs(UV.x - 0.5))) * 0.22;
	float dark_wear = clamp(tire_tracks + center_oil + (0.5 - n_macro) * 0.45, 0.0, 1.0);

	vec3 road_col = mix(asphalt_sunbleached, asphalt_dark_tracks, dark_wear);
	// Asphalt ke chhote pebbles / grit ka rang variation
	road_col *= mix(0.84, 1.15, n_grain);

	// 3. Procedural Asphalt Cracks (Tar-sealed desert cracks)
	vec3 crack_warp = vec3(n_med * 0.35, 0.0, n_macro * 0.35);
	float n_crack = texture(noise_tex, world_pos * crack_scale + crack_warp).r;
	float crack_ridge = 1.0 - smoothstep(0.0, crack_width, abs(n_crack - 0.5));
	float crack_mask = crack_ridge * smoothstep(0.28, 0.68, n_macro) * crack_strength;
	road_col = mix(road_col, crack_tar_color, crack_mask);

	// 4. Weathered Center Line (Dashed ya Double Yellow) & White Side Lines
	float dash_mask = step(fract(UV.y * dash_frequency), dash_ratio);
	float center_line = 0.0;
	if (double_center_line) {
		float d_l = abs(UV.x - 0.482);
		float d_r = abs(UV.x - 0.518);
		float line_l = 1.0 - smoothstep(center_line_width * 0.35, center_line_width * 0.35 + 0.006, d_l);
		float line_r = (1.0 - smoothstep(center_line_width * 0.35, center_line_width * 0.35 + 0.006, d_r)) * dash_mask;
		center_line = max(line_l, line_r);
	} else {
		float c_dist = abs(UV.x - 0.5);
		center_line = (1.0 - smoothstep(center_line_width * 0.5, center_line_width * 0.5 + 0.007, c_dist)) * dash_mask;
	}

	float side_dist = abs(abs(UV.x - 0.5) - side_line_offset);
	float side_line = 1.0 - smoothstep(side_line_width * 0.5, side_line_width * 0.5 + 0.007, side_dist);

	// Paint ukhda hua (chipped) + cracks paint ko kaat dein
	float paint_keep = smoothstep(paint_chip_wear * 0.72, paint_chip_wear * 0.72 + 0.24, n_med * 0.65 + n_grain * 0.35);
	paint_keep *= (1.0 - crack_mask * 0.85);
	center_line *= paint_keep;
	side_line *= paint_keep * 0.82;

	road_col = mix(road_col, side_line_color, side_line);
	road_col = mix(road_col, center_line_color, center_line);

	// 5. Windblown Sand Edges + Cross-Road Sand Streaks (DBH Signature Look)
	float edge_t = abs(UV.x - 0.5) * 2.0; // 0 = center, 1 = edge & LiveWorldGenerator skirt
	float edge_noise = (n_med - 0.5) * sand_edge_jagged + (n_macro - 0.5) * 0.16;
	float edge_sand = smoothstep(1.0 - sand_edge_width, 0.99, edge_t + edge_noise);

	// LiveWorldGenerator ke dono side skirts ko 100% terrain sand mein mila do
	float skirt_sand = smoothstep(0.985, 1.0, edge_t);

	// Road ke upar tirchi hawa se udi hui ret ki lehrein
	vec2 w_dir = normalize(wind_direction);
	float streak_phase = dot(world_pos.xz, vec2(-w_dir.y, w_dir.x)) * 0.16 + n_macro * 4.2;
	float streak_band = pow(sin(streak_phase) * 0.5 + 0.5, 1.8);
	float drift_sand = smoothstep(0.45, 0.88, streak_band * (0.45 + n_med * 0.95)) * sand_drift_across_road;
	// Kinaron ke paas sand drifts zyada gahre, center mein thode halke
	drift_sand *= mix(0.55, 1.15, edge_t);

	float sand_mask = clamp(max(max(edge_sand, skirt_sand), drift_sand), 0.0, 1.0);

	// Ret ke upar chhote wind ripples (terrain se match karne ke liye)
	float ripple_phase = dot(world_pos.xz, w_dir) * 4.2 + (n_med * 5.0);
	float ripple_wave = pow(sin(ripple_phase) * 0.5 + 0.5, 1.35);
	vec3 sand_col = mix(sand_dark, sand_light, smoothstep(0.25, 0.78, n_macro));
	sand_col *= mix(0.91, 1.07, ripple_wave);
	sand_col *= mix(0.94, 1.06, n_grain);

	vec3 final_albedo = mix(road_col, sand_col, sand_mask);

	// 6. Lightweight 3D Normal Bump (Asphalt grit + Cracks + Sand Ripples)
	float eps = 0.06;
	float nx = texture(noise_tex, (world_pos + vec3(eps, 0.0, 0.0)) * grain_scale).r;
	float nz = texture(noise_tex, (world_pos + vec3(0.0, 0.0, eps)) * grain_scale).r;
	vec2 grit_grad = vec2(n_grain - nx, n_grain - nz) * (1.0 - sand_mask * 0.6) * bump_strength * 2.4;
	vec2 ripple_grad = -w_dir * cos(ripple_phase) * 0.24 * sand_mask;
	vec3 world_bump = vec3(grit_grad.x + ripple_grad.x, 0.0, grit_grad.y + ripple_grad.y);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(world_bump, 0.0)).xyz);

	// 7. Surface Roughness (Cracks & tyre tracks thode smooth, sand bilkul matte)
	float road_rough = mix(0.90, 0.74, tire_tracks);
	road_rough = mix(road_rough, 0.58, crack_mask); // Kaala tar dhoop mein halka chamakta hai
	ALBEDO = final_albedo;
	ROUGHNESS = mix(road_rough, 0.94, sand_mask);
	METALLIC = 0.0;
	SPECULAR = mix(0.38, 0.22, sand_mask);
}
