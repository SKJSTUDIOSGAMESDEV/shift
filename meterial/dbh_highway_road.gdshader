shader_type spatial;
render_mode diffuse_burley, specular_disabled;

// ==============================================================================
// dbh_highway_road.gdshader (Godot 4.8 - Low-End Android / Mali-G52 Safe)
// Complete DBH Desert Highway Shader:
// - Cracked sun-baked asphalt + tire wear ruts (zero texture RAM needed)
// - Optional road asphalt texture override
// - Crisp dashed yellow center line + white edge lines
// - Wind-blown desert sand drift along both shoulders
// ==============================================================================

uniform sampler2D road_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float use_road_tex : hint_range(0.0, 1.0) = 0.0;

uniform vec3 asphalt_dark : source_color = vec3(0.16, 0.16, 0.18);
uniform vec3 asphalt_worn : source_color = vec3(0.27, 0.26, 0.25);
uniform vec3 sand_drift_col : source_color = vec3(0.84, 0.67, 0.44);
uniform vec3 center_yellow : source_color = vec3(0.96, 0.74, 0.18);
uniform vec3 edge_white : source_color = vec3(0.88, 0.87, 0.83);

uniform float dash_repeat = 1.15;
uniform float sand_edge_width : hint_range(0.0, 0.35) = 0.14;
uniform float sand_edge_strength : hint_range(0.0, 1.0) = 0.90;
uniform float roughness_val : hint_range(0.6, 1.0) = 0.92;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float u = UV.x;
	float v = UV.y;

	// 1. Base asphalt (custom texture or procedural cracked asphalt)
	vec3 col = asphalt_dark;
	if (use_road_tex > 0.5) {
		col = texture(road_tex, UV).rgb;
	} else {
		float agg = hash21(floor(v_world_pos.xz * 4.5));
		float patch_n = sin(v_world_pos.z * 0.14 + u * 8.0) * 0.5 + 0.5;
		col = mix(asphalt_dark, asphalt_worn, patch_n * 0.55 + (agg - 0.5) * 0.18);

		// Tire tracks (left & right lanes)
		float rut_l = exp(-pow((u - 0.31) * 14.0, 2.0));
		float rut_r = exp(-pow((u - 0.69) * 14.0, 2.0));
		col *= (1.0 - (rut_l + rut_r) * 0.22);

		// Dashed yellow center line
		float dash = step(0.42, fract(v * dash_repeat));
		float center_line = smoothstep(0.022, 0.009, abs(u - 0.5)) * dash;
		col = mix(col, center_yellow, center_line * 0.92);

		// White shoulder edge lines
		float edge_l = smoothstep(0.018, 0.007, abs(u - 0.09));
		float edge_r = smoothstep(0.018, 0.007, abs(u - 0.91));
		col = mix(col, edge_white, max(edge_l, edge_r) * 0.72);
	}

	// 2. Blowing sand encroaching on road shoulders (DBH signature look)
	float edge_dist = min(u, 1.0 - u);
	float sand_noise = hash21(floor(vec2(u * 36.0, v_world_pos.z * 0.22)));
	float drift_mask = 1.0 - smoothstep(0.0, sand_edge_width + sand_noise * 0.07, edge_dist);
	col = mix(col, sand_drift_col, drift_mask * sand_edge_strength);

	ALBEDO = col;
	ROUGHNESS = roughness_val;
}
