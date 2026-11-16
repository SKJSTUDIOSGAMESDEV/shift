extends Node
class_name DesertDayNight

@export_group("Scene References")
@export var sun_light: DirectionalLight3D
@export var world_env: WorldEnvironment

@export_group("Time of Day")
@export_range(0.0, 24.0) var start_hour: float = 10.5         # 10:30 AM bright warm desert morning
@export var day_length_minutes: float = 14.0                  # 1 poora 24h cycle kitne real minutes ka ho
@export var pause_time: bool = false

@export_group("Horizon Sand Fog (Chunk Hider)")
@export var fog_start_meters: float = 85.0                    # Is doori se halka desert haze shuru hoga
@export var fog_end_meters: float = 245.0                     # Chunks_ahead (~260m) se pehle poora blend ho jayega
@export var fog_curve: float = 1.15

@export_group("Low-End Mobile Shadows")
@export var enable_mobile_sun_shadows: bool = true            # Ultra-low phones par OFF kar sakte hain
@export var shadow_distance_meters: float = 55.0

var current_hour: float = 10.5
var _env: Environment = null
var _sky_mat: ProceduralSkyMaterial = null
var _update_timer: float = 0.0

# Desert Color Palettes (Drive Beyond Horizons Warm Look)
const DAY_SKY_TOP := Color(0.24, 0.52, 0.82)
const DAY_HORIZON := Color(0.90, 0.78, 0.58)
const DAY_GROUND := Color(0.68, 0.54, 0.36)
const DAY_SUN := Color(1.0, 0.94, 0.80)

const SUNSET_SKY_TOP := Color(0.28, 0.22, 0.42)
const SUNSET_HORIZON := Color(0.96, 0.48, 0.24)
const SUNSET_GROUND := Color(0.45, 0.26, 0.18)
const SUNSET_SUN := Color(1.0, 0.55, 0.28)

const NIGHT_SKY_TOP := Color(0.03, 0.05, 0.11)
const NIGHT_HORIZON := Color(0.07, 0.09, 0.15)
const NIGHT_GROUND := Color(0.05, 0.05, 0.07)
const NIGHT_MOON := Color(0.45, 0.58, 0.82)

func _ready() -> void:
	current_hour = start_hour
	_setup_environment_and_sun()
	_apply_atmosphere()

func _setup_environment_and_sun() -> void:
	if world_env == null:
		world_env = get_parent().find_child("*WorldEnvironment*", true, false) as WorldEnvironment

	if world_env != null:
		if world_env.environment == null:
			world_env.environment = Environment.new()
		_env = world_env.environment

		_env.background_mode = Environment.BG_SKY
		if _env.sky == null:
			_env.sky = Sky.new()
		if not (_env.sky.sky_material is ProceduralSkyMaterial):
			_env.sky.sky_material = ProceduralSkyMaterial.new()
		_sky_mat = _env.sky.sky_material as ProceduralSkyMaterial
		_sky_mat.sun_angle_max = 20.0
		_sky_mat.sun_curve = 0.14

		# Cheap Depth Sand Fog (Mobile GPU friendly, Volumetric Fog OFF
		

		# Heavy post-processing OFF (low-end Android FPS lock)
		_env.ssao_enabled = false
		_env.ssil_enabled = false
		_env.sdfgi_enabled = false
		_env.glow_enabled = false
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

	if sun_light == null:
		sun_light = get_parent().find_child("*DirectionalLight3D*", true, false) as DirectionalLight3D

	if sun_light != null:
		sun_light.shadow_enabled = enable_mobile_sun_shadows
		# 1-Cascade Orthogonal shadow (4-cascade ke mukable 3x fast on mobile)
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun_light.directional_shadow_max_distance = shadow_distance_meters
		sun_light.shadow_bias = 0.08

func _process(delta: float) -> void:
	if pause_time or day_length_minutes <= 0.01:
		return

	var hours_per_sec: float = 24.0 / (day_length_minutes * 60.0)
	current_hour = fposmod(current_hour + hours_per_sec * delta, 24.0)

	# 10 Hz update kaafi smooth hai aur CPU bachata hai
	_update_timer += delta
	if _update_timer >= 0.1:
		_update_timer = 0.0
		_apply_atmosphere()

func _apply_atmosphere() -> void:
	# 6:00 = sunrise (0 deg), 12:00 = noon (90 deg), 18:00 = sunset (180 deg)
	var sun_angle: float = ((current_hour - 6.0) / 24.0) * TAU
	var sun_elev: float = sin(sun_angle) # +1.0 dopahar, 0.0 sunrise/sunset, -1.0 raat

	# Day / Sunset / Night blend weights
	var day_w: float = clampf((sun_elev - 0.12) / 0.45, 0.0, 1.0)
	var night_w: float = clampf((-sun_elev - 0.05) / 0.25, 0.0, 1.0)
	var sunset_w: float = clampf(1.0 - day_w - night_w, 0.0, 1.0)

	var sky_top: Color = (DAY_SKY_TOP * day_w) + (SUNSET_SKY_TOP * sunset_w) + (NIGHT_SKY_TOP * night_w)
	var horizon: Color = (DAY_HORIZON * day_w) + (SUNSET_HORIZON * sunset_w) + (NIGHT_HORIZON * night_w)
	var ground: Color = (DAY_GROUND * day_w) + (SUNSET_GROUND * sunset_w) + (NIGHT_GROUND * night_w)
	var light_col: Color = (DAY_SUN * day_w) + (SUNSET_SUN * sunset_w) + (NIGHT_MOON * night_w)

	if sun_light != null:
		# Raat mein light thoda upar se soft moonlight dega (ground ke neeche se shine nahi karega)
		if sun_elev >= -0.05:
			var pitch_deg: float = -clampf(rad_to_deg(asin(clampf(sun_elev, 0.02, 1.0))), 3.0, 82.0)
			var yaw_deg: float = -25.0 + ((current_hour - 6.0) / 12.0) * 50.0
			sun_light.rotation_degrees = Vector3(pitch_deg, yaw_deg, 0.0)
			sun_light.light_energy = lerpf(0.35, 1.25, day_w)
			sun_light.shadow_enabled = enable_mobile_sun_shadows
		else:
			sun_light.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
			sun_light.light_energy = 0.22
			sun_light.shadow_enabled = false

		sun_light.light_color = light_col

	if _sky_mat != null:
		_sky_mat.sky_top_color = sky_top
		_sky_mat.sky_horizon_color = horizon
		_sky_mat.ground_horizon_color = horizon
		_sky_mat.ground_bottom_color = ground

	if _env != null:
		_env.fog_light_color = horizon
		_env.fog_sun_scatter = lerpf(0.05, 0.35, maxf(day_w, sunset_w))
		_env.ambient_light_energy = lerpf(0.32, 0.85, day_w)

# Van headlights auto-toggle ya HUD clock ke liye helper
func is_night() -> bool:
	return current_hour < 6.0 or current_hour >= 18.5
