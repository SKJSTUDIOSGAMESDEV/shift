shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms Sand_3D_Noise;
uniform sampler3D noise_3d : filter_linear_mipmap, repeat_enable;
uniform float macro_noise_scale : hint_range(0.005, 0.15) = 0.022;  // Bade smooth dunes
uniform float detail_noise_scale : hint_range(0.05, 1.5) = 0.28;    // Medium sand texture
uniform float grain_noise_scale : hint_range(0.5, 10.0) = 3.5;      // Fine sand grains

group_uniforms Desert_Colors;
uniform vec3 base_sand_color : source_color = vec3(0.66, 0.51, 0.34);
uniform vec3 crest_sand_color : source_color = vec3(0.76, 0.61, 0.42);
uniform vec3 shadow_sand_color : source_color = vec3(0.48, 0.35, 0.23);

group_uniforms Wind_Ripples_And_Bump;
uniform vec2 wind_direction = vec2(0.85, 0.52);
uniform float ripple_frequency : hint_range(0.5, 8.0) = 2.4;        // Soft wide sand waves
uniform float ripple_warp : hint_range(0.0, 3.0) = 1.35;
uniform float bump_strength : hint_range(0.0, 1.5) = 0.42;

group_uniforms Light_And_Roughness;
uniform float sand_roughness : hint_range(0.5, 1.0) = 0.92;
uniform float sun_glint_strength : hint_range(0.0, 1.0) = 0.22;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash31(vec3 p) {
	p = mod(p, 128.0); // Kilometers door drive karne par bhi precision lines nahi banengi
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float fallback_noise_3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));

	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);

	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float sample_3d(vec3 p, bool has_tex) {
	if (has_tex) {
		return texture(noise_3d, p).r;
	}
	return fallback_noise_3d(p * 3.0);
}

float eval_sand_height(vec3 wpos, float flatness, float detail_fade, float ripple_fade, bool has_tex, out float out_macro, out float out_ripple, out float out_grain) {
	out_macro = sample_3d(wpos * macro_noise_scale, has_tex);
	float detail = mix(0.5, sample_3d(wpos * detail_noise_scale + vec3(0.31, 0.17, 0.53), has_tex), detail_fade);
	out_grain = mix(0.5, sample_3d(wpos * grain_noise_scale, has_tex), detail_fade);

	vec2 wdir = normalize(wind_direction + vec2(0.0001));
	float warp = (out_macro * 2.0 - 1.0) * ripple_warp + (detail - 0.5) * 0.4;
	float wave_phase = dot(wpos.xz, wdir) * ripple_frequency + warp;
	float smooth_wave = sin(wave_phase) * 0.5 + 0.5;
	out_ripple = mix(0.5, smooth_wave, flatness * ripple_fade);

	return (out_macro * 0.55) + (detail * 0.22) + (out_ripple * 0.18) + (out_grain * 0.05);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	bool has_tex = textureSize(noise_3d, 0).x > 8;
	vec3 wn = normalize(v_world_normal);

	// Camera se doori nikaal kar door ki lines (aliasing) ko smoothly fade karo
	vec3 cam_pos = INV_VIEW_MATRIX[3].xyz;
	float cam_dist = distance(v_world_pos, cam_pos);
	float detail_fade = 1.0 - smoothstep(8.0, 34.0, cam_dist);
	float ripple_fade = 1.0 - smoothstep(14.0, 52.0, cam_dist);

	float flatness = smoothstep(0.65, 0.92, wn.y);

	float macro_n;
	float ripple_n;
	float grain_n;
	float h_center = eval_sand_height(v_world_pos, flatness, detail_fade, ripple_fade, has_tex, macro_n, ripple_n, grain_n);

	// Distance ke saath eps badhao taaki door harsh spiderweb normals na banein
	float eps = clamp(cam_dist * 0.006, 0.10, 0.60);
	float d1; float d2; float d3;
	float h_x = eval_sand_height(v_world_pos + vec3(eps, 0.0, 0.0), flatness, detail_fade, ripple_fade, has_tex, d1, d2, d3);
	float h_z = eval_sand_height(v_world_pos + vec3(0.0, 0.0, eps), flatness, detail_fade, ripple_fade, has_tex, d1, d2, d3);

	float effective_bump = bump_strength * mix(0.25, 1.0, ripple_fade);
	vec3 bump_world = normalize(vec3(
		wn.x - ((h_x - h_center) / eps) * effective_bump * 0.12,
		wn.y,
		wn.z - ((h_z - h_center) / eps) * effective_bump * 0.12
	));
	NORMAL = normalize((VIEW_MATRIX * vec4(bump_world, 0.0)).xyz);

	// Clean Sand Color Blend
	vec3 col = mix(shadow_sand_color, base_sand_color, smoothstep(0.25, 0.72, macro_n));
	col = mix(col, crest_sand_color, smoothstep(0.42, 0.88, ripple_n * 0.65 + macro_n * 0.45));
	col *= mix(0.95, 1.05, grain_n);
	col = mix(shadow_sand_color * 0.96, col, mix(0.5, 1.0, flatness));

	// Subtle Silica Sparkle (paas mein dhoop/headlight par)
	float sparkle_mask = smoothstep(0.85, 0.97, grain_n) * detail_fade;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float glint = sparkle_mask * fresnel * sun_glint_strength;

	ALBEDO = col;
	ROUGHNESS = clamp(sand_roughness - (ripple_n * 0.04) - (glint * 0.4), 0.45, 0.98);
	SPECULAR = clamp(0.16 + glint, 0.0, 0.65);
	METALLIC = 0.0;
}
