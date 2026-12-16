shader_type spatial;
render_mode diffuse_burley, specular_disabled;

// ==============================================================================
// dbh_desert_terrain.gdshader (Godot 4.8 - Low-End Android / Mali-G52 Safe)
// Complete DBH Desert Terrain Shader:
// - Sand ripples + wind-blown dunes + coarse gravel grain (zero texture RAM needed)
// - Optional Sand / Cliff / Detail textures (if assigned in Inspector)
// - Triplanar-style slope rock strata for canyons & flat-topped mesas
// - Distance-based detail fade (eliminates far tiling shimmer on mobile)
// ==============================================================================

uniform sampler2D sand_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cliff_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_tex : source_color, filter_linear_mipmap, repeat_enable;

uniform float use_sand_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_cliff_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_detail_tex : hint_range(0.0, 1.0) = 0.0;

uniform float sand_uv_scale = 0.06;
uniform float cliff_uv_scale = 0.045;
uniform float detail_uv_scale = 0.28;

uniform vec3 sand_gold : source_color = vec3(0.84, 0.67, 0.44);
uniform vec3 sand_terra : source_color = vec3(0.67, 0.42, 0.25);
uniform vec3 sand_crest : source_color = vec3(0.93, 0.82, 0.63);
uniform vec3 rock_base : source_color = vec3(0.54, 0.34, 0.22);
uniform vec3 rock_strata : source_color = vec3(0.73, 0.47, 0.31);

uniform float ripple_strength : hint_range(0.0, 1.0) = 0.42;
uniform float strata_strength : hint_range(0.0, 1.0) = 0.55;
uniform float detail_fade_start = 24.0;
uniform float detail_fade_end = 135.0;
uniform float roughness_val : hint_range(0.6, 1.0) = 0.96;

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying float v_cam_dist;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_world_pos = wp.xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_cam_dist = distance(CAMERA_POSITION_WORLD, wp.xyz);
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	float near_mask = 1.0 - smoothstep(detail_fade_start, detail_fade_end, v_cam_dist);

	// 1. Macro dunes & dry desert patches
	float macro_n = vnoise(xz * 0.012);
	float patch_n = vnoise(xz * 0.045 + vec2(13.7, 7.2));
	vec3 base_sand = mix(sand_gold, sand_terra, smoothstep(0.28, 0.78, macro_n) * 0.65);
	base_sand = mix(base_sand, sand_crest, smoothstep(0.58, 0.92, patch_n) * 0.25);

	if (use_sand_tex > 0.5) {
		vec3 s_tex = texture(sand_tex, xz * sand_uv_scale).rgb;
		base_sand = mix(base_sand, s_tex * mix(vec3(1.0), base_sand, 0.35), 0.85);
	}

	// 2. Wind-blown sand ripples (fades out smoothly in distance)
	float wave_coord = xz.x * 0.72 + xz.y * 0.48 + macro_n * 6.0;
	float ripple = sin(wave_coord * 1.45) * 0.5 + 0.5;
	ripple = pow(ripple, 1.6);
	base_sand = mix(base_sand, sand_crest, ripple * ripple_strength * 0.36 * near_mask);

	// 3. Fine desert sand grain / gravel (only near camera to avoid shimmer)
	float grain = 0.0;
	if (near_mask > 0.02) {
		if (use_detail_tex > 0.5) {
			grain = (texture(detail_tex, xz * detail_uv_scale).r - 0.5) * 0.28;
		} else {
			grain = (hash21(floor(xz * 3.5)) - 0.5) * 0.14;
		}
	}
	base_sand *= (1.0 + grain * near_mask);

	// 4. Canyon / Mesa rock strata on slopes & vertical faces
	float slope = 1.0 - clamp(v_world_norm.y, 0.0, 1.0);
	float rock_mask = smoothstep(0.12, 0.38, slope);

	vec3 rock_col = rock_base;
	if (use_cliff_tex > 0.5) {
		vec2 tri_uv = vec2(xz.x + xz.y, v_world_pos.y * 1.6) * cliff_uv_scale;
		rock_col = texture(cliff_tex, tri_uv).rgb * mix(vec3(1.0), rock_base, 0.30);
	}
	float band = sin(v_world_pos.y * 1.15 + macro_n * 3.2) * 0.5 + 0.5;
	float fine_band = sin(v_world_pos.y * 4.2 + patch_n * 2.0) * 0.5 + 0.5;
	vec3 strata_col = mix(rock_base * 0.72, rock_strata, band * 0.75 + fine_band * 0.25);
	rock_col = mix(rock_col, strata_col, strata_strength * 0.65);

	vec3 final_col = mix(base_sand, rock_col, rock_mask);

	// Subtle warm AO in low hollows
	float ao = clamp(0.84 + v_world_norm.y * 0.16, 0.75, 1.0);
	ALBEDO = final_col * ao;
	ROUGHNESS = roughness_val;
}
