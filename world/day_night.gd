extends Node
class_name DesertDayNight

@export_group("Scene References")
@export var sun_light: DirectionalLight3D
@export var world_env: WorldEnvironment

@export_group("Time of Day")
@export_range(0.0, 24.0) var start_hour: float = 10.5         # 10:30 AM bright desert dhoop
@export var day_length_minutes: float = 14.0                  # 1 poora 24h cycle kitne real minutes ka ho
@export var pause_time: bool = false

@export_group("Photorealistic Desert Dhoop & Starry Night")
@export_range(0.5, 3.5) var noon_sun_energy: float = 2.25     # Dopahar ki tez desert dhoop
@export_range(0.0, 1.0) var night_darkness: float = 0.94      # 0.94 = realistic dark night (headlights zaroori)
@export var tonemap_exposure: float = 1.08

@export_group("Realistic Desert Dust & Haze Fog")
@export var enable_sand_fog: bool = true
@export var fog_start_meters: float = 55.0                    # Paas se realistic desert heat haze shuru
@export var fog_end_meters: float = 230.0                     # Chunks_ahead se pehle horizon mein blend
@export var fog_curve: float = 0.85                           # Smooth exponential-style sand haze

@export_group("Low-End Mobile Shadows (Mali-G52 Optimized)")
@export var enable_mobile_sun_shadows: bool = true
@export var shadow_distance_meters: float = 55.0

static var current_hour: float = 10.5
var _env: Environment = null
var _sky_shader_mat: ShaderMaterial = null
var _update_timer: float = 0.0

# Photorealistic Desert Color Palettes (Linear-Calibrated)
const DAY_SKY_TOP := Color(0.09, 0.34, 0.76)
const DAY_SKY_MID := Color(0.32, 0.62, 0.92)
const DAY_HORIZON := Color(0.92, 0.78, 0.56)
const DAY_GROUND := Color(0.58, 0.43, 0.25)
const DAY_SUN := Color(1.0, 0.95, 0.85)
const DAY_SHADOW_AMBIENT := Color(0.28, 0.42, 0.62)           # Cool blue sky bounce in sand shadows

const SUNSET_SKY_TOP := Color(0.14, 0.12, 0.32)
const SUNSET_SKY_MID := Color(0.68, 0.26, 0.22)
const SUNSET_HORIZON := Color(0.98, 0.46, 0.16)
const SUNSET_GROUND := Color(0.32, 0.18, 0.11)
const SUNSET_SUN := Color(1.0, 0.48, 0.18)
const SUNSET_SHADOW_AMBIENT := Color(0.36, 0.20, 0.24)

# Realistic Desert Starry Night Palette
const NIGHT_SKY_TOP := Color(0.005, 0.009, 0.022)
const NIGHT_SKY_MID := Color(0.010, 0.018, 0.038)
const NIGHT_HORIZON := Color(0.018, 0.026, 0.045)
const NIGHT_GROUND := Color(0.004, 0.005, 0.008)
const NIGHT_MOON := Color(0.34, 0.48, 0.76)
const NIGHT_AMBIENT := Color(0.022, 0.032, 0.056)


func _ready() -> void:
	current_hour = start_hour
	_setup_environment_and_sun()
	_apply_atmosphere()


func _setup_environment_and_sun() -> void:
	if world_env == null and get_parent() != null:
		world_env = get_parent().find_child("*WorldEnvironment*", true, false) as WorldEnvironment

	if world_env != null:
		if world_env.environment == null:
			world_env.environment = Environment.new()
		_env = world_env.environment

		_env.background_mode = Environment.BG_SKY
		if _env.sky == null:
			_env.sky = Sky.new()

		# Ultra-fast Custom Sky Shader (Procedural Stars + Milky Way Glow + Crisp Sun/Moon Disc)
		_sky_shader_mat = _build_photoreal_desert_sky_shader()
		_env.sky.sky_material = _sky_shader_mat
		# Low-end mobile optimization: Sky radiance map 128px par fast aur clean rehta hai
		_env.sky.radiance_size = Sky.RADIANCE_SIZE_128

		# Realistic Desert Sand/Dust Depth Fog (0 Volumetric Cost, High Realism)
		_env.volumetric_fog_enabled = false
		_env.fog_enabled = enable_sand_fog
		if enable_sand_fog:
			_env.fog_mode = Environment.FOG_MODE_DEPTH
			_env.fog_depth_begin = fog_start_meters
			_env.fog_depth_end = fog_end_meters
			_env.fog_depth_curve = fog_curve
			_env.fog_density = 1.0
			_env.fog_aerial_perspective = 0.42
			_env.fog_sun_scatter = 0.55

		# Fast Color Ambient + Sky Reflection (3x faster than real-time sky sampling on Mali-G52)
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

		# Expensive post-FX disabled for 60 FPS on 2GB-3GB RAM Android
		_env.ssao_enabled = false
		_env.ssil_enabled = false
		_env.sdfgi_enabled = false
		_env.glow_enabled = false
		_env.ssr_enabled = false

		# ACES Filmic Tonemap: Photorealistic bright desert sun + deep starry night contrast
		_env.tonemap_mode = Environment.TONE_MAPPER_ACES
		_env.tonemap_exposure = tonemap_exposure
		_env.tonemap_white = 6.5

	if sun_light == null and get_parent() != null:
		sun_light = get_parent().find_child("*DirectionalLight3D*", true, false) as DirectionalLight3D

	if sun_light != null:
		sun_light.shadow_enabled = enable_mobile_sun_shadows
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun_light.directional_shadow_max_distance = shadow_distance_meters
		sun_light.directional_shadow_fade_start = 0.80
		sun_light.shadow_bias = 0.04
		sun_light.shadow_normal_bias = 1.4
		sun_light.shadow_blur = 1.3
		sun_light.light_angular_distance = 0.55


func _build_photoreal_desert_sky_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type sky;

uniform vec3 sky_top_color : source_color = vec3(0.09, 0.34, 0.76);
uniform vec3 sky_mid_color : source_color = vec3(0.32, 0.62, 0.92);
uniform vec3 horizon_color : source_color = vec3(0.92, 0.78, 0.56);
uniform vec3 ground_color : source_color = vec3(0.58, 0.43, 0.25);
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.85);
uniform vec3 sun_dir = vec3(0.0, 0.8, -0.5);
uniform vec3 moon_dir = vec3(0.0, 0.6, 0.8);
uniform float star_visibility : hint_range(0.0, 1.0) = 0.0;
uniform float sun_intensity : hint_range(0.0, 4.0) = 2.0;

// Fast integer-free hash for crisp mobile stars
float hash31(vec3 p) {
	p = fract(p * vec3(443.8975, 397.2973, 491.1871));
	p += dot(p, p.yxz + 19.19);
	return fract((p.x + p.y) * p.z);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float y = dir.y;

	// 1. Multi-band Atmospheric Rayleigh + Desert Dust Horizon Gradient
	vec3 col;
	if (y >= 0.0) {
		float h_band = pow(1.0 - clamp(y, 0.0, 1.0), 3.6);
		float mid_band = smoothstep(0.0, 0.45, y);
		vec3 upper = mix(sky_mid_color, sky_top_color, smoothstep(0.25, 0.95, y));
		col = mix(upper, horizon_color, h_band);
		// Subtle warm desert dust scatter near lower sky
		col += horizon_color * (1.0 - mid_band) * 0.12;
	} else {
		float g_band = pow(1.0 - clamp(-y, 0.0, 1.0), 4.0);
		col = mix(ground_color, horizon_color, g_band);
	}

	// 2. Photorealistic Sun Disc + Atmospheric Mie Halo
	float sun_dot = max(dot(dir, normalize(sun_dir)), 0.0);
	float sun_halo = pow(sun_dot, 12.0) * 0.35 + pow(sun_dot, 96.0) * 0.85;
	float sun_disc = smoothstep(0.9985, 0.9995, sun_dot) * 4.5;
	col += sun_color * (sun_halo + sun_disc) * sun_intensity * step(-0.08, sun_dir.y);

	// 3. Starry Desert Night Sky + Milky Way Dust Band + Moon
	if (star_visibility > 0.01 && y > 0.01) {
		float horizon_fade = smoothstep(0.02, 0.28, y);

		// Subtle Milky Way galactic band across the desert sky
		float band_axis = abs(dot(dir, normalize(vec3(0.55, 0.62, -0.55))));
		float milky_way = exp(-band_axis * 7.5) * 0.055;
		col += vec3(0.45, 0.58, 0.85) * milky_way * star_visibility * horizon_fade;

		// Dual-layer procedural stars (bright stars + faint starfield)
		vec3 grid1 = floor(dir * 260.0);
		float s1 = hash31(grid1);
		if (s1 > 0.9945) {
			vec3 cell_center = normalize(grid1 + 0.5);
			float dist = length(dir - cell_center) * 260.0;
			float twinkle = 0.72 + 0.28 * sin(TIME * 2.4 + s1 * 120.0);
			float star_b = smoothstep(0.45, 0.05, dist) * twinkle * ((s1 - 0.9945) / 0.0055);
			vec3 star_tint = mix(vec3(0.78, 0.86, 1.0), vec3(1.0, 0.92, 0.78), fract(s1 * 37.0));
			col += star_tint * star_b * 2.4 * star_visibility * horizon_fade;
		}

		vec3 grid2 = floor(dir * 420.0);
		float s2 = hash31(grid2 + 13.7);
		if (s2 > 0.9965) {
			vec3 cell_center2 = normalize(grid2 + 0.5);
			float dist2 = length(dir - cell_center2) * 420.0;
			float star_b2 = smoothstep(0.42, 0.05, dist2);
			col += vec3(0.75, 0.82, 0.95) * star_b2 * 0.95 * star_visibility * horizon_fade;
		}

		// Crisp Desert Moon + Soft Silver Halo
		float moon_dot = max(dot(dir, normalize(moon_dir)), 0.0);
		float moon_halo = pow(moon_dot, 36.0) * 0.18;
		float moon_disc = smoothstep(0.9988, 0.9994, moon_dot) * 1.65;
		col += vec3(0.68, 0.80, 1.0) * (moon_halo + moon_disc) * star_visibility;
	}

	COLOR = col;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _process(delta: float) -> void:
	if pause_time or day_length_minutes <= 0.01:
		return

	var hours_per_sec: float = 24.0 / (day_length_minutes * 60.0)
	current_hour = fposmod(current_hour + hours_per_sec * delta, 24.0)

	# 10 Hz update smooth transition deta hai aur mobile CPU bachata hai
	_update_timer += delta
	if _update_timer >= 0.1:
		_update_timer = 0.0
		_apply_atmosphere()


func _apply_atmosphere() -> void:
	# 6:00 = sunrise (0 deg), 12:00 = noon (90 deg), 18:00 = sunset (180 deg)
	var sun_angle: float = ((current_hour - 6.0) / 24.0) * TAU
	var sun_elev: float = sin(sun_angle) # +1.0 dopahar, 0.0 sunrise/sunset, -1.0 raat

	# Smooth Day / Golden-Hour Sunset / Starry Night blend weights
	var day_w: float = clampf((sun_elev - 0.08) / 0.38, 0.0, 1.0)
	var night_w: float = clampf((-sun_elev - 0.02) / 0.22, 0.0, 1.0)
	var sunset_w: float = clampf(1.0 - day_w - night_w, 0.0, 1.0)

	var sky_top: Color = (DAY_SKY_TOP * day_w) + (SUNSET_SKY_TOP * sunset_w) + (NIGHT_SKY_TOP * night_w)
	var sky_mid: Color = (DAY_SKY_MID * day_w) + (SUNSET_SKY_MID * sunset_w) + (NIGHT_SKY_MID * night_w)
	var horizon: Color = (DAY_HORIZON * day_w) + (SUNSET_HORIZON * sunset_w) + (NIGHT_HORIZON * night_w)
	var ground: Color = (DAY_GROUND * day_w) + (SUNSET_GROUND * sunset_w) + (NIGHT_GROUND * night_w)
	var light_col: Color = (DAY_SUN * day_w) + (SUNSET_SUN * sunset_w) + (NIGHT_MOON * night_w)
	var amb_col: Color = (DAY_SHADOW_AMBIENT * day_w) + (SUNSET_SHADOW_AMBIENT * sunset_w) + (NIGHT_AMBIENT * night_w)

	var min_night_factor := clampf(1.0 - night_darkness, 0.02, 0.35)
	var sun_dir_vec := Vector3(0.0, 0.8, -0.5).normalized()

	if sun_light != null:
		if sun_elev >= -0.02:
			var pitch_deg: float = -clampf(rad_to_deg(asin(clampf(sun_elev, 0.03, 1.0))), 4.0, 78.0)
			var yaw_deg: float = -28.0 + ((current_hour - 6.0) / 12.0) * 56.0
			sun_light.rotation_degrees = Vector3(pitch_deg, yaw_deg, 0.0)
			sun_dir_vec = sun_light.global_basis.z.normalized()

			var sun_pwr := lerpf(0.75, noon_sun_energy, day_w)
			sun_light.light_energy = lerpf(sun_pwr, 0.06, night_w)
			sun_light.shadow_enabled = enable_mobile_sun_shadows and (night_w < 0.72)
			sun_light.shadow_opacity = lerpf(0.90, 0.0, night_w)
		else:
			# Starry night: cool silver-blue moonlight rim so dunes remain dimly readable
			sun_light.rotation_degrees = Vector3(-46.0, 38.0, 0.0)
			sun_dir_vec = Vector3(0.0, -0.5, 0.8).normalized()
			sun_light.light_energy = 1.15 * min_night_factor
			sun_light.shadow_enabled = false

		sun_light.light_color = light_col

	if _sky_shader_mat != null:
		_sky_shader_mat.set_shader_parameter("sky_top_color", sky_top)
		_sky_shader_mat.set_shader_parameter("sky_mid_color", sky_mid)
		_sky_shader_mat.set_shader_parameter("horizon_color", horizon)
		_sky_shader_mat.set_shader_parameter("ground_color", ground)
		_sky_shader_mat.set_shader_parameter("sun_color", light_col)
		_sky_shader_mat.set_shader_parameter("sun_dir", sun_dir_vec)
		_sky_shader_mat.set_shader_parameter("moon_dir", Vector3(-0.35, 0.58, 0.73).normalized())
		_sky_shader_mat.set_shader_parameter("star_visibility", smoothstep(0.15, 0.92, night_w))
		_sky_shader_mat.set_shader_parameter("sun_intensity", lerpf(0.4, 2.2, day_w + sunset_w * 0.6))

	if _env != null:
		_env.fog_enabled = enable_sand_fog
		if enable_sand_fog:
			# Realistic Desert Fog:
			# Dopahar mein heat-dust haze (55m - 230m), Sunset par golden dust glow, Raat mein cold dark mist (28m - 135m)
			var day_begin := fog_start_meters
			var day_end := fog_end_meters
			var sunset_begin := fog_start_meters * 0.80
			var sunset_end := fog_end_meters * 0.88
			var night_begin := fog_start_meters * 0.48
			var night_end := fog_end_meters * 0.62

			_env.fog_depth_begin = (day_begin * day_w) + (sunset_begin * sunset_w) + (night_begin * night_w)
			_env.fog_depth_end = (day_end * day_w) + (sunset_end * sunset_w) + (night_end * night_w)
			_env.fog_light_color = horizon.lerp(light_col, 0.18)
			_env.fog_sun_scatter = lerpf(0.55, 0.05, night_w)
			_env.fog_aerial_perspective = lerpf(0.42, 0.12, night_w)

		_env.ambient_light_color = amb_col
		var day_amb_energy := lerpf(0.32, 0.48, day_w)
		var night_amb_energy := 0.95 * min_night_factor
		_env.ambient_light_energy = lerpf(day_amb_energy, night_amb_energy, night_w)


# Van headlights auto-toggle ya HUD clock ke liye helper
func is_night() -> bool:
	return current_hour < 5.8 or current_hour >= 18.6
