shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms Noise_Map;
uniform sampler3D noise_tex : filter_linear, repeat_enable;
uniform float macro_scale = 0.018;      // Road shader se match (bade desert patches)
uniform float medium_scale = 0.14;      // Gravel clusters aur hardpan patches
uniform float pebble_scale = 2.1;       // Chhote pathar aur ret ke daane

group_uniforms DBH_Desert_Colors;
uniform vec3 sand_light : source_color = vec3(0.84, 0.65, 0.42);         // Road shader ke sand_light se match
uniform vec3 sand_dark : source_color = vec3(0.68, 0.47, 0.28);          // Road shader ke sand_dark se match
uniform vec3 hardpan_color : source_color = vec3(0.75, 0.61, 0.44);      // Sukhi fiki clay/mitti ke patches
uniform vec3 stone_color : source_color = vec3(0.38, 0.31, 0.26);        // Bich mein bikhre pathar / gravel
uniform vec3 mesa_rock_base : source_color = vec3(0.56, 0.35, 0.23);     // Pahadi / Mesa ki terracotta chattan
uniform vec3 mesa_strata_color : source_color = vec3(0.38, 0.23, 0.16);  // Chattan ki gehri horizontal pattiyan

group_uniforms Wind_Sand_Ripples;
uniform vec2 wind_direction = vec2(0.85, 0.52);   // Road shader ke wind_direction jaisa rakhein
uniform float ripple_frequency = 4.2;             // Ret ki lehron ki ginti
uniform float ripple_strength = 0.30;             // Up-down bump ki gehrai

group_uniforms Stones_Hardpan_And_Mesas;
uniform float hardpan_amount : hint_range(0.0, 1.0) = 0.45;   // Sukhe flat mitti patches
uniform float stone_amount : hint_range(0.0, 1.0) = 0.46;     // Patharon aur kankar ki matra
uniform float stone_bump = 0.85;                              // Patharon ka 3D ubhaar
uniform float cliff_slope : hint_range(0.08, 0.85) = 0.28;    // Hill/Mesa slope par rock kab dikhe
uniform float strata_frequency = 1.35;                        // Mesa par horizontal layers ki thickness

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// 1. 3D Noise Samples (World-space -> infinite chunks ke beech zero seam)
	float n_macro = texture(noise_tex, world_pos * macro_scale).r;
	float n_med = texture(noise_tex, world_pos * medium_scale).r;
	float n_detail = texture(noise_tex, world_pos * pebble_scale).r;

	// 2. Windblown Sand Ripples (Exact road shader formula)
	vec2 w_dir = normalize(wind_direction);
	float ripple_phase = dot(world_pos.xz, w_dir) * ripple_frequency + (n_med * 5.0);
	float ripple_wave = pow(sin(ripple_phase) * 0.5 + 0.5, 1.35);
	float ripple_slope = cos(ripple_phase);

	// 3. Steep Slope / Mesa Cliff Mask
	float slope = 1.0 - clamp(world_normal.y, 0.0, 1.0);
	float cliff_mask = smoothstep(cliff_slope - 0.07, cliff_slope + 0.09, slope + (n_macro - 0.5) * 0.15);

	// 4. Dry Hardpan / Sun-baked Clay Patches (DBH Flat Desert Floor)
	float hp_thresh = 1.0 - (hardpan_amount * 0.6);
	float hardpan_mask = smoothstep(hp_thresh, hp_thresh + 0.18, n_macro * 0.65 + (1.0 - n_med) * 0.35);
	hardpan_mask *= (1.0 - cliff_mask);

	// 5. Scattered Stones & Gravel Clusters
	float stone_cluster = smoothstep(0.28, 0.76, n_med);
	float stone_raw = n_detail * (0.42 + 0.78 * stone_cluster);
	float s_thresh = 1.0 - (stone_amount * 0.62);
	float stone_mask = smoothstep(s_thresh, s_thresh + 0.065, stone_raw);
	stone_mask *= (1.0 - cliff_mask);

	// 6. Color Blending (Sand + Hardpan + Stones + Layered Mesa Cliffs)
	vec3 sand_col = mix(sand_dark, sand_light, smoothstep(0.25, 0.78, n_macro));
	// Hardpan par ripples halke aur color thoda fika hota hai
	float active_ripple = (1.0 - hardpan_mask * 0.72) * (1.0 - cliff_mask);
	sand_col = mix(sand_col, hardpan_color * mix(0.92, 1.06, n_detail), hardpan_mask * 0.75);
	sand_col *= mix(1.0, mix(0.91, 1.07, ripple_wave), active_ripple);

	// Chhote pathar (alag-alag dark/light shades)
	vec3 pebble_col = mix(stone_color * 0.78, stone_color * 1.25, n_macro);
	vec3 ground_col = mix(sand_col, pebble_col, stone_mask);

	// Mesa / Hill Horizontal Sedimentary Strata (DBH Sandstone Look)
	float strata_wave = sin(world_pos.y * strata_frequency + n_med * 3.2 + n_macro * 4.0) * 0.5 + 0.5;
	float strata_band = smoothstep(0.32, 0.72, strata_wave);
	vec3 rock_col = mix(mesa_strata_color, mesa_rock_base, strata_band);
	rock_col *= mix(0.86, 1.12, n_detail);

	vec3 final_albedo = mix(ground_col, rock_col, cliff_mask);

	// 7. Mobile-Friendly 3D Normal Perturbation (Ripples + Stones + Rock Layers)
	float eps = 0.08;
	float nx = texture(noise_tex, (world_pos + vec3(eps, 0.0, 0.0)) * pebble_scale).r;
	float nz = texture(noise_tex, (world_pos + vec3(0.0, 0.0, eps)) * pebble_scale).r;

	vec2 stone_grad = vec2(n_detail - nx, n_detail - nz) * (stone_mask * stone_bump * 4.5 + cliff_mask * 2.2);
	vec2 ripple_grad = -w_dir * ripple_slope * ripple_strength * active_ripple * (1.0 - stone_mask * 0.75);
	float strata_bump = cos(world_pos.y * strata_frequency + n_med * 3.2) * 0.35 * cliff_mask;

	vec3 world_bump = vec3(ripple_grad.x + stone_grad.x, strata_bump, ripple_grad.y + stone_grad.y);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(world_bump, 0.0)).xyz);

	// 8. Surface Roughness (Ret matte, hardpan thoda dry-smooth, stones sharp)
	float rough = mix(0.95, 0.87, ripple_wave * active_ripple);
	rough = mix(rough, 0.82, hardpan_mask * 0.5);
	rough = mix(rough, 0.72, stone_mask);
	rough = mix(rough, 0.85, cliff_mask);

	ALBEDO = final_albedo;
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = mix(0.22, 0.44, max(stone_mask, cliff_mask));
}
