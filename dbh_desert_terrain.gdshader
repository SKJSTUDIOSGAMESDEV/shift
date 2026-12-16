shader_type spatial;
render_mode diffuse_burley, specular_disabled;

// ==============================================================================
// dbh_desert_terrain.gdshader (v10 - UNIFIED TERRAIN + ROAD SHADER)
// Road is fused directly onto the terrain mesh (same geometry, same collision!)
// - Zero floating road, zero van sinking under road, 50% fewer draw calls
// - Procedural sand ripples, Normal, Height/Depth, AO & RGO + optional textures
// ==============================================================================

uniform sampler2D sand_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cliff_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rgo_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D road_tex : source_color, filter_linear_mipmap, repeat_enable;

uniform float use_sand_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_cliff_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_normal_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_rgo_tex : hint_range(0.0, 1.0) = 0.0;
uniform float use_road_tex : hint_range(0.0, 1.0) = 0.0;

uniform float sand_uv_scale = 0.055;
uniform float cliff_uv_scale = 0.045;
uniform float road_uv_scale_y = 0.06;
uniform float noise_scale : hint_range(0.005, 0.25) = 0.045;

uniform vec3 sand_gold : source_color = vec3(0.84, 0.67, 0.44);
uniform vec3 sand_terra : source_color = vec3(0.67, 0.42, 0.25);
uniform vec3 sand_crest : source_color = vec3(0.94, 0.83, 0.65);
uniform vec3 rock_base : source_color = vec3(0.54, 0.34, 0.22);
uniform vec3 rock_strata : source_color = vec3(0.73, 0.47, 0.31);

uniform vec3 asphalt_dark : source_color = vec3(0.16, 0.16, 0.18);
uniform vec3 asphalt_worn : source_color = vec3(0.26, 0.25, 0.24);
uniform vec3 center_yellow : source_color = vec3(0.96, 0.74, 0.18);
uniform vec3 edge_white : source_color = vec3(0.88, 0.87, 0.83);

uniform float ripple_strength : hint_range(0.0, 1.0) = 0.42;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.80;
uniform float strata_strength : hint_range(0.0, 1.0) = 0.60;
uniform float roughness_val : hint_range(0.55, 1.0) = 0.94;

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying float v_cam_dist;
varying float v_road_u;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float sand_height_fn(vec2 xz, float y_pos) {
	float dune = noise2d(xz * (noise_scale * 0.25));
	float ripples = sin((xz.x * 0.78 + xz.y * 0.44) * 1.55 + dune * 5.2) * 0.5 + 0.5;
	float grain = noise2d(xz * (noise_scale * 3.2));
	float h = dune * 0.45 + ripples * 0.38 * ripple_strength + grain * 0.17;
	if (use_rgo_tex > 0.5) {
		h = mix(h, texture(rgo_tex, xz * sand_uv_scale).b, 0.65);
	}
	return h + y_pos * 0.01;
}

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_world_pos = wp.xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_cam_dist = distance(CAMERA_POSITION_WORLD, wp.xyz);
	v_road_u = COLOR.r; // 0.5 = road center, 0.25 = left edge, 0.75 = right edge
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	float near_fade = 1.0 - smoothstep(14.0, 120.0, v_cam_dist);

	// Decode road U coordinate: 0.0 = left edge, 0.5 = center, 1.0 = right edge
	float road_u = (v_road_u - 0.25) * 2.0;
	float road_mask = smoothstep(-0.04, 0.06, road_u) * smoothstep(1.04, 0.94, road_u);

	// --- DESERT SAND + ROCK ---
	float eps = 0.45;
	float h0 = sand_height_fn(xz, v_world_pos.y);
	float hx = sand_height_fn(xz + vec2(eps, 0.0), v_world_pos.y);
	float hz = sand_height_fn(xz + vec2(0.0, eps), v_world_pos.y);
	vec3 n_detail = normalize(vec3((h0 - hx) * normal_strength * 2.0, 1.0, (h0 - hz) * normal_strength * 2.0));
	vec3 final_n = normalize(mix(v_world_norm, n_detail, near_fade * 0.72 * (1.0 - road_mask)));
	if (use_normal_tex > 0.5) {
		vec3 tex_n = texture(normal_tex, xz * sand_uv_scale).xyz * 2.0 - 1.0;
		final_n = normalize(mix(final_n, normalize(vec3(tex_n.x * normal_strength, tex_n.z, tex_n.y * normal_strength)), near_fade * 0.85 * (1.0 - road_mask)));
	}
	NORMAL = (VIEW_MATRIX * vec4(final_n, 0.0)).xyz;

	float n_macro = noise2d(xz * (noise_scale * 0.25));
	float n_patch = noise2d(xz * (noise_scale * 1.15) + vec2(9.2, 4.7));
	vec3 base_sand = mix(sand_gold, sand_terra, n_macro * 0.52);
	base_sand = mix(base_sand, sand_crest, smoothstep(0.55, 0.92, n_patch) * 0.22);

	if (use_sand_tex > 0.5) {
		vec3 s_tex = texture(sand_tex, xz * sand_uv_scale).rgb;
		base_sand = mix(base_sand, s_tex * mix(vec3(1.0), base_sand, 0.35), 0.85);
	}

	float ripple = sin((xz.x * 0.78 + xz.y * 0.44) * 1.55 + n_macro * 5.2) * 0.5 + 0.5;
	base_sand = mix(base_sand, sand_crest, ripple * ripple_strength * 0.34 * near_fade);

	float slope = 1.0 - clamp(v_world_norm.y, 0.0, 1.0);
	float rock_mask = smoothstep(0.12, 0.38, slope);
	vec3 rock_col = rock_base;
	if (use_cliff_tex > 0.5) {
		vec2 tri_uv = vec2(xz.x + xz.y, v_world_pos.y * 1.6) * cliff_uv_scale;
		rock_col = texture(cliff_tex, tri_uv).rgb * mix(vec3(1.0), rock_base, 0.30);
	}
	float band = sin(v_world_pos.y * 1.2 + n_macro * 3.0) * 0.5 + 0.5;
	rock_col = mix(rock_col, mix(rock_base * 0.72, rock_strata, band * 0.78), strata_strength * 0.62);

	vec3 terrain_col = mix(base_sand, rock_col, rock_mask);

	// --- FUSED HIGHWAY ASPHALT ---
	vec3 road_col = asphalt_dark;
	if (road_mask > 0.01) {
		if (use_road_tex > 0.5) {
			road_col = texture(road_tex, vec2(clamp(road_u, 0.0, 1.0), v_world_pos.z * road_uv_scale_y)).rgb;
		} else {
			float asp_n = noise2d(xz * vec2(0.38, 0.09));
			road_col = mix(asphalt_dark, asphalt_worn, asp_n * 0.52);

			// Tire ruts
			float rut_l = exp(-pow((road_u - 0.31) * 13.0, 2.0));
			float rut_r = exp(-pow((road_u - 0.69) * 13.0, 2.0));
			road_col *= (1.0 - (rut_l + rut_r) * 0.22);

			// Dashed yellow center line
			float dash = step(0.42, fract(v_world_pos.z * 0.075));
			float center_l = smoothstep(0.022, 0.008, abs(road_u - 0.5)) * dash;
			road_col = mix(road_col, center_yellow, center_l * 0.94);

			// White edge lines
			float edge_l = smoothstep(0.018, 0.007, abs(road_u - 0.08));
			float edge_r = smoothstep(0.018, 0.007, abs(road_u - 0.92));
			road_col = mix(road_col, edge_white, max(edge_l, edge_r) * 0.75);
		}
	}

	float ao = clamp(0.80 + h0 * 0.22, 0.72, 1.0);
	ao = mix(ao, 1.0, road_mask);
	float rough = mix(roughness_val, 0.90, road_mask);
	if (use_rgo_tex > 0.5 && road_mask < 0.5) {
		vec3 rgo = texture(rgo_tex, xz * sand_uv_scale).rgb;
		rough = mix(rough, rgo.r, 0.75);
		ao *= mix(1.0, rgo.g, 0.75);
	}

	ALBEDO = mix(terrain_col, road_col, road_mask) * ao;
	ROUGHNESS = clamp(rough, 0.55, 1.0);
	AO = ao;
}
