extends CharacterBody3D

const SPEED = 5.0
const SPRINT_SPEED = 7.6
const CARRY_SPEED = 3.2
const JUMP_VELOCITY = 4.5
const CARRY_GROUPS: Array[String] = ["carry", "item", "car_part", "tyre", "wheel"]

@export var carry_offset: Vector3 = Vector3.ZERO
@export var drop_throw_force: float = 2.5
@export var vehicle_button_hide_dist: float = 5.0
@export var auto_attach_dist: float = 1.5
@export var ghost_show_dist: float = 3.8

@export_group("Inbuilt HUD, Weapons & Door Settings")
@export var show_inbuilt_door_button: bool = true
@export var flip_weapon_180: bool = false
@export var door_open_angle_deg: float = 65.0
@export var bonnet_open_angle_deg: float = 55.0
@export var trunk_open_angle_deg: float = 65.0
@export var open_anim_duration: float = 0.32

@export_group("Day/Night Survival, Venom & Game Over")
@export var enable_survival_drain: bool = true
@export var day_thirst_multiplier: float = 2.4      # Din mein pyaas tezi se lagegi
@export var night_hunger_multiplier: float = 2.3    # Raat mein bhookh tezi se lagegi
@export var starting_injections: int = 3            # Antivenom injections count

@export_group("Economy, Bag & Phone Settings")
@export var starting_money: int = 400
@export var tow_service_cost: int = 1500
@export var music_folder_path: String = "res://music"
@export var video_record_fps: float = 10.0
@export var max_video_frames: int = 150

@onready var head: Node3D = $head
@onready var body: CollisionShape3D = $body
@onready var hand_ray_cast: RayCast3D = $head/RayCast3D
@onready var hand_for_gun_only: Node3D = get_node_or_null("head/gun_hand") as Node3D
@onready var item_hand: Node3D = find_child("Item_hand", true, false) as Node3D
@onready var camera: Camera3D = $head/Camera3D
@onready var existing_joystick_hud: Node = get_node_or_null("HUD")

var _hud_layer: CanvasLayer = null
var hud: Control = null
var _phone_system: DesertPhoneSystem = null

# Survival Bars & Quick Consumables
var _fps_label: Label = null
var _time_badge_lbl: Label = null
var _hp_bar: ProgressBar = null
var _hp_val_lbl: Label = null
var _hunger_bar: ProgressBar = null
var _water_bar: ProgressBar = null
var _stamina_bar: ProgressBar = null

var _medkit_count: int = 5
var _food_count: int = 8
var _water_count: int = 8
var _injection_count: int = 3
var _med_btn: Button = null
var _food_btn: Button = null
var _water_btn: Button = null
var _inj_btn: Button = null

# Money, Bag Inventory & Dizzy State
var player_money: int = 40000
var _money_label: Label = null
var inventory_bag: Dictionary = {}
var _bag_btn: Button = null
var _bag_panel: PanelContainer = null
var _bag_list_vbox: VBoxContainer = null
var _phone_btn: Button = null

var _dizzy_vignette: ColorRect = null
var _dizzy_warn_lbl: Label = null
var _dizzy_phase: float = 0.0
var _autosave_timer: float = 15.0

# MP3 Player State
var _mp3_player: AudioStreamPlayer = null
var _mp3_tracks: Array[Dictionary] = []
var _mp3_idx: int = 0

# Venom / Poison State (For Scorpion, Snake & Desert Creatures)
var venom_level: float = 0.0
var venom_source: String = ""
var _venom_vignette: ColorRect = null
var _venom_warn_lbl: Label = null
var _venom_pulse_t: float = 0.0

# Death & Game Over UI
var is_dead: bool = false
var _last_damage_cause: String = "Desert Hazards"
var _gameover_panel: Control = null
var _gameover_stats_lbl: Label = null
var _spawn_transform: Transform3D = Transform3D.IDENTITY

# Mini-Map, Compass & Settings Menu
var _minimap: Control = null
var _map_click_btn: Button = null
var _pause_btn: Button = null
var _pause_menu_overlay: Control = null
var _pause_menu_panel: PanelContainer = null
var _is_paused: bool = false
var _settings_btn: Button = null
var _settings_hold_t: float = 0.0
var _settings_holding: bool = false
var _dist_label: Label = null
var _compass_label: Label = null
var _damage_vignette: ColorRect = null
var _scope_overlay: Control = null
var _settings_backdrop: ColorRect = null
var _settings_panel: PanelContainer = null
var _settings_cd_ms: int = 0
var _save_in_progress: bool = false

# Settings State
var drag_sensitivity: float = 0.005
var _render_scale: float = 1.0
var _shadows_enabled: bool = true
var _fog_enabled: bool = true
var _msaa_level: int = 0
var _target_fps: int = 60
var _master_volume: float = 0.85
var _veh_steer_mode_idx: int = 1
var _veh_steer_sens: float = 16.0

# Weapon Card & Procedural Audio Players
var _weapon_card: PanelContainer = null
var _weapon_name_lbl: Label = null
var _weapon_ammo_lbl: Label = null
var _quick_slot_btns: Dictionary = {}
var _sfx_player: AudioStreamPlayer = null
var _reload_sfx_player: AudioStreamPlayer = null
var _step_sfx_player: AudioStreamPlayer = null
var _action_sfx_player: AudioStreamPlayer = null
var _sfx_bank: Dictionary = {}

# Crosshair & Hitmarker
var cross_top: Line2D = null
var cross_bottom: Line2D = null
var cross_right: Line2D = null
var cross_left: Line2D = null
var _hit_lines: Array[Line2D] = []
var _hitmarker_timer: float = 0.0
var inspect_hud_label: Label = null

# Right Context Stack
var _right_context_stack: VBoxContainer = null
var V_enter_button: Button = null
var _door_btn: Button = null
var _door_btn_style_closed: StyleBoxFlat = null
var _door_btn_style_open: StyleBoxFlat = null
var _diggi_btn: Button = null
var _hand_btn: Button = null
var _use_btn: Button = null

# Bottom-Right Combat & Movement Buttons
var _jump_btn: Button = null
var _sprint_btn: Button = null
var _fire_btn: Button = null
var _aim_btn: Button = null
var _reload_btn: Button = null

# Interaction & Combat State
var hand_btn_cd_ms: int = 0
var door_btn_cd_ms: int = 0
var current_gun: Node3D = null
var current_gun_key: String = ""
var carried_item: Node3D = null
var carried_original_parent: Node = null
var _carried_mesh_center: Vector3 = Vector3.ZERO
var hovered_slot: PartSlot = null
var nearby_vehicle: Node3D = null
var _driven_vehicle: Node3D = null

var is_aiming: bool = false
var is_moving: bool = false
var is_sprinting: bool = false
var is_driving: bool = false
var is_transitioning_vehicle: bool = false
var is_firing_held: bool = false
var cross_tween: Tween
var _base_fov: float = 75.0

# Locomotion, Footstep Sync & Procedural Action Animation State
var _head_base_pos: Vector3 = Vector3.ZERO
var _cam_base_pos: Vector3 = Vector3.ZERO
var _walk_bob_t: float = 0.0
var _prev_step_phase: float = 0.0
var _land_dip: float = 0.0
var _land_pitch: float = 0.0
var _was_on_floor: bool = true
var _last_air_vy: float = 0.0
var _pour_anim_t: float = 0.0
var _look_touch_idx: int = -1

var _fp_rig_root: Node3D = null
var _fp_arm_r: Node3D = null
var _fp_arm_l: Node3D = null
var _fp_prop_bottle: Node3D = null
var _fp_prop_food: Node3D = null
var _fp_prop_medkit: Node3D = null
var _fp_prop_syringe: Node3D = null
var _fp_action_name: String = ""
var _fp_action_t: float = 0.0
var _fp_action_dur: float = 1.0

var inspect_timer: float = 0.0
var last_inspect_text: String = ""
var _feedback_until_ms: int = 0

var _focused_openable: Node3D = null
var _focused_hinge: Marker3D = null
var _focused_openable_kind: String = ""

var _focused_diggi: VehicleDiggi = null
var _diggi_place_pos: Vector3 = Vector3.ZERO
var _fps_hands: Node = null

var HP: int = 500
var huger: float = 100.0
var water: float = 100.0
var stamina: float = 100.0
var _hp_drain_accum: float = 0.0


# ==========================================
# INNER CLASS 1: TACTICAL RADAR MINI-MAP VISUAL
# ==========================================
class TacticalMiniMap extends Control:
	var player_ref: Node3D = null
	var road_node: Node = null
	var scan_range: float = 95.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var sz := size
		var center := sz * 0.5
		var radius := minf(sz.x, sz.y) * 0.5 - 3.0

		draw_circle(center, radius, Color(0.04, 0.06, 0.08, 0.88))
		draw_arc(center, radius, 0.0, TAU, 56, Color(1.0, 1.0, 1.0, 0.90), 2.0)
		draw_arc(center, radius * 0.65, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.22), 1.0)
		draw_arc(center, radius * 0.32, 0.0, TAU, 28, Color(1.0, 1.0, 1.0, 0.14), 1.0)

		draw_line(center - Vector2(radius, 0), center + Vector2(radius, 0), Color(1, 1, 1, 0.07), 1.0)
		draw_line(center - Vector2(0, radius), center + Vector2(0, radius), Color(1, 1, 1, 0.07), 1.0)

		if is_instance_valid(player_ref):
			var p_pos := player_ref.global_position
			var p_yaw := player_ref.global_rotation.y
			var scale_f := radius / scan_range

			var cone := PackedVector2Array([
				center,
				center + Vector2(-radius * 0.45, -radius * 0.85),
				center + Vector2(radius * 0.45, -radius * 0.85)
			])
			draw_colored_polygon(cone, Color(0.35, 0.90, 0.60, 0.08))

			if not is_instance_valid(road_node) and get_tree() != null and get_tree().current_scene != null:
				for ch in get_tree().current_scene.find_children("*", "Node", true, false):
					if ch.has_method("get_road_x"):
						road_node = ch
						break

			if is_instance_valid(road_node):
				var pts := PackedVector2Array()
				for i in range(-7, 8):
					var wz := p_pos.z + float(i) * 14.0
					var wx := float(road_node.call("get_road_x", wz))
					var rel := Vector2(wx - p_pos.x, wz - p_pos.z).rotated(p_yaw) * scale_f
					var pt := center + rel
					if pt.distance_to(center) <= radius - 2.0:
						pts.append(pt)
				if pts.size() >= 2:
					draw_polyline(pts, Color(0.92, 0.72, 0.34, 0.72), 4.5, true)

			if get_tree() != null:
				for grp in ["item", "car_part", "coconut", "fruit", "pickup", "flashlight", "money_pickup", "ammo_pickup"]:
					for node in get_tree().get_nodes_in_group(grp):
						if node is Node3D and node.visible:
							var rel_i := Vector2((node as Node3D).global_position.x - p_pos.x, (node as Node3D).global_position.z - p_pos.z)
							if rel_i.length() <= scan_range:
								var dot_p := center + rel_i.rotated(p_yaw) * scale_f
								draw_circle(dot_p, 2.3, Color(0.30, 0.88, 1.0, 0.88))

				for grp_e in ["enemy", "creature", "scorpion", "snake"]:
					for en in get_tree().get_nodes_in_group(grp_e):
						if en is Node3D and en.visible:
							var rel_e := Vector2((en as Node3D).global_position.x - p_pos.x, (en as Node3D).global_position.z - p_pos.z)
							if rel_e.length() <= scan_range:
								var ep := center + rel_e.rotated(p_yaw) * scale_f
								draw_circle(ep, 2.8, Color(1.0, 0.22, 0.22, 0.95))

				for v in get_tree().get_nodes_in_group("vehicle"):
					if v is Node3D:
						var rel_v := Vector2((v as Node3D).global_position.x - p_pos.x, (v as Node3D).global_position.z - p_pos.z)
						if rel_v.length() > scan_range:
							rel_v = rel_v.normalized() * (scan_range - 4.0)
						var vp := center + rel_v.rotated(p_yaw) * scale_f
						draw_rect(Rect2(vp - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), Color(1.0, 0.62, 0.16), true)
						draw_rect(Rect2(vp - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), Color.WHITE, false, 1.0)

			var north_dir := Vector2(0.0, -1.0).rotated(p_yaw)
			var n_pos := center + north_dir * (radius - 7.0)
			draw_circle(n_pos, 4.5, Color(0.92, 0.22, 0.18, 0.95))

		var arrow := PackedVector2Array([
			center + Vector2(0.0, -7.5),
			center + Vector2(5.2, 5.5),
			center + Vector2(0.0, 2.2),
			center + Vector2(-5.2, 5.5)
		])
		draw_colored_polygon(arrow, Color(0.30, 1.0, 0.52))


# ==========================================
# INNER CLASS 2: FORWARD-ALIGNED 3D WEAPON (USP / M4A1 / L96)
# ==========================================
class InbuiltWeapon3D extends Node3D:
	var gun_key: String = "USP"
	var display_name: String = "USP .45"
	var mag_size: int = 12
	var mag_ammo: int = 12
	var reserve_ammo: int = 120
	var fire_interval: float = 0.22
	var damage: int = 28
	var zoom_fov: float = 55.0
	var is_sniper: bool = false

	var on_shot_callback: Callable
	var on_reload_callback: Callable
	var on_ammo_changed: Callable

	var _fire_cd: float = 0.0
	var _recoil: float = 0.0
	var _flash_t: float = 0.0
	var _reload_t: float = 0.0
	var _is_reloading: bool = false
	var _aiming: bool = false

	var _gun_pivot: Node3D = null
	var _slide_mesh: MeshInstance3D = null
	var _muzzle_marker: Marker3D = null
	var _flash_mesh: MeshInstance3D = null
	var _flash_light: OmniLight3D = null

	func setup(p_key: String, flip_180: bool = false) -> void:
		gun_key = p_key
		var low := p_key.to_lower()
		if low.contains("l96"):
			display_name = "L96A1 SNIPER"
			mag_size = 5
			mag_ammo = 5
			reserve_ammo = 60
			fire_interval = 0.95
			damage = 200
			zoom_fov = 25.0
			is_sniper = true
		elif low.contains("m4"):
			display_name = "M4A1 CARBINE"
			mag_size = 30
			mag_ammo = 30
			reserve_ammo = 240
			fire_interval = 0.11
			damage = 34
			zoom_fov = 48.0
			is_sniper = false
		else:
			display_name = "USP .45"
			mag_size = 12
			mag_ammo = 12
			reserve_ammo = 120
			fire_interval = 0.20
			damage = 28
			zoom_fov = 56.0
			is_sniper = false

		_build_3d_gun_mesh(flip_180)

	func _mat(col: Color, rough: float = 0.38, metal: float = 0.78, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
		if emit_pwr > 0.0:
			m.emission_enabled = true
			m.emission = emit
			m.emission_energy_multiplier = emit_pwr
		return m

	func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = pos
		mi.rotation_degrees = rot_deg
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		return mi

	func _box(sz: Vector3) -> BoxMesh:
		var b := BoxMesh.new()
		b.size = sz
		return b

	func _cyl(rt: float, rb: float, h: float) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.top_radius = rt
		c.bottom_radius = rb
		c.height = h
		c.radial_segments = 10
		return c

	func _build_3d_gun_mesh(flip_180: bool) -> void:
		_gun_pivot = Node3D.new()
		if flip_180:
			_gun_pivot.rotation_degrees.y = 180.0
		add_child(_gun_pivot)

		var m_dark := _mat(Color(0.12, 0.13, 0.15), 0.42, 0.82)
		var m_steel := _mat(Color(0.24, 0.26, 0.29), 0.30, 0.88)
		var m_tan := _mat(Color(0.48, 0.39, 0.26), 0.62, 0.18)
		var m_od := _mat(Color(0.22, 0.29, 0.18), 0.60, 0.20)
		var m_dot := _mat(Color(1.0, 0.15, 0.12), 0.2, 0.0, Color(1.0, 0.12, 0.10), 4.0)
		var m_flash := _mat(Color(1.0, 0.85, 0.35), 0.2, 0.0, Color(1.0, 0.72, 0.22), 5.5)

		var muzzle_z := -0.28

		if is_sniper:
			_part(_gun_pivot, _box(Vector3(0.042, 0.068, 0.24)), m_od, Vector3(0.0, -0.015, 0.18))
			_part(_gun_pivot, _box(Vector3(0.044, 0.064, 0.44)), m_od, Vector3(0.0, -0.010, -0.14))
			_part(_gun_pivot, _box(Vector3(0.036, 0.085, 0.044)), m_dark, Vector3(0.0, -0.055, 0.04), Vector3(14.0, 0.0, 0.0))
			_part(_gun_pivot, _cyl(0.013, 0.015, 0.44), m_steel, Vector3(0.0, 0.025, -0.54), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _cyl(0.019, 0.019, 0.06), m_dark, Vector3(0.0, 0.025, -0.77), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _cyl(0.022, 0.022, 0.26), m_dark, Vector3(0.0, 0.062, -0.12), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _cyl(0.029, 0.022, 0.06), m_dark, Vector3(0.0, 0.062, -0.26), Vector3(90.0, 0.0, 0.0))
			_slide_mesh = _part(_gun_pivot, _cyl(0.008, 0.008, 0.06), m_steel, Vector3(0.028, 0.028, 0.0), Vector3(0.0, 0.0, 90.0))
			muzzle_z = -0.82
		elif gun_key.to_lower().contains("m4"):
			_part(_gun_pivot, _box(Vector3(0.036, 0.072, 0.20)), m_dark, Vector3(0.0, -0.008, 0.16))
			_part(_gun_pivot, _box(Vector3(0.040, 0.062, 0.24)), m_dark, Vector3(0.0, 0.0, -0.04))
			_part(_gun_pivot, _box(Vector3(0.034, 0.092, 0.042)), m_dark, Vector3(0.0, -0.062, 0.04), Vector3(14.0, 0.0, 0.0))
			_part(_gun_pivot, _box(Vector3(0.032, 0.115, 0.050)), m_steel, Vector3(0.0, -0.078, -0.07), Vector3(-12.0, 0.0, 0.0))
			_part(_gun_pivot, _box(Vector3(0.042, 0.048, 0.22)), m_tan, Vector3(0.0, 0.008, -0.25))
			_part(_gun_pivot, _cyl(0.013, 0.013, 0.16), m_steel, Vector3(0.0, 0.012, -0.42), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _cyl(0.017, 0.017, 0.045), m_dark, Vector3(0.0, 0.012, -0.51), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _box(Vector3(0.034, 0.034, 0.068)), m_dark, Vector3(0.0, 0.048, -0.06))
			_part(_gun_pivot, _box(Vector3(0.005, 0.005, 0.005)), m_dot, Vector3(0.0, 0.050, -0.06))
			_slide_mesh = _part(_gun_pivot, _box(Vector3(0.012, 0.012, 0.04)), m_steel, Vector3(0.022, 0.015, -0.04))
			muzzle_z = -0.55
		else:
			_part(_gun_pivot, _box(Vector3(0.032, 0.092, 0.042)), m_dark, Vector3(0.0, -0.044, 0.03), Vector3(14.0, 0.0, 0.0))
			_part(_gun_pivot, _box(Vector3(0.030, 0.024, 0.17)), m_dark, Vector3(0.0, 0.010, -0.04))
			_slide_mesh = _part(_gun_pivot, _box(Vector3(0.032, 0.028, 0.175)), m_steel, Vector3(0.0, 0.032, -0.04))
			_part(_gun_pivot, _cyl(0.014, 0.014, 0.12), m_dark, Vector3(0.0, 0.030, -0.18), Vector3(90.0, 0.0, 0.0))
			_part(_gun_pivot, _box(Vector3(0.005, 0.005, 0.005)), m_dot, Vector3(0.0, 0.050, -0.10))
			muzzle_z = -0.26

		_muzzle_marker = Marker3D.new()
		_muzzle_marker.position = Vector3(0.0, 0.025, muzzle_z)
		_gun_pivot.add_child(_muzzle_marker)

		_flash_mesh = _part(_gun_pivot, _box(Vector3(0.075, 0.075, 0.09)), m_flash, Vector3(0.0, 0.025, muzzle_z - 0.02), Vector3(0.0, 0.0, 45.0))
		_flash_mesh.visible = false

		_flash_light = OmniLight3D.new()
		_flash_light.position = Vector3(0.0, 0.03, muzzle_z - 0.05)
		_flash_light.light_color = Color(1.0, 0.78, 0.30)
		_flash_light.light_energy = 3.5
		_flash_light.omni_range = 8.0
		_flash_light.shadow_enabled = false
		_flash_light.visible = false
		_gun_pivot.add_child(_flash_light)

	func get_muzzle_world_pos() -> Vector3:
		return _muzzle_marker.global_position if is_instance_valid(_muzzle_marker) else global_position

	func set_aiming(aim_state: bool) -> void:
		_aiming = aim_state

	func shoot() -> bool:
		if _is_reloading or _fire_cd > 0.0:
			return false
		if mag_ammo <= 0:
			reload()
			return false

		mag_ammo -= 1
		_fire_cd = fire_interval
		_recoil = 1.0
		_flash_t = 0.055

		if is_instance_valid(_flash_mesh): _flash_mesh.visible = true
		if is_instance_valid(_flash_light): _flash_light.visible = true
		if on_ammo_changed.is_valid():
			on_ammo_changed.call()
		if on_shot_callback.is_valid():
			on_shot_callback.call(damage, get_muzzle_world_pos())
		return true

	func reload() -> void:
		if _is_reloading or mag_ammo >= mag_size or reserve_ammo <= 0:
			return
		_is_reloading = true
		_reload_t = 1.25
		if on_reload_callback.is_valid():
			on_reload_callback.call()

	func _process(delta: float) -> void:
		if _fire_cd > 0.0:
			_fire_cd = maxf(0.0, _fire_cd - delta)

		if _flash_t > 0.0:
			_flash_t -= delta
			if _flash_t <= 0.0:
				if is_instance_valid(_flash_mesh): _flash_mesh.visible = false
				if is_instance_valid(_flash_light): _flash_light.visible = false

		_recoil = move_toward(_recoil, 0.0, delta * 7.5)

		if _is_reloading:
			_reload_t -= delta
			if _reload_t <= 0.0:
				_is_reloading = false
				var needed := mag_size - mag_ammo
				var take := mini(needed, reserve_ammo)
				mag_ammo += take
				reserve_ammo -= take
				if on_ammo_changed.is_valid():
					on_ammo_changed.call()

		if is_instance_valid(_gun_pivot):
			var target_pos := Vector3(-0.18, 0.06, -0.04) if _aiming else Vector3.ZERO
			var target_rot := Vector3.ZERO
			if _is_reloading:
				target_pos += Vector3(-0.04, -0.08, 0.04)
				target_rot = Vector3(0.32, 0.22, -0.45)
			target_pos += Vector3(0.0, 0.016 * _recoil, 0.065 * _recoil)
			target_rot += Vector3(0.15 * _recoil, 0.0, 0.0)

			var w := clampf(delta * 16.0, 0.0, 1.0)
			_gun_pivot.position = _gun_pivot.position.lerp(target_pos, w)
			_gun_pivot.rotation = _gun_pivot.rotation.lerp(target_rot, w)
			visible = not (_aiming and is_sniper)


# ==========================================
# ALL-IN-ONE PROCEDURAL AUDIO SYNTHESIZER
# ==========================================

func _make_wav_from_samples(samples: PackedFloat32Array, rate: int = 22050) -> AudioStreamWAV:
	var buf := PackedByteArray()
	buf.resize(samples.size() * 2)
	for i in range(samples.size()):
		buf.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = buf
	return wav


func _build_all_procedural_sfx() -> void:
	var rate := 22050
	var rng := RandomNumberGenerator.new()

	rng.seed = 101
	var step_len := int(0.16 * rate)
	var step_s := PackedFloat32Array(); step_s.resize(step_len)
	var prev := 0.0
	for i in range(step_len):
		var t := float(i) / float(rate)
		var env := sin(minf(t / 0.03, 1.0) * PI * 0.5) * exp(-t * 24.0)
		var w := rng.randf_range(-1.0, 1.0)
		prev = lerpf(prev, w, 0.42)
		var thud := sin(TAU * 75.0 * t) * exp(-t * 36.0) * 0.45
		step_s[i] = (prev * 0.65 + thud) * env * 0.65
	_sfx_bank["footstep"] = _make_wav_from_samples(step_s, rate)

	rng.seed = 202
	var jmp_len := int(0.22 * rate)
	var jmp_s := PackedFloat32Array(); jmp_s.resize(jmp_len)
	var ph := 0.0
	for i in range(jmp_len):
		var t := float(i) / float(rate)
		var env := sin(minf(t / 0.04, 1.0) * PI * 0.5) * exp(-t * 14.0)
		ph += (TAU * lerpf(95.0, 175.0, t / 0.22)) / float(rate)
		jmp_s[i] = (sin(ph) * 0.45 + rng.randf_range(-0.35, 0.35)) * env * 0.65
	_sfx_bank["jump"] = _make_wav_from_samples(jmp_s, rate)

	rng.seed = 303
	var lnd_len := int(0.24 * rate)
	var lnd_s := PackedFloat32Array(); lnd_s.resize(lnd_len)
	var lph := 0.0
	for i in range(lnd_len):
		var t := float(i) / float(rate)
		var env := exp(-t * 18.0)
		lph += (TAU * lerpf(110.0, 38.0, clampf(t * 8.0, 0.0, 1.0))) / float(rate)
		lnd_s[i] = (sin(lph) * 0.75 + rng.randf_range(-0.45, 0.45)) * env * 0.80
	_sfx_bank["land"] = _make_wav_from_samples(lnd_s, rate)

	rng.seed = 404
	var drk_len := int(1.10 * rate)
	var drk_s := PackedFloat32Array(); drk_s.resize(drk_len)
	for i in range(drk_len):
		var t := float(i) / float(rate)
		var s := 0.0
		for g_t in [0.18, 0.52, 0.84]:
			var dt = t - g_t
			if dt >= 0.0 and dt < 0.16:
				var f := lerpf(240.0, 520.0, dt / 0.16)
				var env := sin((dt / 0.16) * PI)
				s += (sin(TAU * f * dt) * 0.55 + rng.randf_range(-0.2, 0.2)) * env
		drk_s[i] = s * 0.70
	_sfx_bank["drink"] = _make_wav_from_samples(drk_s, rate)

	rng.seed = 505
	var eat_len := int(1.10 * rate)
	var eat_s := PackedFloat32Array(); eat_s.resize(eat_len)
	for i in range(eat_len):
		var t := float(i) / float(rate)
		var s := 0.0
		if t < 0.07:
			s += sin(TAU * 980.0 * t) * exp(-t * 55.0) * 0.5
		for b_t in [0.22, 0.56, 0.86]:
			var dt = t - b_t
			if dt >= 0.0 and dt < 0.14:
				var env := sin((dt / 0.14) * PI)
				var burst := 1.0 if int(dt * 120.0) % 2 == 0 else 0.35
				s += rng.randf_range(-0.75, 0.75) * env * burst
		eat_s[i] = s * 0.65
	_sfx_bank["eat"] = _make_wav_from_samples(eat_s, rate)

	rng.seed = 606
	var med_len := int(1.05 * rate)
	var med_s := PackedFloat32Array(); med_s.resize(med_len)
	for i in range(med_len):
		var t := float(i) / float(rate)
		var zip_env := exp(-absf(t - 0.30) * 14.0)
		var zip_n := rng.randf_range(-0.45, 0.45) * zip_env
		var chime := 0.0
		if t > 0.45:
			var dt := t - 0.45
			chime = (sin(TAU * 523.25 * dt) + sin(TAU * 659.25 * dt) * 0.7) * exp(-dt * 4.5) * 0.35
		med_s[i] = zip_n + chime
	_sfx_bank["heal"] = _make_wav_from_samples(med_s, rate)

	rng.seed = 707
	var pour_len := int(0.65 * rate)
	var pour_s := PackedFloat32Array(); pour_s.resize(pour_len)
	for i in range(pour_len):
		var t := float(i) / float(rate)
		var glug := 0.5 + 0.5 * sin(TAU * 11.0 * t)
		var f := lerpf(320.0, 620.0, glug)
		var env := sin(minf(t / 0.08, 1.0) * PI * 0.5) * exp(-maxf(0.0, t - 0.35) * 6.0)
		pour_s[i] = (sin(TAU * f * t) * 0.45 + rng.randf_range(-0.35, 0.35)) * env * 0.65
	_sfx_bank["pour"] = _make_wav_from_samples(pour_s, rate)

	rng.seed = 808
	var pk_len := int(0.14 * rate)
	var pk_s := PackedFloat32Array(); pk_s.resize(pk_len)
	for i in range(pk_len):
		var t := float(i) / float(rate)
		pk_s[i] = (sin(TAU * 220.0 * t) * 0.5 + rng.randf_range(-0.4, 0.4)) * exp(-t * 28.0) * 0.65
	_sfx_bank["pick"] = _make_wav_from_samples(pk_s, rate)

	rng.seed = 909
	var dr_len := int(0.32 * rate)
	var dr_s := PackedFloat32Array(); dr_s.resize(dr_len)
	for i in range(dr_len):
		var t := float(i) / float(rate)
		var latch := sin(TAU * 880.0 * t) * exp(-t * 60.0) * 0.55
		var slam := 0.0
		if t > 0.14:
			var dt := t - 0.14
			slam = (sin(TAU * 95.0 * dt) * 0.7 + rng.randf_range(-0.5, 0.5)) * exp(-dt * 22.0) * 0.75
		dr_s[i] = latch + slam
	_sfx_bank["door"] = _make_wav_from_samples(dr_s, rate)

	rng.seed = 1010
	var inj_len := int(0.85 * rate)
	var inj_s := PackedFloat32Array(); inj_s.resize(inj_len)
	for i in range(inj_len):
		var t := float(i) / float(rate)
		var s := 0.0
		if t < 0.05:
			s += sin(TAU * 1450.0 * t) * exp(-t * 70.0) * 0.55
		elif t >= 0.22 and t < 0.58:
			var dt := t - 0.22
			s += rng.randf_range(-0.35, 0.35) * sin((dt / 0.36) * PI)
		elif t >= 0.58:
			var dt2 := t - 0.58
			s += (sin(TAU * 440.0 * dt2) + sin(TAU * 554.37 * dt2) * 0.6) * exp(-dt2 * 5.0) * 0.35
		inj_s[i] = s
	_sfx_bank["inject"] = _make_wav_from_samples(inj_s, rate)

	rng.seed = 1111
	var b_len := int(0.42 * rate)
	var b_s := PackedFloat32Array(); b_s.resize(b_len)
	for i in range(b_len):
		var t := float(i) / float(rate)
		var hiss := rng.randf_range(-0.7, 0.7) * sin(minf(t / 0.05, 1.0) * PI * 0.5) * exp(-t * 7.5)
		var sting := sin(TAU * lerpf(420.0, 140.0, t / 0.42) * t) * exp(-t * 14.0) * 0.55
		b_s[i] = hiss + sting
	_sfx_bank["bite"] = _make_wav_from_samples(b_s, rate)

	var go_len := int(1.35 * rate)
	var go_s := PackedFloat32Array(); go_s.resize(go_len)
	for i in range(go_len):
		var t := float(i) / float(rate)
		var env := exp(-t * 1.8)
		go_s[i] = (sin(TAU * 62.0 * t) * 0.65 + sin(TAU * 93.0 * t) * 0.35) * env * 0.80
	_sfx_bank["gameover"] = _make_wav_from_samples(go_s, rate)

	rng.seed = 1212
	var cam_len := int(0.18 * rate)
	var cam_s := PackedFloat32Array(); cam_s.resize(cam_len)
	for i in range(cam_len):
		var t := float(i) / float(rate)
		var c1 := sin(TAU * 1800.0 * t) * exp(-t * 85.0) * 0.5
		var c2 := sin(TAU * 1400.0 * maxf(0.0, t - 0.07)) * exp(-maxf(0.0, t - 0.07) * 75.0) * 0.5 if t > 0.07 else 0.0
		cam_s[i] = (c1 + c2 + rng.randf_range(-0.25, 0.25) * exp(-t * 45.0)) * 0.75
	_sfx_bank["shutter"] = _make_wav_from_samples(cam_s, rate)

	var rad_len := int(6.0 * rate)
	var rad_s := PackedFloat32Array(); rad_s.resize(rad_len)
	var notes := [220.0, 261.63, 329.63, 293.66, 220.0, 196.0, 246.94, 261.63]
	for i in range(rad_len):
		var t := float(i) / float(rate)
		var beat := int(t * 2.0) % notes.size()
		var sub_t := fmod(t, 0.5)
		var f: float = notes[beat]
		var env := exp(-sub_t * 3.8)
		var bass := sin(TAU * (f * 0.5) * t) * 0.35
		var lead := sin(TAU * f * t) * env * 0.32
		rad_s[i] = (bass + lead) * 0.75
	_sfx_bank["radio_synth"] = _make_wav_from_samples(rad_s, rate)


func _play_sfx(key: String, pitch_min: float = 0.95, pitch_max: float = 1.05, vol_db: float = 0.0) -> void:
	if not _sfx_bank.has(key):
		return
	var player := _step_sfx_player if key == "footstep" else _action_sfx_player
	if not is_instance_valid(player):
		return
	player.stream = _sfx_bank[key]
	player.pitch_scale = randf_range(pitch_min, pitch_max)
	player.volume_db = vol_db
	player.play()


func _synth_gun_shot_wav(gun_key: String) -> AudioStreamWAV:
	var rate := 22050
	var low := gun_key.to_lower()
	var dur := 0.28
	var freq_start := 180.0
	var freq_end := 42.0
	var noise_amt := 0.85
	var body_amt := 0.55
	var echo_amt := 0.18

	if low.contains("l96"):
		dur = 0.72
		freq_start = 155.0
		freq_end = 26.0
		noise_amt = 1.0
		body_amt = 0.90
		echo_amt = 0.45
	elif low.contains("m4"):
		dur = 0.34
		freq_start = 210.0
		freq_end = 48.0
		noise_amt = 0.92
		body_amt = 0.65
		echo_amt = 0.24

	var total_samples := int(dur * rate)
	var samples := PackedFloat32Array()
	samples.resize(total_samples)

	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(gun_key)
	var prev_n := 0.0

	for i in range(total_samples):
		var t := float(i) / float(rate)
		var env := exp(-t * (7.5 if low.contains("l96") else 16.0))
		var punch_env := exp(-t * 42.0)

		var freq := lerpf(freq_start, freq_end, clampf(t * 9.0, 0.0, 1.0))
		phase += (TAU * freq) / float(rate)
		var bass := sin(phase) * punch_env * body_amt

		var white := rng.randf_range(-1.0, 1.0)
		prev_n = lerpf(prev_n, white, 0.55 if low.contains("l96") else 0.72)
		var crack := prev_n * env * noise_amt

		var tail := 0.0
		if t > 0.09:
			tail = sin(phase * 0.5) * exp(-(t - 0.09) * 5.0) * echo_amt

		var bolt := 0.0
		if low.contains("l96") and ((t > 0.44 and t < 0.47) or (t > 0.56 and t < 0.59)):
			bolt = rng.randf_range(-0.4, 0.4)

		samples[i] = (bass + crack + tail + bolt) * 0.85

	return _make_wav_from_samples(samples, rate)


func _synth_reload_wav() -> AudioStreamWAV:
	var rate := 22050
	var dur := 0.95
	var total_samples := int(dur * rate)
	var samples := PackedFloat32Array()
	samples.resize(total_samples)

	var rng := RandomNumberGenerator.new()
	rng.seed = 4049
	for i in range(total_samples):
		var t := float(i) / float(rate)
		var s := 0.0
		for click_t in [0.10, 0.48, 0.78]:
			var dt = t - click_t
			if dt >= 0.0 and dt < 0.06:
				var env := exp(-dt * 85.0)
				s += (sin(TAU * 1350.0 * dt) * 0.4 + rng.randf_range(-0.6, 0.6)) * env
		samples[i] = s

	return _make_wav_from_samples(samples, rate)


# ==========================================
# PHONE SYSTEM BRIDGE HELPERS
# ==========================================
func play_shutter_sfx() -> void:
	_play_sfx("shutter", 0.96, 1.04, 1.0)


func show_toast(msg: String, col: Color = Color.WHITE) -> void:
	_show_feedback(msg, col)


func capture_clean_viewport_image() -> Image:
	if get_viewport() == null:
		return null
	var hud_v := is_instance_valid(_hud_layer) and _hud_layer.visible
	var joy_v := false
	if is_instance_valid(existing_joystick_hud):
		joy_v = bool(existing_joystick_hud.get("visible"))
		existing_joystick_hud.set("visible", false)
	if is_instance_valid(_hud_layer):
		_hud_layer.visible = false
	await RenderingServer.frame_post_draw
	var img: Image = null
	if get_viewport().get_texture() != null:
		var raw := get_viewport().get_texture().get_image()
		if raw != null and not raw.is_empty():
			img = raw.duplicate()
	if is_instance_valid(_hud_layer):
		_hud_layer.visible = hud_v
	if is_instance_valid(existing_joystick_hud):
		existing_joystick_hud.set("visible", joy_v)
	return img


func spawn_amazon_delivery_in_front(prod: Dictionary) -> void:
	await get_tree().create_timer(2.2).timeout
	if is_dead or get_tree() == null or get_tree().current_scene == null:
		return

	var fwd := -global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.01:
		fwd = Vector3.FORWARD
	fwd = fwd.normalized()

	var target_xz: Vector3 = global_position + fwd * 3.0
	var q := PhysicsRayQueryParameters3D.create(target_xz + Vector3(0.0, 12.0, 0.0), target_xz + Vector3(0.0, -35.0, 0.0), 1)
	q.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)

	var spawn_pos: Vector3 = global_position + fwd * 2.8 + Vector3(0.0, 1.2, 0.0)
	if not hit.is_empty():
		var hit_p: Vector3 = hit["position"]
		spawn_pos = hit_p + Vector3(0.0, 0.95, 0.0)

	var node: Node3D = null
	if str(prod["kind"]) == "item":
		var it := SimpleItem.new()
		it.item_type = prod["item_type"]
		node = it
	else:
		var kw := str(prod.get("part_type", prod.get("part_name", ""))).to_lower()
		var part_scenes: Array[PackedScene] = []

		for ch in get_tree().current_scene.find_children("*", "Node", true, false):
			for prop_name in ["extra_part_scenes", "garage_part_scenes"]:
				if prop_name in ch:
					var arr = ch.get(prop_name)
					if arr is Array:
						for sc in arr:
							if sc is PackedScene and not part_scenes.has(sc):
								part_scenes.append(sc)

		var chosen_scene: PackedScene = null
		var matched: Array[PackedScene] = []
		for sc in part_scenes:
			var p_str := sc.resource_path.to_lower()
			if kw == "bonnet" and (p_str.contains("bonnet") or p_str.contains("hood")):
				matched.append(sc)
			elif kw != "" and p_str.contains(kw):
				matched.append(sc)

		if not matched.is_empty():
			chosen_scene = matched[randi() % matched.size()]
		elif not part_scenes.is_empty():
			chosen_scene = part_scenes[randi() % part_scenes.size()]

		if chosen_scene != null:
			var inst := chosen_scene.instantiate()
			if inst is Node3D:
				node = inst as Node3D
		else:
			for existing in get_tree().current_scene.find_children("*", "RigidBody3D", true, false):
				if existing is SimplePart:
					var sp_ex := existing as SimplePart
					var ex_str := (sp_ex.name + " " + sp_ex.part_name).to_lower()
					if kw == "" or ex_str.contains(kw) or (kw == "bonnet" and ex_str.contains("hood")):
						var dup := sp_ex.duplicate() as Node3D
						if dup != null:
							node = dup
							break

		if node != null and node is SimplePart:
			var sp_final := node as SimplePart
			sp_final.is_mounted = false
			sp_final.current_slot = null
			sp_final.condition = 100.0

	if node != null:
		get_tree().current_scene.add_child(node)
		node.global_position = spawn_pos
		if node is RigidBody3D:
			var rb := node as RigidBody3D
			rb.freeze = false
			rb.sleeping = false
			rb.collision_layer = 1
			rb.collision_mask = 1
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, rb.global_transform)
		_play_sfx("land", 0.95, 1.05, 0.0)
		_show_feedback("📦 Amazon Delivered: %s!" % prod["name"], Color(0.35, 1.0, 0.55))
	else:
		_show_feedback("⚠️ Inspector mein Part Scenes (.tscn) add karein!", Color(1.0, 0.45, 0.35))


func _scan_mp3_tracks() -> void:
	_mp3_tracks.clear()
	var ext_music := "/storage/emulated/0/DriveBeyondHorizon/Music" if OS.has_feature("android") else "user://DriveBeyondHorizon/Music"
	for folder in [ext_music, music_folder_path, "user://music"]:
		var dir := DirAccess.open(folder)
		if dir != null:
			dir.list_dir_begin()
			var fn := dir.get_next()
			while fn != "":
				if not dir.current_is_dir() and (fn.to_lower().ends_with(".mp3") or fn.to_lower().ends_with(".ogg") or fn.to_lower().ends_with(".wav")):
					_mp3_tracks.append({ "name": fn.get_basename(), "path": folder.path_join(fn), "builtin": false })
				fn = dir.get_next()
			dir.list_dir_end()
	_mp3_tracks.append({ "name": "Desert Highway FM (Built-in)", "path": "radio_synth", "builtin": true })


func phone_mp3_toggle() -> void:
	if not is_instance_valid(_mp3_player) or _mp3_tracks.is_empty():
		return
	if _mp3_player.playing:
		_mp3_player.stream_paused = not _mp3_player.stream_paused
	else:
		var tr: Dictionary = _mp3_tracks[_mp3_idx]
		if bool(tr.get("builtin", false)):
			var w: AudioStreamWAV = _sfx_bank.get("radio_synth")
			if w != null:
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				_mp3_player.stream = w
				_mp3_player.play()
		else:
			var file_path: String = str(tr["path"])
			var st: AudioStream = _load_external_audio_stream(file_path)
			if st != null:
				_mp3_player.stream = st
				_mp3_player.play()
			else:
				_show_feedback("❌ Audio file load nahi ho paayi!", Color(1.0, 0.35, 0.35))


func _load_external_audio_stream(path: String) -> AudioStream:
	# Agar res:// ka imported asset hai toh normal load use karein
	if path.begins_with("res://") and ResourceLoader.exists(path):
		return load(path) as AudioStream

	if not FileAccess.file_exists(path):
		return null

	var low := path.to_lower()
	if low.ends_with(".mp3"):
		var mp3 := AudioStreamMP3.load_from_file(path)
		return mp3
	elif low.ends_with(".ogg"):
		var ogg := AudioStreamOggVorbis.load_from_file(path)
		return ogg
	elif low.ends_with(".wav"):
		var wav := AudioStreamWAV.load_from_file(path)
		return wav

	return null


func phone_mp3_next() -> void:
	if _mp3_tracks.is_empty():
		return
	_mp3_idx = posmod(_mp3_idx + 1, _mp3_tracks.size())
	if is_instance_valid(_mp3_player):
		_mp3_player.stop()
	phone_mp3_toggle()


func phone_mp3_prev() -> void:
	if _mp3_tracks.is_empty():
		return
	_mp3_idx = posmod(_mp3_idx - 1, _mp3_tracks.size())
	if is_instance_valid(_mp3_player):
		_mp3_player.stop()
	phone_mp3_toggle()


func get_mp3_status_text() -> String:
	if _mp3_tracks.is_empty():
		return "No Tracks"
	var tr: Dictionary = _mp3_tracks[_mp3_idx]
	var st := "STOPPED"
	if is_instance_valid(_mp3_player) and _mp3_player.playing:
		st = "PAUSED" if _mp3_player.stream_paused else "PLAYING 🎶"
	return "Track %d/%d\n%s\n[%s]" % [_mp3_idx + 1, _mp3_tracks.size(), tr["name"], st]


func call_tow_service() -> String:
	var target_veh: Node3D = _driven_vehicle if is_instance_valid(_driven_vehicle) else nearby_vehicle
	if not is_instance_valid(target_veh) and get_tree() != null:
		for v in get_tree().get_nodes_in_group("vehicle"):
			if v is Node3D:
				target_veh = v as Node3D
				break
	if not is_instance_valid(target_veh):
		return "❌ Koi bhi Vehicle nahi mili!"
	if player_money < tow_service_cost:
		return "❌ Balance kam hai! (₹%d chahiye)" % tow_service_cost
	add_money(-tow_service_cost)
	if is_instance_valid(_phone_system):
		_phone_system.log_bank_expense("Tow Crane Service", tow_service_cost)
	var safe_pos: Vector3 = global_position + (-global_transform.basis.z * 4.5) + Vector3(0.0, 1.5, 0.0)
	if target_veh is RigidBody3D:
		var rb := target_veh as RigidBody3D
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.global_position = safe_pos
		rb.global_rotation = Vector3(0.0, global_rotation.y, 0.0)
		rb.sleeping = false
	else:
		target_veh.global_position = safe_pos
		target_veh.global_rotation = Vector3(0.0, global_rotation.y, 0.0)
	return "✅ Vehicle Unstuck & Upright! (-₹%d)" % tow_service_cost


# ==========================================
# UNIVERSAL TOUCH + MOUSE BINDING HELPERS
# ==========================================

func _bind_touch_button(btn: BaseButton, callback: Callable) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	var state := { "last_ms": 0 }
	var trigger := func():
		var now := Time.get_ticks_msec()
		if now - int(state["last_ms"]) < 200:
			return
		state["last_ms"] = now
		callback.call()

	btn.pressed.connect(trigger)
	btn.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed:
			trigger.call()
			btn.accept_event()
	)


func _bind_touch_hold_button(btn: BaseButton, on_down: Callable, on_up: Callable) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.button_down.connect(on_down)
	btn.button_up.connect(on_up)
	btn.focus_exited.connect(on_up)
	btn.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventScreenTouch:
			var st := ev as InputEventScreenTouch
			if st.pressed:
				on_down.call()
			else:
				on_up.call()
			btn.accept_event()
	)


# ==========================================
# INPUT & RIGHT-SIDE SCREEN DRAG
# ==========================================

func _is_blocking_modal_open() -> bool:
	return _is_settings_open() or (is_instance_valid(_bag_panel) and _bag_panel.visible)


func _input(event: InputEvent) -> void:
	if is_dead or is_driving or is_transitioning_vehicle or _is_blocking_modal_open():
		return

	var half_w := get_viewport().get_visible_rect().size.x * 0.45
	var phone_open := is_instance_valid(_phone_system) and _phone_system.is_open()

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var on_phone := phone_open and _phone_system.phone_panel.get_global_rect().has_point(st.position)
			if not on_phone and st.position.x >= half_w and _look_touch_idx == -1:
				_look_touch_idx = st.index
		else:
			if st.index == _look_touch_idx:
				_look_touch_idx = -1

	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		var on_phone2 := phone_open and _phone_system.phone_panel.get_global_rect().has_point(sd.position)
		if sd.index == _look_touch_idx or (not on_phone2 and sd.position.x >= half_w and _look_touch_idx == -1):
			var sens := drag_sensitivity * (0.45 if is_aiming else 1.0)
			rotate_y(-sd.relative.x * sens)
			head.rotate_x(-sd.relative.y * sens)
			head.rotation.x = clampf(head.rotation.x, deg_to_rad(-60), deg_to_rad(70))
			_sync_carried_item_transform()
			if is_instance_valid(_fps_hands) and _fps_hands.has_method("add_look_sway"):
				_fps_hands.call("add_look_sway", sd.relative)

	elif event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_F:
			_on_door_button_pressed()
		elif kc == KEY_E:
			_on_hand_button_pressed()
		elif kc == KEY_B:
			_toggle_bag_panel()
		elif kc == KEY_P:
			if is_instance_valid(_phone_system):
				_phone_system.toggle_phone()
		elif kc == KEY_R:
			if is_instance_valid(current_gun) and current_gun.has_method("reload"):
				current_gun.call("reload")
			else:
				_on_use_button_pressed()
		elif kc == KEY_G:
			_on_diggi_pack_pressed()
		elif kc == KEY_V:
			_on_enter_v_pressed()
		elif kc == KEY_1:
			equip_weapon_by_key("USP")
		elif kc == KEY_2:
			equip_weapon_by_key("M4A1")
		elif kc == KEY_3:
			equip_weapon_by_key("L96")
		elif kc == KEY_X:
			holster_weapon()


func _ready() -> void:
	add_to_group("P")
	_spawn_transform = global_transform
	_injection_count = starting_injections
	player_money = starting_money

	if is_instance_valid(head):
		_head_base_pos = head.position
	if is_instance_valid(camera):
		_cam_base_pos = camera.position
		_base_fov = camera.fov
		camera.current = true

	if is_instance_valid(hand_ray_cast):
		hand_ray_cast.collision_mask |= (1 | 8)
		hand_ray_cast.collide_with_areas = true

	if hand_for_gun_only == null and is_instance_valid(head):
		hand_for_gun_only = Node3D.new()
		hand_for_gun_only.name = "gun_hand"
		hand_for_gun_only.position = Vector3(0.18, -0.18, -0.34)
		head.add_child(hand_for_gun_only)

	if is_instance_valid(hand_for_gun_only):
		for ch in hand_for_gun_only.get_children():
			if ch is Node3D:
				ch.visible = false

	_build_all_procedural_sfx()

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "InbuiltWeaponFireSFX"
	add_child(_sfx_player)

	_reload_sfx_player = AudioStreamPlayer.new()
	_reload_sfx_player.name = "InbuiltWeaponReloadSFX"
	_reload_sfx_player.stream = _synth_reload_wav()
	add_child(_reload_sfx_player)

	_step_sfx_player = AudioStreamPlayer.new()
	_step_sfx_player.name = "InbuiltFootstepSFX"
	add_child(_step_sfx_player)

	_action_sfx_player = AudioStreamPlayer.new()
	_action_sfx_player.name = "InbuiltActionSFX"
	add_child(_action_sfx_player)

	_mp3_player = AudioStreamPlayer.new()
	_mp3_player.name = "PhoneMP3MusicPlayer"
	add_child(_mp3_player)

	_fps_hands = find_child("*FPSHands*", true, false)
	if _fps_hands == null and is_instance_valid(camera):
		for ch in camera.get_children():
			if ch.has_method("play_pick"):
				_fps_hands = ch
				break

	_build_inbuilt_fp_action_rig()
	_init_default_bag_items()
	_scan_mp3_tracks()

	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "AAASurvivorHUDLayer"
	_hud_layer.layer = 120
	_hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_hud_layer)

	hud = Control.new()
	hud.name = "AAASurvivorHUD"
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(hud)

	_build_complete_aaa_hud()
	_phone_system = DesertPhoneSystem.new()
	_phone_system.setup(self, hud)

	animate_crosshair(false)
	_refresh_weapon_hud()
	_refresh_consumable_buttons()

	# Save file ko automatically load karein
	var gsm := get_node_or_null("/root/GameSaveManager")
	if gsm != null and gsm.has_method("apply_pending_save_to_world"):
		gsm.call_deferred("apply_pending_save_to_world")


func _notification(what: int) -> void:
	# Android / Play Store par app pause ya band hone par turant save karein
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		var gsm := get_node_or_null("/root/GameSaveManager")
		if gsm != null and gsm.has_method("save_full_game"):
			gsm.call("save_full_game")


func _on_timer_timeout() -> void:
	if is_dead:
		return
	if is_instance_valid(_hp_bar):
		_hp_bar.value = HP
	if is_instance_valid(_hunger_bar):
		_hunger_bar.value = huger
	if is_instance_valid(_water_bar):
		_water_bar.value = water


# ==========================================
# 0. INVENTORY / BAG SYSTEM
# ==========================================

func _init_default_bag_items() -> void:
	inventory_bag = {
		"coconut": {
			"name": "Fresh Coconut",
			"icon": "🥥",
			"count": 3,
			"water": 38.0,
			"hunger": 14.0,
			"hp": 15,
			"antivenom": false,
			"desc": "Meetha nariyal pani + thodi bhookh (+38 H2O, +14 FOOD)"
		},
		"desert_fruit": {
			"name": "Wild Desert Fruit",
			"icon": "🍎",
			"count": 4,
			"water": 15.0,
			"hunger": 32.0,
			"hp": 10,
			"antivenom": false,
			"desc": "Taza phal, bhookh aur kamzori mitata hai (+32 FOOD, +15 H2O)"
		},
		"flashlight": {
			"name": "Tactical Flashlight",
			"icon": "🔦",
			"count": 1,
			"water": 0.0,
			"hunger": 0.0,
			"hp": 0,
			"antivenom": false,
			"desc": "Haath mein lete hi light ON, bag/drop mein OFF"
		},
		"water_bottle": {
			"name": "Mineral Water",
			"icon": "💧",
			"count": _water_count,
			"water": 45.0,
			"hunger": 0.0,
			"hp": 5,
			"antivenom": false,
			"desc": "Saaf peene ka pani (+45 H2O)"
		},
		"ration_food": {
			"name": "Survival Ration",
			"icon": "🥫",
			"count": _food_count,
			"water": -4.0,
			"hunger": 45.0,
			"hp": 12,
			"antivenom": false,
			"desc": "Heavy meal pack (+45 FOOD)"
		},
		"medkit": {
			"name": "First-Aid Medkit",
			"icon": "🩹",
			"count": _medkit_count,
			"water": 0.0,
			"hunger": 0.0,
			"hp": 140,
			"antivenom": false,
			"desc": "Chot aur HP tezi se bharta hai (+140 HP)"
		},
		"injection": {
			"name": "Antivenom Injection",
			"icon": "💉",
			"count": _injection_count,
			"water": 0.0,
			"hunger": 0.0,
			"hp": 60,
			"antivenom": true,
			"desc": "Scorpion/Snake ka zeher khatam karta hai (+60 HP)"
		}
	}


func _sync_bag_and_quick_counts(from_bag: bool = true) -> void:
	if from_bag:
		if inventory_bag.has("medkit"): _medkit_count = int(inventory_bag["medkit"]["count"])
		if inventory_bag.has("ration_food"): _food_count = int(inventory_bag["ration_food"]["count"])
		if inventory_bag.has("water_bottle"): _water_count = int(inventory_bag["water_bottle"]["count"])
		if inventory_bag.has("injection"): _injection_count = int(inventory_bag["injection"]["count"])
	else:
		if inventory_bag.has("medkit"): inventory_bag["medkit"]["count"] = _medkit_count
		if inventory_bag.has("ration_food"): inventory_bag["ration_food"]["count"] = _food_count
		if inventory_bag.has("water_bottle"): inventory_bag["water_bottle"]["count"] = _water_count
		if inventory_bag.has("injection"): inventory_bag["injection"]["count"] = _injection_count
	_refresh_consumable_buttons()
	_refresh_bag_ui()


func add_item_to_bag(item_id: String, amount: int = 1) -> void:
	if not inventory_bag.has(item_id):
		return
	inventory_bag[item_id]["count"] = maxi(0, int(inventory_bag[item_id]["count"]) + amount)
	_sync_bag_and_quick_counts(true)
	_play_sfx("pick", 0.96, 1.06, -1.0)
	_show_feedback("Bag mein rakha: %s %s (+%d)" % [inventory_bag[item_id]["icon"], inventory_bag[item_id]["name"], amount], Color(0.40, 1.0, 0.58))


func add_money(amount: int) -> void:
	player_money = maxi(0, player_money + amount)
	if is_instance_valid(_money_label):
		_money_label.text = "₹%d  " % player_money


func equip_flashlight_from_bag() -> void:
	if is_dead or is_driving or is_transitioning_vehicle:
		return
	if not inventory_bag.has("flashlight") or int(inventory_bag["flashlight"]["count"]) <= 0:
		_show_feedback("Bag mein Flashlight nahi hai!", Color(1.0, 0.35, 0.35))
		return

	if is_instance_valid(carried_item) and carried_item is SimpleItem and (carried_item as SimpleItem).item_type == SimpleItem.ItemType.FLASHLIGHT:
		var old_fl := carried_item as SimpleItem
		old_fl.turn_off_flashlight()
		_clear_carry_state()
		old_fl.queue_free()
		if is_instance_valid(_bag_panel): _bag_panel.visible = false
		_show_feedback("🔦 Flashlight Bag mein rakhi (OFF)", Color(0.85, 0.90, 0.95))
		return

	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()

	inventory_bag["flashlight"]["count"] = int(inventory_bag["flashlight"]["count"]) - 1
	_refresh_bag_ui()
	if is_instance_valid(_bag_panel): _bag_panel.visible = false

	var fl := SimpleItem.new()
	fl.name = "BagFlashlight"
	fl.item_type = SimpleItem.ItemType.FLASHLIGHT
	get_tree().current_scene.add_child(fl)
	pick_up_item(fl)
	_show_feedback("🔦 Flashlight ON!", Color(1.0, 0.92, 0.45))


func store_active_flashlight_in_bag() -> bool:
	if not is_instance_valid(carried_item) or not (carried_item is SimpleItem):
		return false
	var fl := carried_item as SimpleItem
	if fl.item_type != SimpleItem.ItemType.FLASHLIGHT:
		return false

	fl.turn_off_flashlight()
	_clear_carry_state()
	fl.queue_free()
	add_item_to_bag("flashlight", 1)
	_show_feedback("🔦 Flashlight Bag mein rakh di (Light OFF)", Color(0.75, 0.92, 1.0))
	return true


func use_bag_item(item_id: String) -> void:
	if is_dead or not inventory_bag.has(item_id):
		return
	if item_id == "flashlight":
		equip_flashlight_from_bag()
		return

	var item: Dictionary = inventory_bag[item_id]
	if int(item["count"]) <= 0:
		_show_feedback("Ye item bag mein khatam ho gaya hai!", Color(1.0, 0.35, 0.35))
		return

	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()

	item["count"] = int(item["count"]) - 1
	_sync_bag_and_quick_counts(true)

	add_water(float(item["water"]))
	add_food(float(item["hunger"]))
	add_hp(int(item["hp"]))

	if bool(item["antivenom"]):
		venom_level = 0.0
		venom_source = ""
		_play_fp_action("inject", 1.25)
		_play_sfx("inject", 0.96, 1.04, 1.0)
		_show_feedback("💉 Antivenom Injected! Venom Khatam (+60 HP)", Color(0.45, 1.0, 0.72))
	elif item_id == "coconut" or item_id == "water_bottle":
		_play_fp_action("drink", 1.30)
		_play_sfx("drink", 0.96, 1.04, 0.0)
		_show_feedback("%s %s Piya! (H2O: %d%%)" % [item["icon"], item["name"], int(water)], Color(0.30, 0.85, 1.0))
	elif item_id == "medkit":
		_play_fp_action("heal", 1.35)
		_play_sfx("heal", 0.98, 1.03, 0.0)
		_show_feedback("🩹 Medkit Use Kiya! (HP: %d)" % HP, Color(0.35, 1.0, 0.45))
	else:
		_play_fp_action("eat", 1.25)
		_play_sfx("eat", 0.96, 1.04, 0.0)
		_show_feedback("%s %s Khaya! (FOOD: %d%%)" % [item["icon"], item["name"], int(huger)], Color(1.0, 0.75, 0.28))


func _toggle_bag_panel() -> void:
	if is_dead or is_driving or is_transitioning_vehicle:
		return
	if not is_instance_valid(_bag_panel):
		return
	var next_v := not _bag_panel.visible
	_bag_panel.visible = next_v
	if next_v:
		if is_instance_valid(_settings_panel): _settings_panel.visible = false
		if is_instance_valid(_settings_backdrop): _settings_backdrop.visible = false
		_refresh_bag_ui()
		_bag_panel.move_to_front()
		_set_fire_held(false)


func _refresh_bag_ui() -> void:
	if not is_instance_valid(_bag_list_vbox):
		return
	for ch in _bag_list_vbox.get_children():
		ch.queue_free()

	for item_id in inventory_bag.keys():
		var item: Dictionary = inventory_bag[item_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.09, 0.13, 0.92), Color(0.35, 0.55, 0.75, 0.35), 8, 1))
		_bag_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info_lbl := Label.new()
		info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_lbl.text = "%s %s   [x%d]\n%s" % [item["icon"], item["name"], int(item["count"]), item["desc"]]
		info_lbl.add_theme_font_size_override("font_size", 12)
		info_lbl.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98) if int(item["count"]) > 0 else Color(0.50, 0.54, 0.60))
		row.add_child(info_lbl)

		var btn_txt := "EQUIP" if item_id == "flashlight" else "USE"
		var use_b := _make_action_btn("UseBag_%s" % item_id, btn_txt, Color(0.10, 0.32, 0.18, 0.95), Color(0.35, 0.95, 0.52, 0.85), 12, row)
		use_b.custom_minimum_size = Vector2(74, 40)
		use_b.disabled = int(item["count"]) <= 0
		var cap_id: String = item_id
		_bind_touch_button(use_b, func(): use_bag_item(cap_id))


# ==========================================
# 1. DAY/NIGHT TIME CHECK + VENOM BITE + ANTIVENOM INJECTION + GAME OVER
# ==========================================
func _is_night_time() -> bool:
	var root := get_tree().current_scene
	if root == null:
		return false

	for node in root.find_children("*", "Node", true, false):
		if "is_night" in node:
			var val = node.get("is_night")
			if val is Callable:
				return val.call() == true
			return val == true
		if "time_of_day" in node:
			var t_val = node.get("time_of_day")
			var t := float(t_val.call() if t_val is Callable else t_val)
			return t >= 19.0 or t < 6.0

	for sun in root.find_children("*", "DirectionalLight3D", true, false):
		var dl := sun as DirectionalLight3D
		if dl.visible:
			var sun_dir := -dl.global_basis.z
			return sun_dir.y > 0.05 or dl.light_energy < 0.25

	return false


func apply_venom_bite(creature_name: String = "Scorpion", venom_amount: float = 30.0, initial_bite_dmg: int = 25) -> void:
	if is_dead:
		return
	venom_source = creature_name.capitalize()
	venom_level = clampf(venom_level + venom_amount, 0.0, 100.0)
	_last_damage_cause = "%s Venom" % venom_source
	_play_sfx("bite", 0.92, 1.08, 2.0)
	take_damage(float(initial_bite_dmg), _last_damage_cause)
	_show_feedback("%s BITE! VENOM ACTIVE — USE +INJ!" % venom_source.to_upper(), Color(0.85, 0.30, 1.0))


func use_antivenom_injection() -> bool:
	if is_dead:
		return false
	if _injection_count <= 0:
		_show_feedback("No Antivenom Injections left!", Color(1.0, 0.35, 0.35))
		return false
	if venom_level <= 0.1 and HP >= 480:
		_show_feedback("No Venom in blood!", Color(0.95, 0.85, 0.35))
		return false

	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()

	_injection_count -= 1
	_sync_bag_and_quick_counts(false)
	venom_level = 0.0
	venom_source = ""
	add_hp(60)
	_play_fp_action("inject", 1.25)
	_play_sfx("inject", 0.96, 1.04, 1.0)
	_show_feedback("Antivenom Injected! Venom Cured (+60 HP)", Color(0.45, 1.0, 0.72))
	return true


func add_injection(count: int = 1) -> void:
	_injection_count = maxi(0, _injection_count + count)
	_sync_bag_and_quick_counts(false)


func _trigger_game_over(cause: String = "") -> void:
	if is_dead:
		return
	is_dead = true
	if cause != "":
		_last_damage_cause = cause

	_set_fire_held(false)
	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()
	if is_instance_valid(_settings_panel): _settings_panel.visible = false
	if is_instance_valid(_settings_backdrop): _settings_backdrop.visible = false
	if is_instance_valid(_bag_panel): _bag_panel.visible = false
	if is_instance_valid(_phone_system) and _phone_system.is_open(): _phone_system.toggle_phone()

	_play_sfx("gameover", 0.95, 1.0, 2.0)

	if is_instance_valid(head):
		var tw := create_tween().set_parallel(true)
		tw.tween_property(head, "position:y", 0.25, 0.65)
		tw.tween_property(head, "rotation:z", deg_to_rad(32.0), 0.65)

	if is_instance_valid(_gameover_stats_lbl):
		var km := Vector2(global_position.x, global_position.z).length() / 1000.0
		_gameover_stats_lbl.text = "Cause: %s   |   Distance: %.2f KM" % [_last_damage_cause, km]

	if is_instance_valid(_gameover_panel):
		_gameover_panel.visible = true
		_gameover_panel.move_to_front()


func respawn_player() -> void:
	is_dead = false
	HP = 500
	huger = 100.0
	water = 100.0
	stamina = 100.0
	venom_level = 0.0
	venom_source = ""
	_last_damage_cause = "Desert Hazards"

	if _injection_count <= 0:
		_injection_count = 2
	if _water_count <= 0:
		_water_count = 3
	if _food_count <= 0:
		_food_count = 3
	_sync_bag_and_quick_counts(false)

	velocity = Vector3.ZERO
	if is_instance_valid(head):
		head.position = _head_base_pos
		head.rotation = Vector3.ZERO
	if is_instance_valid(camera):
		camera.position = _cam_base_pos
		camera.rotation = Vector3.ZERO
	if is_instance_valid(_venom_vignette):
		_venom_vignette.color.a = 0.0
	if is_instance_valid(_dizzy_vignette):
		_dizzy_vignette.color.a = 0.0
	if is_instance_valid(_gameover_panel):
		_gameover_panel.visible = false


# ==========================================
# 2. INBUILT FIRST-PERSON HANDS & PROPS RIG
# ==========================================

func _fp_mat(col: Color, rough: float = 0.75, metal: float = 0.1) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


func _fp_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build_inbuilt_fp_action_rig() -> void:
	if not is_instance_valid(camera):
		return
	_fp_rig_root = Node3D.new()
	_fp_rig_root.name = "InbuiltFPActionRig"
	_fp_rig_root.visible = false
	camera.add_child(_fp_rig_root)

	var m_sleeve := _fp_mat(Color(0.52, 0.39, 0.24), 0.90)
	var m_skin := _fp_mat(Color(0.76, 0.56, 0.42), 0.72)
	var m_glove := _fp_mat(Color(0.16, 0.15, 0.14), 0.85)
	var m_water := _fp_mat(Color(0.18, 0.58, 0.92), 0.22)
	var m_white := _fp_mat(Color(0.94, 0.95, 0.97), 0.45)
	var m_tin := _fp_mat(Color(0.72, 0.74, 0.76), 0.35, 0.75)
	var m_food_lbl := _fp_mat(Color(0.82, 0.34, 0.14), 0.70)
	var m_med_red := _fp_mat(Color(0.84, 0.16, 0.14), 0.45)
	var m_serum := _fp_mat(Color(0.28, 0.92, 0.55), 0.20)
	var m_steel := _fp_mat(Color(0.80, 0.84, 0.88), 0.25, 0.90)

	_fp_arm_r = Node3D.new()
	_fp_arm_r.position = Vector3(0.22, -0.26, -0.18)
	_fp_rig_root.add_child(_fp_arm_r)

	var cap_sl := CapsuleMesh.new(); cap_sl.radius = 0.048; cap_sl.height = 0.24
	var cap_sk := CapsuleMesh.new(); cap_sk.radius = 0.040; cap_sk.height = 0.22
	var box_palm := BoxMesh.new(); box_palm.size = Vector3(0.045, 0.075, 0.085)

	_fp_mesh(_fp_arm_r, cap_sl, m_sleeve, Vector3(0.0, 0.0, 0.06), Vector3(90.0, 0.0, 0.0))
	_fp_mesh(_fp_arm_r, cap_sk, m_skin, Vector3(0.0, 0.0, -0.12), Vector3(90.0, 0.0, 0.0))
	_fp_mesh(_fp_arm_r, box_palm, m_glove, Vector3(0.0, 0.0, -0.24))

	_fp_arm_l = Node3D.new()
	_fp_arm_l.position = Vector3(-0.22, -0.28, -0.18)
	_fp_rig_root.add_child(_fp_arm_l)
	_fp_mesh(_fp_arm_l, cap_sl, m_sleeve, Vector3(0.0, 0.0, 0.06), Vector3(90.0, 0.0, 0.0))
	_fp_mesh(_fp_arm_l, cap_sk, m_skin, Vector3(0.0, 0.0, -0.12), Vector3(90.0, 0.0, 0.0))
	_fp_mesh(_fp_arm_l, box_palm, m_glove, Vector3(0.0, 0.0, -0.24))

	_fp_prop_bottle = Node3D.new()
	_fp_prop_bottle.position = Vector3(-0.02, 0.05, -0.26)
	_fp_prop_bottle.visible = false
	_fp_arm_r.add_child(_fp_prop_bottle)
	var b_cyl := CylinderMesh.new(); b_cyl.top_radius = 0.042; b_cyl.bottom_radius = 0.042; b_cyl.height = 0.16; b_cyl.radial_segments = 12
	var b_cap := CylinderMesh.new(); b_cap.top_radius = 0.018; b_cap.bottom_radius = 0.022; b_cap.height = 0.035; b_cap.radial_segments = 10
	_fp_mesh(_fp_prop_bottle, b_cyl, m_water, Vector3.ZERO)
	_fp_mesh(_fp_prop_bottle, b_cap, m_white, Vector3(0.0, 0.095, 0.0))

	_fp_prop_food = Node3D.new()
	_fp_prop_food.position = Vector3(-0.02, 0.04, -0.26)
	_fp_prop_food.visible = false
	_fp_arm_r.add_child(_fp_prop_food)
	var f_cyl := CylinderMesh.new(); f_cyl.top_radius = 0.045; f_cyl.bottom_radius = 0.045; f_cyl.height = 0.095; f_cyl.radial_segments = 12
	var f_band := CylinderMesh.new(); f_band.top_radius = 0.046; f_band.bottom_radius = 0.046; f_band.height = 0.065; f_band.radial_segments = 12
	_fp_mesh(_fp_prop_food, f_cyl, m_tin, Vector3.ZERO)
	_fp_mesh(_fp_prop_food, f_band, m_food_lbl, Vector3.ZERO)

	_fp_prop_medkit = Node3D.new()
	_fp_prop_medkit.position = Vector3(0.02, 0.04, -0.26)
	_fp_prop_medkit.visible = false
	_fp_arm_l.add_child(_fp_prop_medkit)
	var m_box := BoxMesh.new(); m_box.size = Vector3(0.14, 0.09, 0.10)
	var m_cross1 := BoxMesh.new(); m_cross1.size = Vector3(0.055, 0.018, 0.01)
	var m_cross2 := BoxMesh.new(); m_cross2.size = Vector3(0.018, 0.055, 0.01)
	_fp_mesh(_fp_prop_medkit, m_box, m_med_red, Vector3.ZERO)
	_fp_mesh(_fp_prop_medkit, m_cross1, m_white, Vector3(0.0, 0.0, -0.052))
	_fp_mesh(_fp_prop_medkit, m_cross2, m_white, Vector3(0.0, 0.0, -0.052))

	_fp_prop_syringe = Node3D.new()
	_fp_prop_syringe.position = Vector3(-0.02, 0.04, -0.25)
	_fp_prop_syringe.visible = false
	_fp_arm_r.add_child(_fp_prop_syringe)
	var s_body := CylinderMesh.new(); s_body.top_radius = 0.016; s_body.bottom_radius = 0.016; s_body.height = 0.12; s_body.radial_segments = 10
	var s_plunger := CylinderMesh.new(); s_plunger.top_radius = 0.008; s_plunger.bottom_radius = 0.008; s_plunger.height = 0.06; s_plunger.radial_segments = 8
	var s_needle := CylinderMesh.new(); s_needle.top_radius = 0.002; s_needle.bottom_radius = 0.003; s_needle.height = 0.05; s_needle.radial_segments = 6
	_fp_mesh(_fp_prop_syringe, s_body, m_serum, Vector3.ZERO)
	_fp_mesh(_fp_prop_syringe, s_plunger, m_white, Vector3(0.0, 0.08, 0.0))
	_fp_mesh(_fp_prop_syringe, s_needle, m_steel, Vector3(0.0, -0.08, 0.0))


func _play_fp_action(act: String, duration: float = 1.25) -> void:
	_fp_action_name = act
	_fp_action_t = 0.0
	_fp_action_dur = duration
	if is_instance_valid(_fp_rig_root):
		_fp_rig_root.visible = true
	if is_instance_valid(_fp_prop_bottle): _fp_prop_bottle.visible = (act == "drink")
	if is_instance_valid(_fp_prop_food): _fp_prop_food.visible = (act == "eat")
	if is_instance_valid(_fp_prop_medkit): _fp_prop_medkit.visible = (act == "heal")
	if is_instance_valid(_fp_prop_syringe): _fp_prop_syringe.visible = (act == "inject")


func _update_fp_action_animation(delta: float) -> void:
	if _fp_action_name == "" or not is_instance_valid(_fp_rig_root):
		return

	_fp_action_t += delta
	var p := clampf(_fp_action_t / maxf(_fp_action_dur, 0.01), 0.0, 1.0)
	var arc := sin(p * PI)

	match _fp_action_name:
		"drink":
			var gulp := sin(p * TAU * 3.0) * 0.12 * arc
			_fp_arm_r.position = Vector3(0.22, -0.26, -0.18).lerp(Vector3(0.04, -0.06, -0.10), arc)
			_fp_arm_r.rotation = Vector3(0.95 * arc + gulp, 0.25 * arc, -0.35 * arc)
			_fp_arm_l.position = Vector3(-0.24, -0.34, -0.16)
			_fp_arm_l.rotation = Vector3(-0.2, 0.0, 0.0)
			if is_instance_valid(head):
				head.rotation.x = clampf(head.rotation.x + gulp * 0.05, deg_to_rad(-60), deg_to_rad(70))

		"eat":
			var chew := absf(sin(p * TAU * 3.5)) * 0.14 * arc
			_fp_arm_r.position = Vector3(0.22, -0.26, -0.18).lerp(Vector3(0.03, -0.08 + chew * 0.2, -0.08), arc)
			_fp_arm_r.rotation = Vector3(0.55 * arc + chew, 0.30 * arc, -0.25 * arc)
			_fp_arm_l.position = Vector3(-0.24, -0.34, -0.16)
			_fp_arm_l.rotation = Vector3(-0.2, 0.0, 0.0)

		"heal":
			var wrap_amt := sin(p * TAU * 2.5) * 0.28 * arc
			_fp_arm_l.position = Vector3(-0.22, -0.28, -0.18).lerp(Vector3(-0.08, -0.14, -0.14), arc)
			_fp_arm_l.rotation = Vector3(0.35 * arc, -0.35 * arc, 0.15 * arc)
			_fp_arm_r.position = Vector3(0.22, -0.26, -0.18).lerp(Vector3(0.02 + wrap_amt * 0.25, -0.14, -0.12), arc)
			_fp_arm_r.rotation = Vector3(0.45 * arc, 0.45 * arc + wrap_amt, -0.40 * arc)

		"inject":
			_fp_arm_l.position = Vector3(-0.22, -0.28, -0.18).lerp(Vector3(-0.06, -0.15, -0.16), arc)
			_fp_arm_l.rotation = Vector3(0.25 * arc, -0.55 * arc, 0.20 * arc)
			var jab := sin(clampf((p - 0.25) / 0.5, 0.0, 1.0) * PI)
			_fp_arm_r.position = Vector3(0.22, -0.26, -0.18).lerp(Vector3(-0.01, -0.11 - jab * 0.04, -0.14), arc)
			_fp_arm_r.rotation = Vector3(-0.65 * arc, 0.45 * arc, 0.55 * arc)

		"door":
			var twist := sin(clampf((p - 0.25) / 0.5, 0.0, 1.0) * PI)
			_fp_arm_r.position = Vector3(0.22, -0.26, -0.18).lerp(Vector3(0.04, -0.10, -0.26), arc)
			_fp_arm_r.rotation = Vector3(0.15 * arc, 0.25 * arc, -0.65 * twist)
			_fp_arm_l.position = Vector3(-0.24, -0.34, -0.16)

	if p >= 1.0:
		_fp_action_name = ""
		_fp_rig_root.visible = false
		if is_instance_valid(_fp_prop_bottle): _fp_prop_bottle.visible = false
		if is_instance_valid(_fp_prop_food): _fp_prop_food.visible = false
		if is_instance_valid(_fp_prop_medkit): _fp_prop_medkit.visible = false
		if is_instance_valid(_fp_prop_syringe): _fp_prop_syringe.visible = false


# ==========================================
# 3. INBUILT WEAPONS (USP / M4A1 / L96) + RAYCAST DAMAGE + TRACERS
# ==========================================

func equip_weapon_by_key(gun_key: String) -> void:
	if is_dead or is_driving or is_transitioning_vehicle:
		return

	if is_instance_valid(carried_item):
		drop_carried_item(false)

	if current_gun_key.to_lower() == gun_key.to_lower() and is_instance_valid(current_gun):
		holster_weapon()
		return

	holster_weapon()
	current_gun_key = gun_key

	var custom_gun: Node3D = null
	if is_instance_valid(hand_for_gun_only):
		for ch in hand_for_gun_only.get_children():
			if ch is Node3D and not (ch is InbuiltWeapon3D) and ch.name.to_lower().contains(gun_key.to_lower()):
				custom_gun = ch as Node3D
				custom_gun.visible = true
				break

	if custom_gun != null:
		current_gun = custom_gun
	else:
		var w := InbuiltWeapon3D.new()
		w.name = "Inbuilt_%s" % gun_key
		w.setup(gun_key, flip_weapon_180)
		if has_meta("extra_ammo_bank"):
			var bank: Dictionary = get_meta("extra_ammo_bank")
			for bk in bank.keys():
				if gun_key.to_lower().contains(str(bk).to_lower()):
					w.reserve_ammo += int(bank[bk])
					bank[bk] = 0
		w.on_shot_callback = _on_inbuilt_weapon_shot
		w.on_reload_callback = func():
			if is_instance_valid(_reload_sfx_player):
				_reload_sfx_player.play()
			if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_reload"):
				_fps_hands.call("play_reload")
		w.on_ammo_changed = _refresh_weapon_hud
		hand_for_gun_only.add_child(w)
		current_gun = w

	if is_instance_valid(_sfx_player):
		_sfx_player.stream = _synth_gun_shot_wav(gun_key)

	_play_sfx("pick", 0.95, 1.05, -2.0)

	if is_instance_valid(_fps_hands):
		_fps_hands.set("hand_mode", 2)
		if _fps_hands.has_method("play_pick"):
			_fps_hands.call("play_pick")

	_refresh_weapon_hud()
	_show_feedback("EQUIPPED: %s" % _get_weapon_title(), Color(0.35, 1.0, 0.55))


func holster_weapon() -> void:
	is_aiming = false
	_set_fire_held(false)
	if is_instance_valid(_scope_overlay):
		_scope_overlay.visible = false

	if is_instance_valid(current_gun):
		if current_gun is InbuiltWeapon3D:
			current_gun.queue_free()
		else:
			current_gun.visible = false

	current_gun = null
	current_gun_key = ""

	if is_instance_valid(_fps_hands):
		_fps_hands.set("hand_mode", 1 if is_instance_valid(carried_item) else 0)

	_refresh_weapon_hud()


func _get_weapon_title() -> String:
	if not is_instance_valid(current_gun):
		return "UNARMED"
	if "display_name" in current_gun:
		return str(current_gun.get("display_name"))
	return current_gun.name.to_upper()


func _set_fire_held(held: bool) -> void:
	is_firing_held = held
	if InputMap.has_action("ui_menu"):
		if held:
			Input.action_press("ui_menu")
		else:
			Input.action_release("ui_menu")


func _on_inbuilt_weapon_shot(dmg: int, muzzle_world: Vector3) -> void:
	animate_crosshair(true, 0.08)
	if is_instance_valid(_sfx_player):
		_sfx_player.pitch_scale = randf_range(0.96, 1.04)
		_sfx_player.play()
	if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_fire"):
		_fps_hands.call("play_fire")

	if not is_instance_valid(camera):
		return

	var origin := camera.global_position
	var end_pos := origin + (-camera.global_basis.z * 220.0)
	var q := PhysicsRayQueryParameters3D.create(origin, end_pos, 1 | 8)
	q.collide_with_bodies = true
	q.collide_with_areas = false
	q.exclude = [get_rid()]

	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var impact_pos := end_pos

	if not hit.is_empty():
		impact_pos = hit.get("position", end_pos)
		var col = hit.get("collider")
		_spawn_impact_spark(impact_pos)

		if col is Node:
			var target_n := col as Node
			var hit_valid := false
			if target_n.has_method("take_damage"):
				target_n.call("take_damage", float(dmg))
				hit_valid = true
			elif target_n.get_parent() != null and target_n.get_parent().has_method("take_damage"):
				target_n.get_parent().call("take_damage", float(dmg))
				hit_valid = true
			elif "HP" in target_n:
				target_n.set("HP", maxi(0, int(target_n.get("HP")) - dmg))
				hit_valid = true

			if hit_valid:
				_trigger_hitmarker()

	_spawn_bullet_tracer(muzzle_world, impact_pos)


func _spawn_bullet_tracer(start_pt: Vector3, end_pt: Vector3) -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	var dist := start_pt.distance_to(end_pt)
	if dist < 0.5:
		return

	var tracer := MeshInstance3D.new()
	var bm := BoxMesh.new()
	var streak_len := minf(dist, 4.2)
	bm.size = Vector3(0.018, 0.018, streak_len)
	tracer.mesh = bm

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.88, 0.42)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.76, 0.24)
	mat.emission_energy_multiplier = 4.8
	tracer.material_override = mat
	tracer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(tracer)

	var dir := (end_pt - start_pt).normalized()
	tracer.global_position = start_pt + dir * (streak_len * 0.5)
	if absf(dir.dot(Vector3.UP)) < 0.99:
		tracer.look_at(end_pt, Vector3.UP)

	var travel_end := end_pt - dir * (streak_len * 0.5)
	var travel_time := clampf(dist / 240.0, 0.04, 0.14)
	var tw := tracer.create_tween()
	tw.tween_property(tracer, "global_position", travel_end, travel_time)
	tw.tween_callback(tracer.queue_free)


func _spawn_impact_spark(pos: Vector3) -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	var spark := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.055
	sph.height = 0.11
	spark.mesh = sph
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.65, 0.15)
	mat.emission_energy_multiplier = 4.5
	spark.material_override = mat
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(spark)
	spark.global_position = pos

	var tw := spark.create_tween()
	tw.tween_property(spark, "scale", Vector3.ZERO, 0.16)
	tw.tween_callback(spark.queue_free)


func _trigger_hitmarker() -> void:
	_hitmarker_timer = 0.16
	for l in _hit_lines:
		if is_instance_valid(l):
			l.visible = true


func _refresh_weapon_hud() -> void:
	var has_gun := is_instance_valid(current_gun)
	if is_instance_valid(_weapon_name_lbl):
		_weapon_name_lbl.text = _get_weapon_title()

	if is_instance_valid(_weapon_ammo_lbl):
		if has_gun and "mag_ammo" in current_gun and "reserve_ammo" in current_gun:
			var m_cur := int(current_gun.get("mag_ammo"))
			var r_cur := int(current_gun.get("reserve_ammo"))
			_weapon_ammo_lbl.text = "%02d / %03d" % [m_cur, r_cur]
			_weapon_ammo_lbl.add_theme_color_override("font_color", Color(1.0, 0.30, 0.25) if m_cur <= 2 else Color(0.35, 0.95, 0.55))
		elif has_gun:
			_weapon_ammo_lbl.text = "READY"
		else:
			_weapon_ammo_lbl.text = "-- / ---"
			_weapon_ammo_lbl.add_theme_color_override("font_color", Color(0.60, 0.65, 0.70))

	if is_instance_valid(_aim_btn):
		_aim_btn.visible = has_gun and not is_driving
	if is_instance_valid(_reload_btn):
		_reload_btn.visible = has_gun and not is_driving and current_gun.has_method("reload")

	for k in _quick_slot_btns.keys():
		var btn := _quick_slot_btns[k] as Button
		if is_instance_valid(btn):
			var active := has_gun and (current_gun_key.to_lower() == str(k).to_lower())
			var border_c := Color(0.95, 0.74, 0.26, 0.95) if active else Color(0.55, 0.62, 0.70, 0.35)
			var bg_c := Color(0.24, 0.18, 0.08, 0.92) if active else Color(0.06, 0.08, 0.11, 0.84)
			btn.add_theme_stylebox_override("normal", _make_panel_style(bg_c, border_c, 6, 2 if active else 1))


# ==========================================
# 4. COMPLETE AAA HUD + BAG + PHONE LAUNCH + DIZZY & VENOM OVERLAYS
# ==========================================

func _make_panel_style(bg: Color, border: Color, radius: int = 8, bw: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _make_action_btn(btn_name: String, txt: String, bg: Color, border: Color, font_sz: int = 13, parent_ctrl: Control = null) -> Button:
	var b := Button.new()
	b.name = btn_name
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))

	var st_norm := _make_panel_style(bg, border, 8, 2)
	var st_press := _make_panel_style(bg.lightened(0.16), border.lightened(0.20), 8, 2)
	b.add_theme_stylebox_override("normal", st_norm)
	b.add_theme_stylebox_override("hover", st_norm)
	b.add_theme_stylebox_override("pressed", st_press)

	if parent_ctrl != null:
		parent_ctrl.add_child(b)
	else:
		hud.add_child(b)
	return b


func _create_stat_row(parent: VBoxContainer, icon_txt: String, bar_col: Color, max_v: float) -> Dictionary:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var ic := Label.new()
	ic.text = icon_txt
	ic.custom_minimum_size = Vector2(36, 0)
	ic.add_theme_font_size_override("font_size", 11)
	ic.add_theme_color_override("font_color", bar_col.lightened(0.35))
	row.add_child(ic)

	var pb := ProgressBar.new()
	pb.min_value = 0.0
	pb.max_value = max_v
	pb.value = max_v
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(142, 11)
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.06, 0.07, 0.09, 0.92)
	bg_sb.set_corner_radius_all(4)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = bar_col
	fill_sb.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg_sb)
	pb.add_theme_stylebox_override("fill", fill_sb)
	row.add_child(pb)

	var val_lbl := Label.new()
	val_lbl.text = str(int(max_v))
	val_lbl.custom_minimum_size = Vector2(30, 0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.add_theme_font_size_override("font_size", 10)
	val_lbl.add_theme_color_override("font_color", Color(0.88, 0.90, 0.92))
	row.add_child(val_lbl)

	return { "bar": pb, "label": val_lbl }


func _build_complete_aaa_hud() -> void:
	_damage_vignette = ColorRect.new()
	_damage_vignette.name = "DamageVignette"
	_damage_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_damage_vignette.color = Color(0.75, 0.05, 0.05, 0.0)
	_damage_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_damage_vignette)

	_venom_vignette = ColorRect.new()
	_venom_vignette.name = "VenomVignette"
	_venom_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_venom_vignette.color = Color(0.32, 0.08, 0.45, 0.0)
	_venom_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_venom_vignette)

	_dizzy_vignette = ColorRect.new()
	_dizzy_vignette.name = "DizzyVignette"
	_dizzy_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dizzy_vignette.color = Color(0.14, 0.09, 0.02, 0.0)
	_dizzy_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_dizzy_vignette)

	_build_sniper_scope_overlay()

	# --- A. TOP-LEFT SURVIVOR STATS, MONEY, CONSUMABLES, BAG & PHONE ---
	var tl_wrap := VBoxContainer.new()
	tl_wrap.name = "TopLeftSurvivalWrap"
	tl_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl_wrap.anchor_left = 0.0
	tl_wrap.anchor_top = 0.0
	tl_wrap.offset_left = 14.0
	tl_wrap.offset_top = 14.0
	tl_wrap.add_theme_constant_override("separation", 6)
	hud.add_child(tl_wrap)

	var stats_panel := PanelContainer.new()
	stats_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.07, 0.45), Color(1.0, 1.0, 1.0, 0.82), 10, 1))
	tl_wrap.add_child(stats_panel)

	var stats_vbox := VBoxContainer.new()
	stats_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_vbox.add_theme_constant_override("separation", 4)
	stats_panel.add_child(stats_vbox)

	var top_hdr := HBoxContainer.new()
	stats_vbox.add_child(top_hdr)
	var title_lbl := Label.new()
	title_lbl.text = "SURVIVOR"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 11)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.98))
	top_hdr.add_child(title_lbl)

	_money_label = Label.new()
	_money_label.text = "₹%d  " % player_money
	_money_label.add_theme_font_size_override("font_size", 11)
	_money_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.52))
	top_hdr.add_child(_money_label)

	_time_badge_lbl = Label.new()
	_time_badge_lbl.text = "DAY (THIRST+)"
	_time_badge_lbl.add_theme_font_size_override("font_size", 10)
	_time_badge_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
	top_hdr.add_child(_time_badge_lbl)

	_fps_label = Label.new()
	_fps_label.text = " 60 FPS"
	_fps_label.add_theme_font_size_override("font_size", 10)
	_fps_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.50))
	top_hdr.add_child(_fps_label)

	var hp_row := _create_stat_row(stats_vbox, "HP", Color(0.90, 0.22, 0.20), 500.0)
	_hp_bar = hp_row["bar"]
	_hp_val_lbl = hp_row["label"]

	var food_row := _create_stat_row(stats_vbox, "FOOD", Color(0.94, 0.58, 0.16), 100.0)
	_hunger_bar = food_row["bar"]

	var water_row := _create_stat_row(stats_vbox, "H2O", Color(0.20, 0.70, 0.98), 100.0)
	_water_bar = water_row["bar"]

	var stam_row := _create_stat_row(stats_vbox, "STAM", Color(0.30, 0.88, 0.48), 100.0)
	_stamina_bar = stam_row["bar"]

	var cons_row := HBoxContainer.new()
	cons_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cons_row.add_theme_constant_override("separation", 5)
	tl_wrap.add_child(cons_row)

	_med_btn = _make_action_btn("QuickMedBtn", "+HP (5)", Color(0.26, 0.08, 0.08, 0.88), Color(0.92, 0.30, 0.28, 0.70), 10, cons_row)
	_med_btn.custom_minimum_size = Vector2(60, 30)
	_bind_touch_button(_med_btn, _use_inbuilt_medkit)

	_food_btn = _make_action_btn("QuickFoodBtn", "+FOOD (8)", Color(0.26, 0.16, 0.06, 0.88), Color(0.92, 0.58, 0.20, 0.70), 10, cons_row)
	_food_btn.custom_minimum_size = Vector2(68, 30)
	_bind_touch_button(_food_btn, _use_inbuilt_food)

	_water_btn = _make_action_btn("QuickWaterBtn", "+H2O (8)", Color(0.08, 0.18, 0.28, 0.88), Color(0.25, 0.72, 0.96, 0.70), 10, cons_row)
	_water_btn.custom_minimum_size = Vector2(64, 30)
	_bind_touch_button(_water_btn, _use_inbuilt_water)

	_inj_btn = _make_action_btn("QuickInjBtn", "+INJ (3)", Color(0.18, 0.08, 0.28, 0.90), Color(0.76, 0.35, 1.0, 0.80), 10, cons_row)
	_inj_btn.custom_minimum_size = Vector2(62, 30)
	_bind_touch_button(_inj_btn, use_antivenom_injection)

	var gear_row := HBoxContainer.new()
	gear_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_row.add_theme_constant_override("separation", 6)
	tl_wrap.add_child(gear_row)

	_bag_btn = _make_action_btn("OpenBagBtn", "🎒 BAG", Color(0.14, 0.20, 0.10, 0.92), Color(0.55, 0.92, 0.38, 0.85), 11, gear_row)
	_bag_btn.custom_minimum_size = Vector2(96, 32)
	_bind_touch_button(_bag_btn, _toggle_bag_panel)

	_phone_btn = _make_action_btn("OpenPhoneBtn", "📱 PHONE", Color(0.08, 0.16, 0.28, 0.92), Color(0.38, 0.82, 1.0, 0.85), 11, gear_row)
	_phone_btn.custom_minimum_size = Vector2(104, 32)
	_bind_touch_button(_phone_btn, func():
		if is_instance_valid(_phone_system):
			_phone_system.toggle_phone()
	)

	_venom_warn_lbl = Label.new()
	_venom_warn_lbl.text = "VENOM IN BLOOD — USE +INJ!"
	_venom_warn_lbl.add_theme_font_size_override("font_size", 11)
	_venom_warn_lbl.add_theme_color_override("font_color", Color(0.90, 0.42, 1.0))
	_venom_warn_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_venom_warn_lbl.add_theme_constant_override("outline_size", 3)
	_venom_warn_lbl.visible = false
	tl_wrap.add_child(_venom_warn_lbl)

	_dizzy_warn_lbl = Label.new()
	_dizzy_warn_lbl.text = "😵 CHAKKAR AA RAHA HAI! COCONUT / PANI PIYO!"
	_dizzy_warn_lbl.add_theme_font_size_override("font_size", 11)
	_dizzy_warn_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.25))
	_dizzy_warn_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_dizzy_warn_lbl.add_theme_constant_override("outline_size", 3)
	_dizzy_warn_lbl.visible = false
	tl_wrap.add_child(_dizzy_warn_lbl)

	# --- B. TOP-CENTER COMPASS BAR ---
	var comp_panel := PanelContainer.new()
	comp_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	comp_panel.anchor_left = 0.5
	comp_panel.anchor_right = 0.5
	comp_panel.anchor_top = 0.0
	comp_panel.offset_left = -74.0
	comp_panel.offset_right = 74.0
	comp_panel.offset_top = 12.0
	comp_panel.offset_bottom = 38.0
	comp_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.07, 0.42), Color(1.0, 1.0, 1.0, 0.78), 6, 1))
	hud.add_child(comp_panel)

	_compass_label = Label.new()
	_compass_label.text = "N  |  000°"
	_compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_compass_label.add_theme_font_size_override("font_size", 12)
	_compass_label.add_theme_color_override("font_color", Color(0.94, 0.95, 0.97))
	comp_panel.add_child(_compass_label)

	# --- C. TOP-RIGHT MINI-MAP RADAR + HOLD-PROTECTED SETTINGS BUTTON ---
	var map_box := VBoxContainer.new()
	map_box.name = "AAAMiniMapBox"
	map_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_box.anchor_left = 1.0
	map_box.anchor_right = 1.0
	map_box.anchor_top = 0.0
	map_box.offset_left = -126.0
	map_box.offset_right = -14.0
	map_box.offset_top = 12.0
	map_box.add_theme_constant_override("separation", 2)
	hud.add_child(map_box)

	var radar_row := HBoxContainer.new()
	radar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radar_row.alignment = BoxContainer.ALIGNMENT_END
	radar_row.add_theme_constant_override("separation", 8)
	map_box.add_child(radar_row)

	_pause_btn = _make_action_btn("InbuiltPauseBtn", "||", Color(0.06, 0.08, 0.12, 0.62), Color(1.0, 1.0, 1.0, 0.92), 16, radar_row)
	_pause_btn.custom_minimum_size = Vector2(44, 44)
	_bind_touch_button(_pause_btn, _toggle_pause_menu)

	var radar_holder := Control.new()
	radar_holder.custom_minimum_size = Vector2(108, 108)
	radar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radar_row.add_child(radar_holder)

	var radar := TacticalMiniMap.new()
	radar.player_ref = self
	radar.set_anchors_preset(Control.PRESET_FULL_RECT)
	radar_holder.add_child(radar)
	_minimap = radar

	_map_click_btn = Button.new()
	_map_click_btn.name = "RadarTapButton"
	_map_click_btn.flat = true
	_map_click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bind_touch_button(_map_click_btn, _toggle_pause_menu)
	radar_holder.add_child(_map_click_btn)

	_dist_label = Label.new()
	_dist_label.text = "0.00 KM"
	_dist_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dist_label.add_theme_font_size_override("font_size", 11)
	_dist_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
	_dist_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dist_label.add_theme_constant_override("outline_size", 3)
	map_box.add_child(_dist_label)

	# --- D. CENTER CROSSHAIR & INSPECT LABEL ---
	var cross_root := Control.new()
	cross_root.name = "AAACrosshair"
	cross_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cross_root.anchor_left = 0.5
	cross_root.anchor_right = 0.5
	cross_root.anchor_top = 0.5
	cross_root.anchor_bottom = 0.5
	hud.add_child(cross_root)

	cross_top = _make_cross_line(cross_root, Vector2(0, -6), Vector2(0, -14))
	cross_bottom = _make_cross_line(cross_root, Vector2(0, 6), Vector2(0, 14))
	cross_right = _make_cross_line(cross_root, Vector2(6, 0), Vector2(14, 0))
	cross_left = _make_cross_line(cross_root, Vector2(-6, 0), Vector2(-14, 0))

	for pair in [
		[Vector2(-4, -4), Vector2(-11, -11)],
		[Vector2(4, -4), Vector2(11, -11)],
		[Vector2(-4, 4), Vector2(-11, 11)],
		[Vector2(4, 4), Vector2(11, 11)]
	]:
		var hl := Line2D.new()
		hl.width = 2.4
		hl.default_color = Color(1.0, 0.25, 0.22, 0.95)
		hl.add_point(pair[0])
		hl.add_point(pair[1])
		hl.visible = false
		cross_root.add_child(hl)
		_hit_lines.append(hl)

	var dot := ColorRect.new()
	dot.color = Color(0.95, 1.0, 0.95, 0.92)
	dot.size = Vector2(3, 3)
	dot.position = Vector2(-1.5, -1.5)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cross_root.add_child(dot)

	inspect_hud_label = Label.new()
	inspect_hud_label.name = "PartInspectLabel"
	inspect_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspect_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspect_hud_label.anchor_left = 0.5
	inspect_hud_label.anchor_right = 0.5
	inspect_hud_label.anchor_top = 0.5
	inspect_hud_label.anchor_bottom = 0.5
	inspect_hud_label.offset_left = -220.0
	inspect_hud_label.offset_right = 220.0
	inspect_hud_label.offset_top = 26.0
	inspect_hud_label.offset_bottom = 64.0
	inspect_hud_label.add_theme_font_size_override("font_size", 18)
	inspect_hud_label.add_theme_color_override("font_outline_color", Color.BLACK)
	inspect_hud_label.add_theme_constant_override("outline_size", 4)
	inspect_hud_label.visible = false
	hud.add_child(inspect_hud_label)

	# --- E. BOTTOM-CENTER WEAPON CARD ---
	_weapon_card = PanelContainer.new()
	_weapon_card.name = "AAAWeaponCard"
	_weapon_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_weapon_card.anchor_left = 0.5
	_weapon_card.anchor_right = 0.5
	_weapon_card.anchor_top = 1.0
	_weapon_card.anchor_bottom = 1.0
	_weapon_card.offset_left = -150.0
	_weapon_card.offset_right = 150.0
	_weapon_card.offset_top = -78.0
	_weapon_card.offset_bottom = -10.0
	_weapon_card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.08, 0.45), Color(1.0, 1.0, 1.0, 0.80), 10, 1))
	hud.add_child(_weapon_card)

	var w_vbox := VBoxContainer.new()
	w_vbox.add_theme_constant_override("separation", 4)
	_weapon_card.add_child(w_vbox)

	var w_top := HBoxContainer.new()
	w_vbox.add_child(w_top)

	_weapon_name_lbl = Label.new()
	_weapon_name_lbl.text = "UNARMED"
	_weapon_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weapon_name_lbl.add_theme_font_size_override("font_size", 12)
	_weapon_name_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.98))
	w_top.add_child(_weapon_name_lbl)

	_weapon_ammo_lbl = Label.new()
	_weapon_ammo_lbl.text = "-- / ---"
	_weapon_ammo_lbl.add_theme_font_size_override("font_size", 12)
	w_top.add_child(_weapon_ammo_lbl)

	var q_row := HBoxContainer.new()
	q_row.alignment = BoxContainer.ALIGNMENT_CENTER
	q_row.add_theme_constant_override("separation", 6)
	w_vbox.add_child(q_row)

	for slot_def in [
		{ "key": "USP", "lbl": "1: USP" },
		{ "key": "M4A1", "lbl": "2: M4A1" },
		{ "key": "L96", "lbl": "3: L96" }
	]:
		var wk: String = slot_def["key"]
		var qb := Button.new()
		qb.text = slot_def["lbl"]
		qb.custom_minimum_size = Vector2(72, 26)
		qb.add_theme_font_size_override("font_size", 11)
		qb.add_theme_stylebox_override("normal", _make_panel_style(Color(0.06, 0.08, 0.11, 0.84), Color(0.55, 0.62, 0.70, 0.35), 6, 1))
		_bind_touch_button(qb, func(): equip_weapon_by_key(wk))
		q_row.add_child(qb)
		_quick_slot_btns[wk] = qb

	var hol_btn := Button.new()
	hol_btn.text = "X"
	hol_btn.custom_minimum_size = Vector2(30, 26)
	hol_btn.add_theme_font_size_override("font_size", 11)
	hol_btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.22, 0.08, 0.08, 0.84), Color(0.9, 0.3, 0.3, 0.45), 6, 1))
	_bind_touch_button(hol_btn, holster_weapon)
	q_row.add_child(hol_btn)

	# --- F. AUTO-STACKING RIGHT CONTEXT VBOX ---
	_right_context_stack = VBoxContainer.new()
	_right_context_stack.name = "RightContextStack"
	_right_context_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_context_stack.anchor_left = 1.0
	_right_context_stack.anchor_right = 1.0
	_right_context_stack.anchor_top = 0.0
	_right_context_stack.anchor_bottom = 1.0
	_right_context_stack.offset_left = -158.0
	_right_context_stack.offset_right = -14.0
	_right_context_stack.offset_top = 144.0
	_right_context_stack.offset_bottom = -162.0
	_right_context_stack.alignment = BoxContainer.ALIGNMENT_END
	_right_context_stack.add_theme_constant_override("separation", 6)
	hud.add_child(_right_context_stack)

	_diggi_btn = _make_action_btn("InbuiltDiggiPlaceBtn", "PACK IN DIGGI", Color(0.08, 0.28, 0.14, 0.90), Color(0.30, 0.95, 0.45, 0.85), 12, _right_context_stack)
	_diggi_btn.custom_minimum_size = Vector2(142, 36)
	_bind_touch_button(_diggi_btn, _on_diggi_pack_pressed)
	_diggi_btn.visible = false

	_use_btn = _make_action_btn("InbuiltUseItemBtn", "POUR / USE", Color(0.38, 0.20, 0.06, 0.90), Color(1.0, 0.72, 0.24, 0.90), 12, _right_context_stack)
	_use_btn.custom_minimum_size = Vector2(142, 36)
	_bind_touch_button(_use_btn, _on_use_button_pressed)
	_use_btn.visible = false

	_door_btn = _make_action_btn("InbuiltDoorBonnetBtn", "OPEN DOOR", Color(0.08, 0.10, 0.14, 0.86), Color(0.85, 0.88, 0.92, 0.45), 12, _right_context_stack)
	_door_btn.custom_minimum_size = Vector2(142, 36)
	_door_btn_style_closed = _make_panel_style(Color(0.08, 0.10, 0.14, 0.86), Color(0.85, 0.88, 0.92, 0.45), 8, 2)
	_door_btn_style_open = _make_panel_style(Color(0.10, 0.28, 0.16, 0.90), Color(0.35, 0.95, 0.45, 0.85), 8, 2)
	_bind_touch_button(_door_btn, _on_door_button_pressed)
	_door_btn.visible = false

	_hand_btn = _make_action_btn("InbuiltHandInteractBtn", "GRAB", Color(0.10, 0.18, 0.28, 0.88), Color(0.38, 0.78, 1.0, 0.78), 12, _right_context_stack)
	_hand_btn.custom_minimum_size = Vector2(142, 38)
	_bind_touch_button(_hand_btn, _on_hand_button_pressed)
	_hand_btn.visible = false

	V_enter_button = _make_action_btn("enter_v", "DRIVE CAR", Color(0.12, 0.28, 0.42, 0.92), Color(0.35, 0.85, 1.0, 0.92), 12, _right_context_stack)
	V_enter_button.custom_minimum_size = Vector2(142, 40)
	_bind_touch_button(V_enter_button, _on_enter_v_pressed)
	V_enter_button.visible = false

	# --- G. BOTTOM-RIGHT COMBAT & MOVEMENT CLUSTER ---
	_jump_btn = _make_action_btn("InbuiltJumpBtn", "JUMP", Color(0.10, 0.12, 0.16, 0.84), Color(0.75, 0.80, 0.88, 0.45), 12)
	_set_bottom_right_rect(_jump_btn, -82.0, -78.0, 68.0, 62.0)
	_bind_touch_button(_jump_btn, func():
		if not is_dead and not is_driving and not is_transitioning_vehicle and is_on_floor():
			velocity.y = JUMP_VELOCITY
			_land_dip = -0.075
			_land_pitch = 0.055
			_play_sfx("jump", 0.96, 1.05, -2.0)
	)

	_sprint_btn = _make_action_btn("InbuiltSprintBtn", "RUN", Color(0.10, 0.16, 0.14, 0.84), Color(0.35, 0.88, 0.55, 0.55), 12)
	_set_bottom_right_rect(_sprint_btn, -82.0, -138.0, 68.0, 52.0)
	_bind_touch_hold_button(_sprint_btn, func(): is_sprinting = true, func(): is_sprinting = false)

	_fire_btn = _make_action_btn("InbuiltFireBtn", "FIRE", Color(0.52, 0.10, 0.10, 0.90), Color(1.0, 0.35, 0.30, 0.92), 14)
	_set_bottom_right_rect(_fire_btn, -172.0, -88.0, 82.0, 72.0)
	_bind_touch_hold_button(_fire_btn,
		func():
			if _is_blocking_modal_open():
				return
			_set_fire_held(true)
			if carried_item == null and is_instance_valid(current_gun) and current_gun.has_method("shoot"):
				current_gun.call("shoot"),
		func():
			_set_fire_held(false)
	)

	_aim_btn = _make_action_btn("InbuiltAimBtn", "AIM", Color(0.12, 0.15, 0.22, 0.86), Color(0.45, 0.82, 1.0, 0.75), 12)
	_set_bottom_right_rect(_aim_btn, -242.0, -78.0, 62.0, 56.0)
	_bind_touch_button(_aim_btn, func():
		is_aiming = not is_aiming
		if is_instance_valid(current_gun) and current_gun.has_method("set_aiming"):
			current_gun.call("set_aiming", is_aiming)
	)
	_aim_btn.visible = false

	_reload_btn = _make_action_btn("InbuiltReloadBtn", "RELOAD", Color(0.24, 0.18, 0.08, 0.86), Color(1.0, 0.78, 0.28, 0.78), 11)
	_set_bottom_right_rect(_reload_btn, -172.0, -138.0, 82.0, 42.0)
	_bind_touch_button(_reload_btn, func():
		if is_instance_valid(current_gun) and current_gun.has_method("reload"):
			current_gun.call("reload")
	)
	_reload_btn.visible = false

	_build_bag_panel()
	_build_settings_panel()
	_build_pause_menu_panel()
	_build_game_over_panel()


func _build_bag_panel() -> void:
	_bag_panel = PanelContainer.new()
	_bag_panel.name = "SurvivalBagPanel"
	_bag_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_bag_panel.z_index = 110
	_bag_panel.anchor_left = 0.5
	_bag_panel.anchor_right = 0.5
	_bag_panel.anchor_top = 0.5
	_bag_panel.anchor_bottom = 0.5
	_bag_panel.offset_left = -210.0
	_bag_panel.offset_right = 210.0
	_bag_panel.offset_top = -180.0
	_bag_panel.offset_bottom = 180.0
	_bag_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.07, 0.10, 0.96), Color(0.45, 0.92, 0.45, 0.80), 12, 2))
	_bag_panel.visible = false
	hud.add_child(_bag_panel)

	var main_v := VBoxContainer.new()
	main_v.add_theme_constant_override("separation", 8)
	_bag_panel.add_child(main_v)

	var hdr := HBoxContainer.new()
	main_v.add_child(hdr)
	var title := Label.new()
	title.text = "🎒 SURVIVAL BACKPACK"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.55, 1.0, 0.62))
	hdr.add_child(title)

	var close_b := Button.new()
	close_b.text = " ✕ "
	close_b.custom_minimum_size = Vector2(42, 30)
	_bind_touch_button(close_b, func(): _bag_panel.visible = false)
	hdr.add_child(close_b)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_v.add_child(scroll)

	_bag_list_vbox = VBoxContainer.new()
	_bag_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(_bag_list_vbox)


func _build_game_over_panel() -> void:
	_gameover_panel = Control.new()
	_gameover_panel.name = "GameOverOverlay"
	_gameover_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gameover_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_gameover_panel.z_index = 150
	_gameover_panel.visible = false
	hud.add_child(_gameover_panel)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.01, 0.01, 0.82)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_gameover_panel.add_child(bg)

	var card := PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -210.0
	card.offset_right = 210.0
	card.offset_top = -125.0
	card.offset_bottom = 125.0
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.04, 0.05, 0.96), Color(0.95, 0.25, 0.22, 0.85), 14, 2))
	_gameover_panel.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title := Label.new()
	title.text = "YOU DIED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.96, 0.24, 0.22))
	vb.add_child(title)

	_gameover_stats_lbl = Label.new()
	_gameover_stats_lbl.text = "Cause: Desert Hazards   |   Distance: 0.00 KM"
	_gameover_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gameover_stats_lbl.add_theme_font_size_override("font_size", 13)
	_gameover_stats_lbl.add_theme_color_override("font_color", Color(0.85, 0.87, 0.90))
	vb.add_child(_gameover_stats_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	vb.add_child(btn_row)

	var respawn_btn := _make_action_btn("RespawnBtn", "RESPAWN", Color(0.10, 0.28, 0.14, 0.95), Color(0.35, 0.95, 0.48, 0.90), 14, btn_row)
	respawn_btn.custom_minimum_size = Vector2(140, 44)
	_bind_touch_button(respawn_btn, respawn_player)

	var restart_btn := _make_action_btn("RestartSceneBtn", "RESTART", Color(0.28, 0.10, 0.10, 0.95), Color(0.95, 0.35, 0.30, 0.90), 14, btn_row)
	restart_btn.custom_minimum_size = Vector2(140, 44)
	_bind_touch_button(restart_btn, func():
		if get_tree() != null:
			get_tree().reload_current_scene()
	)


func _build_sniper_scope_overlay() -> void:
	_scope_overlay = Control.new()
	_scope_overlay.name = "SniperScopeOverlay"
	_scope_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scope_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope_overlay.visible = false
	hud.add_child(_scope_overlay)

	var h_line := ColorRect.new()
	h_line.color = Color(0.05, 0.05, 0.05, 0.85)
	h_line.anchor_left = 0.0
	h_line.anchor_right = 1.0
	h_line.anchor_top = 0.5
	h_line.anchor_bottom = 0.5
	h_line.offset_top = -1.0
	h_line.offset_bottom = 1.0
	h_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope_overlay.add_child(h_line)

	var v_line := ColorRect.new()
	v_line.color = Color(0.05, 0.05, 0.05, 0.85)
	v_line.anchor_left = 0.5
	v_line.anchor_right = 0.5
	v_line.anchor_top = 0.0
	v_line.anchor_bottom = 1.0
	v_line.offset_left = -1.0
	v_line.offset_right = 1.0
	v_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope_overlay.add_child(v_line)


func _make_cross_line(parent: Node, p1: Vector2, p2: Vector2) -> Line2D:
	var l := Line2D.new()
	l.width = 2.0
	l.default_color = Color(0.95, 1.0, 0.95, 0.88)
	l.add_point(p1)
	l.add_point(p2)
	parent.add_child(l)
	return l


func _set_bottom_right_rect(ctrl: Control, x_off: float, y_off: float, w: float, h: float) -> void:
	ctrl.anchor_left = 1.0
	ctrl.anchor_right = 1.0
	ctrl.anchor_top = 1.0
	ctrl.anchor_bottom = 1.0
	ctrl.offset_left = x_off
	ctrl.offset_right = x_off + w
	ctrl.offset_top = y_off
	ctrl.offset_bottom = y_off + h


# ==========================================
# SETTINGS MENU (CONTROLS, VEHICLE STEERING, GRAPHICS, VOLUME)
# ==========================================

func _build_settings_panel() -> void:
	_settings_backdrop = ColorRect.new()
	_settings_backdrop.name = "SettingsBackdrop"
	_settings_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_backdrop.color = Color(0.0, 0.0, 0.0, 0.55)
	_settings_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_settings_backdrop.z_index = 90
	_settings_backdrop.visible = false
	hud.add_child(_settings_backdrop)

	_settings_panel = PanelContainer.new()
	_settings_panel.name = "GameSettingsPanel"
	_settings_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_settings_panel.z_index = 100
	_settings_panel.anchor_left = 0.5
	_settings_panel.anchor_right = 0.5
	_settings_panel.anchor_top = 0.5
	_settings_panel.anchor_bottom = 0.5
	_settings_panel.offset_left = -270.0
	_settings_panel.offset_right = 270.0
	_settings_panel.offset_top = -185.0
	_settings_panel.offset_bottom = 185.0
	_settings_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.08, 0.97), Color(0.95, 0.74, 0.30, 0.75), 12, 2))
	_settings_panel.visible = false
	hud.add_child(_settings_panel)

	var main_v := VBoxContainer.new()
	main_v.add_theme_constant_override("separation", 8)
	_settings_panel.add_child(main_v)

	var hdr := HBoxContainer.new()
	main_v.add_child(hdr)
	var st_title := Label.new()
	st_title.text = "GAME SETTINGS (CONTROLS • GRAPHICS • AUDIO)"
	st_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_title.add_theme_font_size_override("font_size", 14)
	st_title.add_theme_color_override("font_color", Color(0.95, 0.80, 0.38))
	hdr.add_child(st_title)

	var save_b := Button.new()
	save_b.text = " SAVE "
	save_b.custom_minimum_size = Vector2(68, 32)
	_bind_touch_button(save_b, _on_save_pressed)
	hdr.add_child(save_b)

	var del_save_b := Button.new()
	del_save_b.text = " DEL SAVE "
	del_save_b.custom_minimum_size = Vector2(84, 32)
	del_save_b.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	_bind_touch_button(del_save_b, _on_delete_full_save_pressed)
	hdr.add_child(del_save_b)

	var close_b := Button.new()
	close_b.text = " CLOSE "
	close_b.custom_minimum_size = Vector2(78, 32)
	_bind_touch_button(close_b, _toggle_settings_menu)
	hdr.add_child(close_b)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_v.add_child(scroll)

	var list_v := VBoxContainer.new()
	list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_v.add_theme_constant_override("separation", 10)
	scroll.add_child(list_v)

	_add_settings_header(list_v, "CONTROLS & VEHICLE STEERING")

	_add_settings_slider(list_v, "Camera Look Sensitivity", 0.001, 0.014, 0.0005, drag_sensitivity, func(val: float):
		drag_sensitivity = val
	)

	_add_settings_cycle_btn(list_v, "Vehicle Steering Mode", ["BUTTONS", "STEERING WHEEL", "TILT PHONE"], _veh_steer_mode_idx, func(idx: int):
		_veh_steer_mode_idx = idx
		_sync_settings_to_vehicles()
	)

	_add_settings_slider(list_v, "Vehicle Steering Sensitivity", 6.0, 26.0, 1.0, _veh_steer_sens, func(val: float):
		_veh_steer_sens = val
		_sync_settings_to_vehicles()
	)

	_add_settings_header(list_v, "VIDEO RENDER VIEWPORT & GRAPHICS")

	_add_settings_cycle_btn(list_v, "Render Resolution Scale", ["0.50x (FAST)", "0.75x (BALANCED)", "1.00x (NATIVE)", "1.25x (ULTRA)"], 2, func(idx: int):
		var scales := [0.50, 0.75, 1.00, 1.25]
		_render_scale = scales[idx]
		get_viewport().scaling_3d_scale = _render_scale
	)

	_add_settings_cycle_btn(list_v, "Real-Time Shadows", ["OFF (HIGH FPS)", "ON (REALISTIC)"], 1, func(idx: int):
		_shadows_enabled = (idx == 1)
		_apply_graphics_settings()
	)

	_add_settings_cycle_btn(list_v, "Anti-Aliasing (MSAA)", ["OFF", "2X MSAA", "4X MSAA"], 0, func(idx: int):
		_msaa_level = idx
		var modes := [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]
		get_viewport().msaa_3d = modes[idx]
	)

	_add_settings_cycle_btn(list_v, "Desert Horizon Fog", ["OFF", "ON"], 1, func(idx: int):
		_fog_enabled = (idx == 1)
		_apply_graphics_settings()
	)

	_add_settings_cycle_btn(list_v, "Target Max FPS", ["30 FPS", "60 FPS", "UNLIMITED"], 1, func(idx: int):
		var fps_vals := [30, 60, 0]
		_target_fps = fps_vals[idx]
		Engine.max_fps = _target_fps
	)

	_add_settings_header(list_v, "AUDIO & SOUND")

	_add_settings_slider(list_v, "Master Volume", 0.0, 1.0, 0.05, _master_volume, func(val: float):
		_master_volume = val
		AudioServer.set_bus_mute(0, val <= 0.001)
		if val > 0.001:
			AudioServer.set_bus_volume_db(0, linear_to_db(val))
	)


func _add_settings_header(parent: VBoxContainer, txt: String) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(0.42, 0.86, 1.0))
	parent.add_child(lbl)


func _add_settings_slider(parent: VBoxContainer, title: String, min_v: float, max_v: float, step_v: float, init_v: float, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = title
	lbl.custom_minimum_size = Vector2(205, 0)
	lbl.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl)

	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = init_v
	sl.custom_minimum_size = Vector2(0, 28)
	sl.mouse_filter = Control.MOUSE_FILTER_STOP
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sl)

	var val_lbl := Label.new()
	val_lbl.custom_minimum_size = Vector2(54, 0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.text = "%.2f" % init_v if max_v <= 1.0 else str(int(round(init_v)))
	val_lbl.add_theme_font_size_override("font_size", 11)
	row.add_child(val_lbl)

	sl.value_changed.connect(func(v: float):
		val_lbl.text = "%.2f" % v if max_v <= 1.0 else str(int(round(v)))
		on_change.call(v)
	)
	sl.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
			var pos_x: float = ev.position.x
			var ratio := clampf(pos_x / maxf(sl.size.x, 1.0), 0.0, 1.0)
			sl.value = lerpf(min_v, max_v, ratio)
			sl.accept_event()
	)


func _add_settings_cycle_btn(parent: VBoxContainer, title: String, options: Array[String], init_idx: int, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = title
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl)

	var state := { "idx": init_idx }
	var btn := Button.new()
	btn.text = options[init_idx]
	btn.custom_minimum_size = Vector2(165, 32)
	btn.add_theme_font_size_override("font_size", 11)
	_bind_touch_button(btn, func():
		state["idx"] = (int(state["idx"]) + 1) % options.size()
		btn.text = options[int(state["idx"])]
		on_change.call(int(state["idx"]))
	)
	row.add_child(btn)


func _apply_graphics_settings() -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	for sun in root.find_children("*", "DirectionalLight3D", true, false):
		(sun as DirectionalLight3D).shadow_enabled = _shadows_enabled
	for we in root.find_children("*", "WorldEnvironment", true, false):
		var env := (we as WorldEnvironment).environment
		if env != null:
			env.fog_enabled = _fog_enabled


func _sync_settings_to_vehicles() -> void:
	for v in get_tree().get_nodes_in_group("vehicle"):
		if "steer_control_mode" in v:
			v.set("steer_control_mode", _veh_steer_mode_idx)
			if v.has_method("_apply_steer_control_mode_ui"):
				v.call("_apply_steer_control_mode_ui")
		if "steering_response_speed" in v:
			v.set("steering_response_speed", _veh_steer_sens)
		if "tilt_sensitivity" in v:
			v.set("tilt_sensitivity", clampf(_veh_steer_sens * 0.20, 1.5, 5.5))


func _is_settings_open() -> bool:
	return is_instance_valid(_settings_panel) and _settings_panel.visible


func _toggle_settings_menu() -> void:
	var now := Time.get_ticks_msec()
	if now < _settings_cd_ms:
		return
	_settings_cd_ms = now + 240

	if not is_instance_valid(_settings_panel):
		return
	var next_open := not _settings_panel.visible
	_settings_panel.visible = next_open
	if is_instance_valid(_settings_backdrop):
		_settings_backdrop.visible = next_open
		if next_open:
			_settings_backdrop.move_to_front()
	if next_open:
		if is_instance_valid(_bag_panel): _bag_panel.visible = false
		_settings_panel.move_to_front()
		_set_fire_held(false)
	elif _is_paused:
		_set_game_paused(false)


# ==========================================
# INBUILT CONSUMABLES (MEDKIT, FOOD, WATER, INJECTION)
# ==========================================

func _refresh_consumable_buttons() -> void:
	if is_instance_valid(_med_btn):
		_med_btn.text = "+HP (%d)" % _medkit_count
	if is_instance_valid(_food_btn):
		_food_btn.text = "+FOOD (%d)" % _food_count
	if is_instance_valid(_water_btn):
		_water_btn.text = "+H2O (%d)" % _water_count
	if is_instance_valid(_inj_btn):
		_inj_btn.text = "+INJ (%d)" % _injection_count


func _use_inbuilt_medkit() -> void:
	if is_dead:
		return
	if _medkit_count <= 0:
		_show_feedback("No Medkits left!", Color(1.0, 0.35, 0.35))
		return
	if HP >= 500:
		_show_feedback("HP already FULL!", Color(0.95, 0.85, 0.35))
		return
	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()
	_medkit_count -= 1
	_sync_bag_and_quick_counts(false)
	add_hp(120)
	_play_fp_action("heal", 1.35)
	_play_sfx("heal", 0.98, 1.03, 0.0)
	_show_feedback("Using Medkit (+120 HP)", Color(0.35, 1.0, 0.45))


func _use_inbuilt_food() -> void:
	if is_dead:
		return
	if _food_count <= 0:
		_show_feedback("No Food left!", Color(1.0, 0.35, 0.35))
		return
	if huger >= 99.5:
		_show_feedback("Hunger already FULL!", Color(0.95, 0.85, 0.35))
		return
	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()
	_food_count -= 1
	_sync_bag_and_quick_counts(false)
	add_food(35.0)
	_play_fp_action("eat", 1.25)
	_play_sfx("eat", 0.96, 1.04, 0.0)
	_show_feedback("Eating Ration (+35 FOOD)", Color(1.0, 0.72, 0.25))


func _use_inbuilt_water() -> void:
	if is_dead:
		return
	if _water_count <= 0:
		_show_feedback("No Water left!", Color(1.0, 0.35, 0.35))
		return
	if water >= 99.5:
		_show_feedback("Hydration already FULL!", Color(0.95, 0.85, 0.35))
		return
	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()
	_water_count -= 1
	_sync_bag_and_quick_counts(false)
	add_water(40.0)
	_play_fp_action("drink", 1.30)
	_play_sfx("drink", 0.96, 1.04, 0.0)
	_show_feedback("Drinking Water (+40 H2O)", Color(0.30, 0.82, 1.0))


# ==========================================
# 5. STRICT MARKER3D (HINGE) DOOR / BONNET / DIGGI SYSTEM
# ==========================================

func _hide_door_button() -> void:
	_focused_openable = null
	_focused_hinge = null
	_focused_openable_kind = ""
	if is_instance_valid(_door_btn):
		_door_btn.visible = false


func _hide_diggi_button() -> void:
	if is_instance_valid(_focused_diggi):
		_focused_diggi.hide_preview()
	_focused_diggi = null
	if is_instance_valid(_diggi_btn):
		_diggi_btn.visible = false


func _on_diggi_pack_pressed() -> void:
	if is_dead or is_driving or is_transitioning_vehicle or not is_instance_valid(carried_item) or not is_instance_valid(_focused_diggi):
		return
	var item := carried_item
	var diggi := _focused_diggi
	var place_pos := _diggi_place_pos
	_clear_hovered_slot()
	_clear_carry_state()
	_hide_diggi_button()
	diggi.pack_item_at(item, place_pos, -camera.global_basis.z)
	_play_sfx("pick", 0.85, 0.95, -2.0)
	if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_drop"):
		_fps_hands.call("play_drop")


func _find_direct_hinge_marker(node: Node) -> Marker3D:
	if node == null:
		return null
	for ch in node.get_children():
		if ch is Marker3D:
			var low := ch.name.to_lower()
			if low == "exitpoint" or low == "radiatorpoint" or low == "diggi" or low == "trunk":
				continue
			return ch as Marker3D
	return null


func _detect_hinge_kind(hinge: Marker3D, target: Node3D) -> String:
	var check := (hinge.name + " " + target.name).to_lower()
	if check.contains("bonnet") or check.contains("hood") or check.contains("boonet"):
		return "bonnet"
	if check.contains("diggi") or check.contains("trunk") or check.contains("boot") or check.contains("hatch"):
		return "diggi"
	return "door"


func _find_hinge_openable(col: Object) -> Dictionary:
	if col == null or not (col is Node):
		return {}

	var root_scene := get_tree().current_scene
	var cur: Node = col as Node
	var hops := 0

	while cur != null and cur != root_scene and hops < 4:
		if cur is VehicleBody3D or cur.is_in_group("vehicle") or cur is PartSlot:
			break
		if cur is SimplePart:
			var is_m = ("is_mounted" in cur) and (cur.get("is_mounted") == true)
			if not is_m:
				return {}
		if cur is Node3D:
			var hinge := _find_direct_hinge_marker(cur)
			if hinge != null:
				return {
					"node": cur as Node3D,
					"hinge": hinge,
					"kind": _detect_hinge_kind(hinge, cur as Node3D)
				}
		cur = cur.get_parent()
		hops += 1

	return {}


func _is_hinge_open(target: Node3D) -> bool:
	return is_instance_valid(target) and target.has_meta("_hinge_is_open") and (target.get_meta("_hinge_is_open") == true)


func _update_door_button_ui(target: Node3D, kind: String) -> void:
	if not is_instance_valid(_door_btn):
		return
	var is_open := _is_hinge_open(target)
	var label_word := "BONNET" if kind == "bonnet" else ("DIGGI" if kind == "diggi" else "DOOR")
	_door_btn.text = ("CLOSE " if is_open else "OPEN ") + label_word
	var st := _door_btn_style_open if is_open else _door_btn_style_closed
	_door_btn.add_theme_stylebox_override("normal", st)
	_door_btn.add_theme_stylebox_override("hover", st)
	_door_btn.visible = true


func _on_door_button_pressed() -> void:
	if is_dead or is_driving or is_transitioning_vehicle:
		return
	var now := Time.get_ticks_msec()
	if now < door_btn_cd_ms:
		return
	door_btn_cd_ms = now + 220

	if is_instance_valid(_focused_openable) and is_instance_valid(_focused_hinge):
		_toggle_hinge_openable(_focused_openable, _focused_hinge, _focused_openable_kind)
		_update_door_button_ui(_focused_openable, _focused_openable_kind)
		_play_sfx("door", 0.92, 1.06, 0.0)
		if not is_instance_valid(current_gun) and not is_instance_valid(carried_item):
			_play_fp_action("door", 0.55)
		if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_door_interact"):
			_fps_hands.call("play_door_interact")


func _reset_hinge_meta(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	if target.has_meta("_hinge_tween"):
		var tw = target.get_meta("_hinge_tween")
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
	for mk in ["_hinge_is_open", "_hinge_base_tf", "_hinge_cur_angle", "_hinge_pivot", "_hinge_axis", "_hinge_open_rad", "_hinge_tween"]:
		target.remove_meta(mk)


func _toggle_hinge_openable(target: Node3D, hinge: Marker3D, kind: String) -> void:
	if not is_instance_valid(target) or not is_instance_valid(hinge):
		return
	var parent_3d := target.get_parent() as Node3D
	if parent_3d == null:
		return

	var was_open := _is_hinge_open(target)
	var cur_ang: float = float(target.get_meta("_hinge_cur_angle")) if target.has_meta("_hinge_cur_angle") else 0.0

	if not target.has_meta("_hinge_base_tf") or (not was_open and absf(cur_ang) < 0.005):
		var base_tf: Transform3D = target.transform
		var pivot_in_parent: Vector3 = base_tf * hinge.position

		var veh := _find_vehicle_from_node(target)
		var axis_world := Vector3.UP
		if kind == "bonnet" or kind == "diggi":
			axis_world = veh.global_basis.x.normalized() if veh != null else hinge.global_basis.x.normalized()
		else:
			axis_world = veh.global_basis.y.normalized() if veh != null else hinge.global_basis.y.normalized()

		var parent_inv_basis := parent_3d.global_basis.orthonormalized().inverse()
		var axis_in_parent := (parent_inv_basis * axis_world).normalized()
		if axis_in_parent.length_squared() < 0.01:
			axis_in_parent = Vector3.RIGHT if (kind == "bonnet" or kind == "diggi") else Vector3.UP

		var base_deg := bonnet_open_angle_deg if kind == "bonnet" else (trunk_open_angle_deg if kind == "diggi" else door_open_angle_deg)
		var open_sign := 1.0
		if hinge.has_meta("open_angle_deg"):
			base_deg = float(hinge.get_meta("open_angle_deg"))
		elif target.has_meta("open_angle_deg"):
			base_deg = float(target.get_meta("open_angle_deg"))
		elif veh != null:
			var h_world := hinge.global_position
			var c_world := target.to_global(_get_item_mesh_center(target))
			var v_world := c_world - h_world
			if v_world.length_squared() > 0.0004:
				var test_rad := deg_to_rad(28.0)
				var p_plus := veh.to_local(h_world + v_world.rotated(axis_world, test_rad))
				var p_minus := veh.to_local(h_world + v_world.rotated(axis_world, -test_rad))
				if kind == "bonnet" or kind == "diggi":
					open_sign = 1.0 if p_plus.y >= p_minus.y else -1.0
				else:
					var d_plus := Vector2(p_plus.x, p_plus.z).length()
					var d_minus := Vector2(p_minus.x, p_minus.z).length()
					open_sign = 1.0 if d_plus >= d_minus else -1.0

		target.set_meta("_hinge_base_tf", base_tf)
		target.set_meta("_hinge_pivot", pivot_in_parent)
		target.set_meta("_hinge_axis", axis_in_parent)
		target.set_meta("_hinge_open_rad", deg_to_rad(base_deg) * open_sign)
		cur_ang = 0.0

	var next_open := not was_open
	target.set_meta("_hinge_is_open", next_open)
	if "is_open" in target:
		target.set("is_open", next_open)

	var stored_base: Transform3D = target.get_meta("_hinge_base_tf")
	var stored_pivot: Vector3 = target.get_meta("_hinge_pivot")
	var stored_axis: Vector3 = target.get_meta("_hinge_axis")
	var target_ang: float = float(target.get_meta("_hinge_open_rad")) if next_open else 0.0

	if target.has_meta("_hinge_tween"):
		var old_tw = target.get_meta("_hinge_tween")
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_QUAD)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_method(func(ang: float):
		if not is_instance_valid(target):
			return
		if "is_mounted" in target and target.get("is_mounted") != true:
			return
		var rot_b := Basis(stored_axis, ang)
		var new_origin := stored_pivot + (rot_b * (stored_base.origin - stored_pivot))
		target.transform = Transform3D(rot_b * stored_base.basis, new_origin)
		target.set_meta("_hinge_cur_angle", ang)
		if target is RigidBody3D:
			PhysicsServer3D.body_set_state((target as RigidBody3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target.global_transform)
	, cur_ang, target_ang, open_anim_duration)
	target.set_meta("_hinge_tween", tw)


# ==========================================
# 6. PICK, DROP, POUR & SLOT INTERACTION
# ==========================================

func _get_item_mesh_center(item: Node3D) -> Vector3:
	var sum := Vector3.ZERO
	var count := 0
	for ch in item.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		var rel := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != item:
			if cur is Node3D:
				rel = (cur as Node3D).transform * rel
			cur = cur.get_parent()
		sum += rel * mi.mesh.get_aabb().get_center()
		count += 1
	return (sum / float(count)) if count > 0 else Vector3.ZERO


func _find_vehicle_from_node(node: Node) -> Node3D:
	var cur: Node = node
	var hops := 0
	while cur != null and hops < 6:
		if cur is VehicleBody3D or cur.is_in_group("vehicle"):
			return cur as Node3D
		cur = cur.get_parent()
		hops += 1
	return null


func _resolve_fluid_slot(col: Object) -> Node:
	if col == null or not (col is Node):
		return null
	var n := col as Node
	if n.is_in_group("fluid_slot") or n.is_in_group("part_slot"):
		if n.has_method("interact"):
			return n
	if n.has_meta("_fluid_slot"):
		var fs = n.get_meta("_fluid_slot")
		if is_instance_valid(fs) and fs.has_method("interact"):
			return fs
	if n.has_meta("_part_slot"):
		var ps = n.get_meta("_part_slot")
		if is_instance_valid(ps) and ps.has_method("interact"):
			return ps
	var cur: Node = n.get_parent()
	var hops := 0
	while cur != null and hops < 4:
		if (cur.is_in_group("fluid_slot") or cur.is_in_group("part_slot")) and cur.has_method("interact"):
			return cur
		cur = cur.get_parent()
		hops += 1
	return null


func _resolve_carry_target(col: Object) -> Node3D:
	if col == null or not (col is Node):
		return null
	var root_scene := get_tree().current_scene
	var cur: Node = col as Node
	var hops := 0
	while cur != null and cur != root_scene and hops < 5:
		if cur is VehicleBody3D or cur.is_in_group("vehicle"):
			return null
		if cur.is_in_group("coconut") or cur.is_in_group("fruit") or cur.is_in_group("pickup") or cur.is_in_group("money_pickup") or cur.is_in_group("ammo_pickup"):
			return cur as Node3D
		if cur is SimplePart or cur is SimpleItem:
			return cur as Node3D
		for grp in CARRY_GROUPS:
			if cur.is_in_group(grp) and cur is Node3D:
				return cur as Node3D
		cur = cur.get_parent()
		hops += 1
	return null


func _clear_carry_state() -> void:
	carried_item = null
	carried_original_parent = null
	_carried_mesh_center = Vector3.ZERO
	_pour_anim_t = 0.0
	if is_instance_valid(_fps_hands):
		_fps_hands.set("hand_mode", 2 if is_instance_valid(current_gun) else 0)


func pick_up_item(item: Node3D) -> void:
	if is_dead or not is_instance_valid(item) or is_instance_valid(carried_item):
		return

	if item is SimpleItem and (item as SimpleItem).item_type == SimpleItem.ItemType.CASH_STACK:
		var res: Dictionary = (item as SimpleItem).use_item(self, null)
		if res.get("msg", "") != "":
			_show_feedback(str(res["msg"]), Color(0.35, 1.0, 0.55))
		item.queue_free()
		return

	if item.is_in_group("coconut") or item.name.to_lower().contains("coconut"):
		add_item_to_bag("coconut", 1)
		item.queue_free()
		return
	if item.is_in_group("fruit") or item.name.to_lower().contains("fruit"):
		add_item_to_bag("desert_fruit", 1)
		item.queue_free()
		return
	if item.is_in_group("pickup"):
		var id := str(item.get_meta("bag_id")) if item.has_meta("bag_id") else "ration_food"
		add_item_to_bag(id, 1)
		item.queue_free()
		return

	if is_instance_valid(current_gun):
		holster_weapon()

	var item_is_mounted = ("is_mounted" in item) and (item.get("is_mounted") == true)
	if item_is_mounted and ("current_slot" in item):
		var slot_obj = item.get("current_slot")
		if is_instance_valid(slot_obj):
			if slot_obj.has_method("detach"):
				slot_obj.call("detach", get_tree().current_scene)
			elif slot_obj.has_method("unmount_item"):
				slot_obj.call("unmount_item", get_tree().current_scene)

	if item is SimplePart:
		_reset_hinge_meta(item)

	if item.has_meta("_in_diggi"):
		var diggi = item.get_meta("_in_diggi")
		if is_instance_valid(diggi) and diggi.has_method("unpack_item"):
			diggi.call("unpack_item", item)

	carried_item = item
	carried_original_parent = item.get_parent()
	_carried_mesh_center = _get_item_mesh_center(item)

	var hand_target: Node3D = item_hand if is_instance_valid(item_hand) else head
	if item.has_method("hold_in_hand"):
		item.call("hold_in_hand", hand_target, carry_offset)
	elif item is RigidBody3D:
		var rb := item as RigidBody3D
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		rb.freeze = true
		rb.collision_layer = 0
		rb.collision_mask = 0
		rb.top_level = false
		rb.reparent(hand_target, false)
		rb.transform = Transform3D(Basis.IDENTITY, carry_offset)

	_sync_carried_item_transform()
	_play_sfx("pick", 0.96, 1.06, -1.0)
	if is_instance_valid(_fps_hands):
		_fps_hands.set("hand_mode", 1)
		if _fps_hands.has_method("play_pick"):
			_fps_hands.call("play_pick")


func drop_carried_item(throw_forward: bool = true) -> void:
	if not is_instance_valid(carried_item):
		_clear_carry_state()
		return

	var item := carried_item
	if item is SimpleItem and (item as SimpleItem).has_method("turn_off_flashlight"):
		(item as SimpleItem).call("turn_off_flashlight")

	_clear_hovered_slot()
	_hide_diggi_button()
	_clear_carry_state()

	var world_root: Node = get_tree().current_scene
	if world_root == null and is_instance_valid(carried_original_parent):
		world_root = carried_original_parent

	var impulse := (-camera.global_basis.z * drop_throw_force + Vector3.UP * 0.6) if throw_forward else Vector3.ZERO
	if item.has_method("detach"):
		item.call("detach", world_root, impulse)
	elif item is RigidBody3D:
		var rb := item as RigidBody3D
		rb.top_level = false
		rb.reparent(world_root, true)
		rb.collision_layer = 1
		rb.collision_mask = 1
		rb.freeze = false
		rb.sleeping = false
		if impulse.length_squared() > 0.001:
			rb.apply_central_impulse(impulse)

	_play_sfx("pick", 0.80, 0.90, -2.0)
	if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_drop"):
		_fps_hands.call("play_drop")


func _on_hand_button_pressed() -> void:
	if is_dead or is_driving or is_transitioning_vehicle or _is_blocking_modal_open():
		return
	var now := Time.get_ticks_msec()
	if now < hand_btn_cd_ms:
		return
	hand_btn_cd_ms = now + 220

	if is_instance_valid(carried_item) and carried_item is SimpleItem and (carried_item as SimpleItem).item_type == SimpleItem.ItemType.FLASHLIGHT:
		store_active_flashlight_in_bag()
		return

	if is_instance_valid(carried_item):
		drop_carried_item(true)
		return

	if not is_instance_valid(hand_ray_cast) or not hand_ray_cast.is_colliding():
		return
	var hit := hand_ray_cast.get_collider()

	var f_slot := _resolve_fluid_slot(hit)
	if is_instance_valid(f_slot):
		var res: Dictionary = f_slot.call("interact", null, self)
		if res.has("detached") and is_instance_valid(res["detached"]):
			pick_up_item(res["detached"] as Node3D)
		elif str(res.get("msg", "")) != "":
			_play_sfx("door", 1.1, 1.25, -3.0)
			_show_feedback(str(res["msg"]), Color(0.95, 0.90, 0.45))
		return

	var target_item := _resolve_carry_target(hit)
	if is_instance_valid(target_item):
		pick_up_item(target_item)


func _on_use_button_pressed() -> void:
	if is_dead or is_driving or is_transitioning_vehicle or _is_blocking_modal_open():
		return

	var hit: Object = hand_ray_cast.get_collider() if (is_instance_valid(hand_ray_cast) and hand_ray_cast.is_colliding()) else null

	if is_instance_valid(carried_item) and carried_item.has_method("use_item"):
		var res: Dictionary = carried_item.call("use_item", self, hit)
		var msg := str(res.get("msg", ""))
		if msg != "":
			_show_feedback(msg, Color(0.35, 1.0, 0.45) if res.get("used", false) else Color(1.0, 0.75, 0.25))
		if res.get("used", false):
			_pour_anim_t = 1.0
			_play_sfx("pour", 0.95, 1.05, 0.0)
		if res.get("mounted", false):
			_clear_carry_state()
		return

	var f_slot := _resolve_fluid_slot(hit)
	if is_instance_valid(f_slot):
		var s_res: Dictionary = f_slot.call("interact", null, self)
		var s_msg := str(s_res.get("msg", ""))
		if s_msg != "":
			_play_sfx("door", 1.1, 1.25, -3.0)
			_show_feedback(s_msg, Color(0.95, 0.90, 0.45))


func _show_feedback(msg: String, col: Color = Color.WHITE) -> void:
	if not is_instance_valid(inspect_hud_label):
		return
	inspect_hud_label.text = msg
	inspect_hud_label.modulate = col
	inspect_hud_label.visible = true
	last_inspect_text = msg
	_feedback_until_ms = Time.get_ticks_msec() + 1400


# ==========================================
# 7. SURVIVAL STATS & ANIMATED VAN ENTER / EXIT SEQUENCE
# ==========================================

func add_water(amount: float) -> void:
	water = clampf(water + amount, 0.0, 100.0)


func add_food(amount: float) -> void:
	huger = clampf(huger + amount, 0.0, 100.0)


func add_hp(amount: int) -> void:
	HP = clampi(HP + amount, 0, 500)


func take_damage(amount: float, cause: String = "") -> void:
	if is_dead:
		return
	if cause != "":
		_last_damage_cause = cause
	HP = maxi(0, HP - int(round(amount)))
	if is_instance_valid(_damage_vignette):
		_damage_vignette.color.a = 0.38
		create_tween().tween_property(_damage_vignette, "color:a", 0.0, 0.45)
	if HP <= 0:
		_trigger_game_over(_last_damage_cause)


func _set_player_hud_active(active: bool) -> void:
	var mode := Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if is_instance_valid(_hud_layer):
		_hud_layer.visible = active
		_hud_layer.process_mode = mode
	if is_instance_valid(hud):
		hud.visible = active
	if is_instance_valid(existing_joystick_hud):
		existing_joystick_hud.set("visible", active)
		existing_joystick_hud.process_mode = mode
	for ch in get_children():
		if ch is CanvasLayer or ch is Control:
			ch.set("visible", active)
			ch.process_mode = mode


func _find_driver_door_and_hinge(veh: Node3D) -> Dictionary:
	if not is_instance_valid(veh):
		return {}
	var best_door: Node3D = null
	var best_hinge: Marker3D = null
	var best_score := INF

	for ch in veh.find_children("*", "Node3D", true, false):
		var n3d := ch as Node3D
		if n3d == veh or n3d is PartSlot or n3d is VehicleWheel3D:
			continue
		if n3d is SimplePart and not (n3d as SimplePart).is_mounted:
			continue
		var hinge := _find_direct_hinge_marker(n3d)
		if hinge != null:
			var kind := _detect_hinge_kind(hinge, n3d)
			if kind != "door":
				continue
			var lp := veh.to_local(n3d.global_position)
			var score := lp.distance_to(Vector3(-0.9, 0.9, 0.2))
			if score < best_score:
				best_score = score
				best_door = n3d
				best_hinge = hinge

	if best_door != null and best_hinge != null:
		return { "door": best_door, "hinge": best_hinge }
	return {}


func _check_vehicle_touch() -> void:
	if is_dead or is_driving or is_transitioning_vehicle:
		return

	var best_veh: Node3D = null
	var best_dist := vehicle_button_hide_dist
	for v in get_tree().get_nodes_in_group("vehicle"):
		if v is Node3D:
			var d := global_position.distance_to((v as Node3D).global_position)
			if d < best_dist:
				best_dist = d
				best_veh = v as Node3D

	nearby_vehicle = best_veh
	if is_instance_valid(V_enter_button):
		V_enter_button.text = "DRIVE CAR"
		V_enter_button.visible = is_instance_valid(nearby_vehicle)


func _on_enter_v_pressed() -> void:
	if not is_dead and not is_driving and not is_transitioning_vehicle and is_instance_valid(nearby_vehicle):
		_enter_vehicle(nearby_vehicle)


func _enter_vehicle(veh: Node3D) -> void:
	if is_dead or not is_instance_valid(veh) or is_driving or is_transitioning_vehicle:
		return

	if is_instance_valid(carried_item): drop_carried_item(false)
	if is_instance_valid(current_gun): holster_weapon()
	_set_fire_held(false)
	if is_instance_valid(_settings_panel): _settings_panel.visible = false
	if is_instance_valid(_settings_backdrop): _settings_backdrop.visible = false
	if is_instance_valid(_bag_panel): _bag_panel.visible = false
	if is_instance_valid(_phone_system) and _phone_system.is_open(): _phone_system.toggle_phone()

	is_transitioning_vehicle = true
	_driven_vehicle = veh
	velocity = Vector3.ZERO
	body.disabled = true
	_set_player_hud_active(false)

	var door_info := _find_driver_door_and_hinge(veh)
	if not door_info.is_empty():
		var d_node := door_info["door"] as Node3D
		var d_hinge := door_info["hinge"] as Marker3D
		if not _is_hinge_open(d_node):
			_toggle_hinge_openable(d_node, d_hinge, "door")
		_play_sfx("door", 0.95, 1.05, 0.0)
		await get_tree().create_timer(0.26).timeout

	if not is_instance_valid(veh):
		is_transitioning_vehicle = false
		_set_player_hud_active(true)
		body.disabled = false
		return

	var veh_fps := veh.get_node_or_null("FPS") as Camera3D
	var seat := veh.find_child("*DriverSeat*", true, false) as Node3D
	var target_cam_tf := veh_fps.global_transform if is_instance_valid(veh_fps) else (
		seat.global_transform if is_instance_valid(seat) else Transform3D(veh.global_basis, veh.to_global(Vector3(-0.42, 1.25, 0.05)))
	)

	var start_cam_pos := camera.global_position
	var start_cam_quat := camera.global_basis.orthonormalized().get_rotation_quaternion()
	var end_cam_pos := target_cam_tf.origin
	var end_cam_quat := target_cam_tf.basis.orthonormalized().get_rotation_quaternion()

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(t: float):
		if not is_instance_valid(camera) or not is_instance_valid(veh):
			return
		var arc_y := sin(t * PI) * 0.14
		camera.global_position = start_cam_pos.lerp(end_cam_pos, t) + Vector3(0.0, arc_y, 0.0)
		var q := start_cam_quat.slerp(end_cam_quat, t)
		camera.global_basis = Basis(q)
	, 0.0, 1.0, 0.52)
	await tw.finished

	if not door_info.is_empty():
		var d_node2 := door_info["door"] as Node3D
		var d_hinge2 := door_info["hinge"] as Marker3D
		if is_instance_valid(d_node2) and _is_hinge_open(d_node2):
			_toggle_hinge_openable(d_node2, d_hinge2, "door")
		_play_sfx("door", 0.85, 0.92, 1.0)
		await get_tree().create_timer(0.24).timeout

	head.position = _head_base_pos
	head.rotation = Vector3.ZERO
	camera.position = _cam_base_pos
	camera.rotation = Vector3.ZERO

	is_transitioning_vehicle = false
	is_driving = true
	visible = false
	if is_instance_valid(camera):
		camera.current = false

	reparent(veh, false)
	if is_instance_valid(seat):
		transform = seat.transform
	else:
		position = Vector3(-0.42, 0.85, 0.05)
		rotation = Vector3.ZERO

	for cam in veh.find_children("*", "Camera3D", true, false):
		if not is_ancestor_of(cam):
			(cam as Camera3D).current = true
			break
	for cl in veh.find_children("*", "CanvasLayer", true, false):
		if not is_ancestor_of(cl):
			(cl as CanvasLayer).visible = true
	for ctrl in veh.find_children("*", "Control", true, false):
		if not is_ancestor_of(ctrl) and (ctrl.get_parent() == veh or ctrl.get_parent() is CanvasLayer):
			(ctrl as Control).visible = true

	if "is_occupied" in veh:
		veh.set("is_occupied", true)
	if "driver" in veh:
		veh.set("driver", self)
	if "player" in veh:
		veh.set("player", self)
	if veh.has_method("on_driver_entered"):
		veh.call("on_driver_entered", self)


func exit_vehicle() -> void:
	if (not is_driving and not is_transitioning_vehicle) or is_transitioning_vehicle:
		return

	var veh := _driven_vehicle
	is_driving = false
	is_transitioning_vehicle = true
	_driven_vehicle = null

	var start_cam_tf := camera.global_transform
	if is_instance_valid(veh):
		var veh_fps := veh.get_node_or_null("FPS") as Camera3D
		if is_instance_valid(veh_fps):
			start_cam_tf = veh_fps.global_transform

	var world_root := get_tree().current_scene
	if world_root != null:
		reparent(world_root, true)

	if is_instance_valid(veh):
		if "is_occupied" in veh: veh.set("is_occupied", false)
		if "driver" in veh: veh.set("driver", null)
		if "player" in veh: veh.set("player", null)
		if veh.has_method("on_driver_exited"): veh.call("on_driver_exited", self)

		for cam in veh.find_children("*", "Camera3D", true, false):
			if not is_ancestor_of(cam):
				(cam as Camera3D).current = false
		for cl in veh.find_children("*", "CanvasLayer", true, false):
			if not is_ancestor_of(cl):
				(cl as CanvasLayer).visible = false

	var target_player_pos := global_position
	var target_yaw := rotation.y
	if is_instance_valid(veh):
		var exit_pt := veh.find_child("*ExitPoint*", true, false) as Node3D
		target_player_pos = exit_pt.global_position if is_instance_valid(exit_pt) else veh.to_global(Vector3(-2.1, 0.6, 0.0))
		target_yaw = veh.global_rotation.y

	global_position = target_player_pos
	rotation = Vector3(0.0, target_yaw, 0.0)
	head.position = _head_base_pos
	head.rotation = Vector3.ZERO
	camera.position = _cam_base_pos
	camera.rotation = Vector3.ZERO

	var end_cam_tf := camera.global_transform
	camera.global_transform = start_cam_tf
	camera.current = true
	visible = true

	var door_info := _find_driver_door_and_hinge(veh)
	if not door_info.is_empty():
		var d_node := door_info["door"] as Node3D
		var d_hinge := door_info["hinge"] as Marker3D
		if not _is_hinge_open(d_node):
			_toggle_hinge_openable(d_node, d_hinge, "door")
		_play_sfx("door", 0.95, 1.05, 0.0)
		await get_tree().create_timer(0.24).timeout

	var s_pos := start_cam_tf.origin
	var s_quat := start_cam_tf.basis.orthonormalized().get_rotation_quaternion()
	var e_pos := end_cam_tf.origin
	var e_quat := end_cam_tf.basis.orthonormalized().get_rotation_quaternion()

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(t: float):
		if not is_instance_valid(camera):
			return
		var arc_y := sin(t * PI) * 0.14
		camera.global_position = s_pos.lerp(e_pos, t) + Vector3(0.0, arc_y, 0.0)
		var q := s_quat.slerp(e_quat, t)
		camera.global_basis = Basis(q)
	, 0.0, 1.0, 0.50)
	await tw.finished

	if not door_info.is_empty():
		var d_node2 := door_info["door"] as Node3D
		var d_hinge2 := door_info["hinge"] as Marker3D
		if is_instance_valid(d_node2) and _is_hinge_open(d_node2):
			_toggle_hinge_openable(d_node2, d_hinge2, "door")
		_play_sfx("door", 0.85, 0.92, 1.0)

	head.position = _head_base_pos
	head.rotation = Vector3.ZERO
	camera.position = _cam_base_pos
	camera.rotation = Vector3.ZERO
	body.disabled = false
	is_transitioning_vehicle = false
	_set_player_hud_active(true)


# ==========================================
# 8. MAIN LOOP: SURVIVAL, DIZZY, VENOM, FOOTSTEPS, INTERACT & GAME OVER
# ==========================================

func _sync_carried_item_transform() -> void:
	if is_dead or is_driving or is_transitioning_vehicle or not is_instance_valid(carried_item):
		return
	var use_hand: bool = is_instance_valid(item_hand) and head.is_ancestor_of(item_hand)
	var look_basis: Basis = (item_hand.global_basis if use_hand else camera.global_basis).orthonormalized()

	var pour_offset := Vector3.ZERO
	if _pour_anim_t > 0.001:
		var tilt_ang := sin(_pour_anim_t * PI) * deg_to_rad(52.0)
		look_basis = look_basis * Basis(Vector3.RIGHT, -tilt_ang)
		pour_offset = (-look_basis.z * 0.16) + (look_basis.y * 0.05)

	var anchor_pos: Vector3 = (item_hand.to_global(carry_offset) if use_hand else (camera.global_position + (-look_basis.z * 1.55) + (-look_basis.y * 0.22) + (look_basis * carry_offset))) + pour_offset
	var target_tf := Transform3D(look_basis, anchor_pos - (look_basis * _carried_mesh_center))
	carried_item.global_transform = target_tf
	if carried_item is RigidBody3D:
		PhysicsServer3D.body_set_state((carried_item as RigidBody3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target_tf)


func _process(delta: float) -> void:
	if _settings_holding and is_instance_valid(_settings_btn):
		_settings_hold_t += delta
		var pct := int(clampf(_settings_hold_t / 0.35, 0.0, 1.0) * 100.0)
		_settings_btn.text = "%d%%" % pct
		if _settings_hold_t >= 0.35:
			_settings_holding = false
			_settings_hold_t = 0.0
			_settings_btn.text = "SET"
			_toggle_settings_menu()

	if is_dead or is_driving or is_transitioning_vehicle:
		return

	if _pour_anim_t > 0.0:
		_pour_anim_t = move_toward(_pour_anim_t, 0.0, delta * 2.2)

	_sync_carried_item_transform()
	_update_fp_action_animation(delta)

	if is_instance_valid(_venom_vignette):
		if venom_level > 0.1:
			_venom_pulse_t += delta * 4.2
			var v_ratio := clampf(venom_level / 100.0, 0.15, 1.0)
			_venom_vignette.color.a = (0.14 + 0.10 * sin(_venom_pulse_t)) * v_ratio
		else:
			_venom_vignette.color.a = move_toward(_venom_vignette.color.a, 0.0, delta * 0.8)

	if _hitmarker_timer > 0.0:
		_hitmarker_timer -= delta
		if _hitmarker_timer <= 0.0:
			for l in _hit_lines:
				if is_instance_valid(l):
					l.visible = false

	if is_instance_valid(camera):
		var target_fov := _base_fov
		var sniper_scoped := false
		if is_aiming and is_instance_valid(current_gun):
			target_fov = float(current_gun.get("zoom_fov")) if ("zoom_fov" in current_gun) else (_base_fov - 22.0)
			sniper_scoped = ("is_sniper" in current_gun) and (current_gun.get("is_sniper") == true)
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 14.0, 0.0, 1.0))
		if is_instance_valid(_scope_overlay):
			_scope_overlay.visible = sniper_scoped


func _physics_process(delta: float) -> void:
	var gsm := get_node_or_null("/root/GameSaveManager")
	if gsm != null and bool(gsm.get("is_applying_save")):
		velocity = Vector3.ZERO
		return

	_autosave_timer -= delta
	if _autosave_timer <= 0.0:
		_autosave_timer = 20.0
		if gsm != null:
			gsm.call("save_full_game")

	if is_dead:
		return

	var night_now := _is_night_time()
	if enable_survival_drain:
		var hunger_mult := night_hunger_multiplier if night_now else 0.65
		var thirst_mult := 0.65 if night_now else day_thirst_multiplier
		huger = maxf(0.0, huger - 0.14 * hunger_mult * delta)
		water = maxf(0.0, water - 0.18 * thirst_mult * delta)

		if huger <= 0.0:
			_last_damage_cause = "Starvation (Night Hunger)"
			_hp_drain_accum += 5.0 * delta
		elif huger < 20.0:
			_last_damage_cause = "Severe Hunger"
			_hp_drain_accum += 1.5 * delta

		if water <= 0.0:
			_last_damage_cause = "Dehydration (Desert Heat)"
			_hp_drain_accum += 6.5 * delta
		elif water < 20.0:
			_last_damage_cause = "Severe Dehydration"
			_hp_drain_accum += 1.8 * delta

	if venom_level > 0.1:
		var v_dps := lerpf(3.5, 11.0, clampf(venom_level / 100.0, 0.0, 1.0))
		_last_damage_cause = "%s Venom" % (venom_source if venom_source != "" else "Creature")
		_hp_drain_accum += v_dps * delta

	if _hp_drain_accum >= 1.0:
		var whole_dmg := int(floor(_hp_drain_accum))
		_hp_drain_accum -= float(whole_dmg)
		HP = maxi(0, HP - whole_dmg)
		if HP <= 0:
			_trigger_game_over(_last_damage_cause)
			return

	if is_driving or is_transitioning_vehicle:
		return

	if carried_item != null and not is_instance_valid(carried_item):
		_clear_carry_state()
	if current_gun != null and not is_instance_valid(current_gun):
		current_gun = null
		current_gun_key = ""
		_refresh_weapon_hud()

	var dizzy_severity := 0.0
	if water < 25.0:
		dizzy_severity = maxf(dizzy_severity, (25.0 - water) / 25.0)
	if huger < 25.0:
		dizzy_severity = maxf(dizzy_severity, (25.0 - huger) / 25.0)

	if dizzy_severity > 0.01:
		_dizzy_phase += delta * (2.5 + dizzy_severity * 2.4)
		if is_instance_valid(_dizzy_vignette):
			_dizzy_vignette.color.a = (0.16 + absf(sin(_dizzy_phase * 0.85)) * 0.28) * dizzy_severity
		if is_instance_valid(_dizzy_warn_lbl):
			_dizzy_warn_lbl.visible = true
			if water < 25.0 and huger < 25.0:
				_dizzy_warn_lbl.text = "😵 CHAKKAR AA RAHA HAI! PYAAS & BHOOKH BAHUT TEZ HAI!"
			elif water < 25.0:
				_dizzy_warn_lbl.text = "🥵 PYAAS SE CHAKKAR! BAG SE COCONUT 🥥 YA PANI PIYO!"
			else:
				_dizzy_warn_lbl.text = "💫 BHOOKH SE KAMZORI & CHAKKAR! FRUIT 🍎 YA RATION KHAO!"
	else:
		if is_instance_valid(_dizzy_vignette):
			_dizzy_vignette.color.a = move_toward(_dizzy_vignette.color.a, 0.0, delta * 0.8)
		if is_instance_valid(_dizzy_warn_lbl):
			_dizzy_warn_lbl.visible = false

	if is_instance_valid(_time_badge_lbl):
		if night_now:
			_time_badge_lbl.text = "NIGHT (HUNGER+)"
			_time_badge_lbl.add_theme_color_override("font_color", Color(0.55, 0.78, 1.0))
		else:
			_time_badge_lbl.text = "DAY (THIRST+)"
			_time_badge_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))

	if is_instance_valid(_venom_warn_lbl):
		_venom_warn_lbl.visible = (venom_level > 0.1)
		if _venom_warn_lbl.visible:
			_venom_warn_lbl.text = "%s VENOM (%d%%) — TAP +INJ!" % [venom_source.to_upper(), int(round(venom_level))]

	if is_instance_valid(_fps_label):
		_fps_label.text = " %d FPS" % Engine.get_frames_per_second()
	if is_instance_valid(_money_label):
		_money_label.text = "₹%d  " % player_money
	if is_instance_valid(_hp_bar):
		_hp_bar.value = HP
	if is_instance_valid(_hp_val_lbl):
		_hp_val_lbl.text = str(HP)
	if is_instance_valid(_hunger_bar):
		_hunger_bar.value = huger
	if is_instance_valid(_water_bar):
		_water_bar.value = water
	if is_instance_valid(_stamina_bar):
		_stamina_bar.value = stamina

	if is_instance_valid(_dist_label):
		var km := Vector2(global_position.x, global_position.z).length() / 1000.0
		_dist_label.text = "%.2f KM" % km

	if is_instance_valid(_compass_label):
		var deg := int(fposmod(-rad_to_deg(global_rotation.y), 360.0))
		var dir_str := "N"
		if deg >= 45 and deg < 135: dir_str = "E"
		elif deg >= 135 and deg < 225: dir_str = "S"
		elif deg >= 225 and deg < 315: dir_str = "W"
		_compass_label.text = "%s  |  %03d°" % [dir_str, deg]

	inspect_timer -= delta
	if inspect_timer <= 0.0:
		inspect_timer = 0.08
		_update_part_inspect()

	var on_flr := is_on_floor()
	if on_flr and not _was_on_floor:
		_land_dip = clampf(-_last_air_vy * 0.032, 0.04, 0.22)
		_land_pitch = clampf(-_last_air_vy * 0.014, 0.02, 0.09)
		_play_sfx("land", 0.90, 1.05, clampf(-_last_air_vy * 0.8 - 6.0, -8.0, 2.0))
	_was_on_floor = on_flr

	if not on_flr:
		_last_air_vy = velocity.y
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
		_land_dip = -0.075
		_land_pitch = 0.055
		_play_sfx("jump", 0.96, 1.05, -2.0)

	if carried_item == null and (is_firing_held or Input.is_action_pressed("ui_menu")):
		if is_instance_valid(current_gun) and current_gun.has_method("shoot"):
			current_gun.call("shoot")

	var want_sprint := (is_sprinting or Input.is_key_pressed(KEY_SHIFT)) and carried_item == null and not is_aiming and stamina > 2.0
	var active_speed: float = CARRY_SPEED if carried_item != null else (SPRINT_SPEED if want_sprint else SPEED)

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * active_speed
		velocity.z = direction.z * active_speed
		if want_sprint:
			stamina = maxf(0.0, stamina - 18.0 * delta)
		else:
			stamina = minf(100.0, stamina + 12.0 * delta)
		if not is_moving and not is_firing_held:
			is_moving = true
			animate_crosshair(true, 0.3)
	else:
		velocity.x = move_toward(velocity.x, 0, active_speed)
		velocity.z = move_toward(velocity.z, 0, active_speed)
		stamina = minf(100.0, stamina + 16.0 * delta)
		if is_moving and not is_firing_held:
			is_moving = false
			animate_crosshair(false, 0.3)

	move_and_slide()

	# Ground Fall-Through Guard (Player kabhi bhi zameen ke neeche nahi girega)
	var wrm := get_node_or_null("/root/WorldRoadMath")
	if wrm != null and wrm.has_method("get_terrain_height"):
		var raw_h: float = float(wrm.call("get_terrain_height", global_position.x, global_position.z))
		var road_h: float = float(wrm.call("get_road_y", global_position.z)) if wrm.has_method("get_road_y") else raw_h
		var floor_y: float = clampf(raw_h, road_h - 3.2, road_h + 3.8)
		if global_position.y < floor_y - 1.2:
			global_position.y = floor_y + 1.2
			velocity.y = 0.0

	_update_locomotion_camera_bob(delta, input_dir, on_flr, want_sprint, dizzy_severity)
	_sync_carried_item_transform()
	_check_vehicle_touch()


func _update_locomotion_camera_bob(delta: float, input_dir: Vector2, on_flr: bool, sprinting: bool, dizzy_sev: float = 0.0) -> void:
	if not is_instance_valid(camera):
		return

	_land_dip = lerpf(_land_dip, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	_land_pitch = lerpf(_land_pitch, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	var horiz_spd := Vector2(velocity.x, velocity.z).length()
	var bob_offset := Vector3.ZERO
	var target_roll := -input_dir.x * 0.018

	var dizzy_pitch := 0.0
	if dizzy_sev > 0.01:
		target_roll += sin(_dizzy_phase) * 0.068 * dizzy_sev
		dizzy_pitch = cos(_dizzy_phase * 1.35) * 0.028 * dizzy_sev
		bob_offset.x += sin(_dizzy_phase * 0.9) * 0.04 * dizzy_sev

	if on_flr and horiz_spd > 0.25:
		var freq := 13.5 if sprinting else 9.2
		var amp_y := 0.062 if sprinting else 0.032
		var amp_x := 0.042 if sprinting else 0.022
		_walk_bob_t += delta * freq

		var step_idx := floorf(_walk_bob_t / PI)
		if step_idx != _prev_step_phase:
			_prev_step_phase = step_idx
			if sprinting:
				_play_sfx("footstep", 1.08, 1.22, -2.0)
			else:
				_play_sfx("footstep", 0.88, 1.02, -6.5)

		bob_offset.y = absf(sin(_walk_bob_t)) * -amp_y
		bob_offset.x += cos(_walk_bob_t * 0.5) * amp_x
		target_roll += cos(_walk_bob_t * 0.5) * (0.016 if sprinting else 0.008)
	else:
		_walk_bob_t = 0.0
		_prev_step_phase = 0.0

	var target_cam_pos := _cam_base_pos + bob_offset + Vector3(0.0, -_land_dip, 0.0)
	camera.position = camera.position.lerp(target_cam_pos, clampf(delta * 16.0, 0.0, 1.0))
	camera.rotation.x = lerpf(camera.rotation.x, _land_pitch + dizzy_pitch, clampf(delta * 14.0, 0.0, 1.0))
	camera.rotation.z = lerpf(camera.rotation.z, target_roll, clampf(delta * 12.0, 0.0, 1.0))


func _clear_hovered_slot() -> void:
	if is_instance_valid(hovered_slot):
		hovered_slot.set_ghost_visible(false)
	hovered_slot = null


func _find_nearest_slot(part: SimplePart) -> PartSlot:
	if not is_instance_valid(part):
		return null
	var part_pos := part.to_global(_carried_mesh_center)
	var best_slot: PartSlot = null
	var best_dist := ghost_show_dist
	for node in get_tree().get_nodes_in_group("part_slots"):
		var slot := node as PartSlot
		if slot == null or not slot.can_attach(part):
			continue
		var d := part_pos.distance_to(slot.get_snap_position())
		if d < best_dist:
			best_dist = d
			best_slot = slot
	return best_slot


func _update_part_inspect() -> void:
	if not is_instance_valid(inspect_hud_label):
		return
	if is_dead or is_driving or is_transitioning_vehicle or _is_blocking_modal_open():
		_clear_hovered_slot()
		_hide_door_button()
		_hide_diggi_button()
		if is_instance_valid(_hand_btn): _hand_btn.visible = false
		if is_instance_valid(_use_btn): _use_btn.visible = false
		inspect_hud_label.visible = false
		last_inspect_text = ""
		return

	var hit_col: Object = null
	var hit_pos := Vector3.ZERO
	var has_hit := is_instance_valid(hand_ray_cast) and hand_ray_cast.is_colliding()
	if has_hit:
		hit_col = hand_ray_cast.get_collider()
		hit_pos = hand_ray_cast.get_collision_point()

	var hinge_info := _find_hinge_openable(hit_col)
	if not hinge_info.is_empty():
		_focused_openable = hinge_info["node"] as Node3D
		_focused_hinge = hinge_info["hinge"] as Marker3D
		_focused_openable_kind = str(hinge_info["kind"])
		_update_door_button_ui(_focused_openable, _focused_openable_kind)
	else:
		_hide_door_button()

	if is_instance_valid(carried_item) and is_instance_valid(camera):
		var ray_origin := camera.global_position
		var ray_dir := -camera.global_basis.z
		var found_diggi: VehicleDiggi = null
		var found_pos := Vector3.ZERO
		for d_node in get_tree().get_nodes_in_group("vehicle_diggi"):
			var dg := d_node as VehicleDiggi
			if dg == null:
				continue
			var res := dg.find_place_point(ray_origin, ray_dir, hit_pos, has_hit)
			if res.get("ok", false):
				found_diggi = dg
				found_pos = res["pos"]
				break
		if found_diggi != null:
			if is_instance_valid(_focused_diggi) and _focused_diggi != found_diggi:
				_focused_diggi.hide_preview()
			_focused_diggi = found_diggi
			_diggi_place_pos = found_pos
			_focused_diggi.show_preview(_diggi_place_pos)
			if is_instance_valid(_diggi_btn):
				_diggi_btn.visible = true
		else:
			_hide_diggi_button()
	else:
		_hide_diggi_button()

	if is_instance_valid(carried_item) and carried_item is SimplePart:
		var sp := carried_item as SimplePart
		var slot := _find_nearest_slot(sp)
		if slot != hovered_slot:
			_clear_hovered_slot()
			hovered_slot = slot
		if is_instance_valid(hovered_slot):
			hovered_slot.set_ghost_visible(true)
			var dist := sp.to_global(_carried_mesh_center).distance_to(hovered_slot.get_snap_position())
			if dist <= auto_attach_dist:
				var target_slot := hovered_slot
				_clear_hovered_slot()
				_clear_carry_state()
				if target_slot.attach(sp):
					_play_sfx("door", 1.15, 1.30, -1.0)
					_show_feedback("Attached %s" % sp.part_name, Color(0.25, 1.0, 0.35))
					if is_instance_valid(_fps_hands) and _fps_hands.has_method("play_drop"):
						_fps_hands.call("play_drop")
				return
	else:
		_clear_hovered_slot()

	var f_slot := _resolve_fluid_slot(hit_col)
	var carry_target := _resolve_carry_target(hit_col)

	if is_instance_valid(_hand_btn):
		if is_instance_valid(carried_item) and carried_item is SimpleItem and (carried_item as SimpleItem).item_type == SimpleItem.ItemType.FLASHLIGHT:
			_hand_btn.text = "PUT IN BAG"
			_hand_btn.visible = true
		elif is_instance_valid(carried_item):
			_hand_btn.text = "DROP"
			_hand_btn.visible = true
		elif is_instance_valid(carry_target) or (is_instance_valid(f_slot) and "mounted_item" in f_slot and is_instance_valid(f_slot.get("mounted_item"))):
			if is_instance_valid(carry_target) and (carry_target.is_in_group("coconut") or carry_target.is_in_group("fruit") or carry_target.is_in_group("pickup")):
				_hand_btn.text = "PUT IN BAG"
			else:
				_hand_btn.text = "GRAB"
			_hand_btn.visible = true
		else:
			_hand_btn.visible = false

	if is_instance_valid(_use_btn):
		if is_instance_valid(carried_item) and carried_item.has_method("use_item"):
			_use_btn.text = "POUR / USE"
			_use_btn.visible = true
		elif is_instance_valid(f_slot):
			_use_btn.text = "OPEN / CLOSE CAP"
			_use_btn.visible = true
		else:
			_use_btn.visible = false

	if Time.get_ticks_msec() < _feedback_until_ms:
		return

	var inspect_txt := ""
	var inspect_col := Color.WHITE
	if is_instance_valid(f_slot) and f_slot.has_method("get_inspect_info"):
		var info: Dictionary = f_slot.call("get_inspect_info")
		inspect_txt = str(info.get("text", ""))
		inspect_col = info.get("color", Color.WHITE)
	elif is_instance_valid(carry_target) and carry_target.has_method("get_inspect_info"):
		var info2: Dictionary = carry_target.call("get_inspect_info")
		inspect_txt = str(info2.get("text", ""))
		inspect_col = info2.get("color", Color.WHITE)
	elif is_instance_valid(carry_target):
		if carry_target.is_in_group("coconut"):
			inspect_txt = "🥥 Fresh Coconut (Bag mein rakhein)"
			inspect_col = Color(0.55, 1.0, 0.65)
		elif carry_target.is_in_group("fruit"):
			inspect_txt = "🍎 Wild Desert Fruit (Bag mein rakhein)"
			inspect_col = Color(1.0, 0.78, 0.35)
		else:
			inspect_txt = carry_target.name.capitalize()
			inspect_col = Color(0.85, 0.95, 1.0)

	if inspect_txt != "":
		inspect_hud_label.text = inspect_txt
		inspect_hud_label.modulate = inspect_col
		inspect_hud_label.visible = true
		last_inspect_text = inspect_txt
	else:
		inspect_hud_label.visible = false
		last_inspect_text = ""


func animate_crosshair(expand: bool, duration: float = 0.2) -> void:
	if not is_instance_valid(cross_top) or not is_instance_valid(cross_bottom) or not is_instance_valid(cross_right) or not is_instance_valid(cross_left):
		return
	if cross_tween and cross_tween.is_valid():
		cross_tween.kill()
	var d := 14.0 if expand else (3.5 if is_aiming else 6.0)
	cross_tween = create_tween().set_parallel(true)
	cross_tween.tween_property(cross_top, "position:y", -d, duration)
	cross_tween.tween_property(cross_bottom, "position:y", d, duration)
	cross_tween.tween_property(cross_right, "position:x", d, duration)
	cross_tween.tween_property(cross_left, "position:x", -d, duration)


func _on_save_pressed() -> void:
	if _save_in_progress:
		return
	var gsm := get_node_or_null("/root/GameSaveManager")
	if gsm == null or not gsm.has_method("save_full_game"):
		_show_feedback("❌ Save Manager Missing!", Color(1.0, 0.35, 0.35))
		return
	_save_in_progress = true
	var ok := bool(gsm.call("save_full_game"))
	_save_in_progress = false
	if ok:
		_show_feedback("✅ Game Saved (Encrypted)!", Color(0.35, 1.0, 0.55))
	else:
		_show_feedback("❌ Save Failed!", Color(1.0, 0.35, 0.35))


func _on_delete_full_save_pressed() -> void:
	var gsm := get_node_or_null("/root/GameSaveManager")
	if gsm != null and gsm.has_method("delete_all_saves_and_media"):
		gsm.call("delete_all_saves_and_media")
	if is_instance_valid(_phone_system):
		_phone_system.clear_all_media_and_state()
	_show_feedback("🗑️ Pura Save, Images & Videos Delete Ho Gaye!", Color(1.0, 0.45, 0.35))
	await get_tree().create_timer(0.8).timeout
	if get_tree() != null:
		get_tree().reload_current_scene()

func _build_pause_menu_panel() -> void:
	_pause_menu_overlay = Control.new()
	_pause_menu_overlay.name = "PauseMenuOverlay"
	_pause_menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_menu_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_menu_overlay.z_index = 140
	_pause_menu_overlay.visible = false
	hud.add_child(_pause_menu_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.03, 0.05, 0.72)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_menu_overlay.add_child(bg)

	_pause_menu_panel = PanelContainer.new()
	_pause_menu_panel.anchor_left = 0.5
	_pause_menu_panel.anchor_right = 0.5
	_pause_menu_panel.anchor_top = 0.5
	_pause_menu_panel.anchor_bottom = 0.5
	_pause_menu_panel.offset_left = -165.0
	_pause_menu_panel.offset_right = 165.0
	_pause_menu_panel.offset_top = -148.0
	_pause_menu_panel.offset_bottom = 148.0
	_pause_menu_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.06, 0.09, 0.94), Color(1.0, 1.0, 1.0, 0.92), 12, 2))
	_pause_menu_overlay.add_child(_pause_menu_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_pause_menu_panel.add_child(vb)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(title)

	var resume_b := _make_action_btn("PauseResumeBtn", "RESUME", Color(0.95, 0.96, 0.98, 0.94), Color.WHITE, 14, vb)
	resume_b.custom_minimum_size = Vector2(0, 42)
	resume_b.add_theme_color_override("font_color", Color(0.06, 0.08, 0.11))
	_bind_touch_button(resume_b, func(): _set_game_paused(false))

	var settings_b := _make_action_btn("PauseSettingsBtn", "SETTINGS", Color(0.10, 0.12, 0.16, 0.80), Color.WHITE, 14, vb)
	settings_b.custom_minimum_size = Vector2(0, 42)
	_bind_touch_button(settings_b, func():
		if is_instance_valid(_pause_menu_overlay):
			_pause_menu_overlay.visible = false
		_toggle_settings_menu()
	)

	var save_b := _make_action_btn("PauseSaveBtn", "SAVE GAME", Color(0.10, 0.12, 0.16, 0.80), Color.WHITE, 14, vb)
	save_b.custom_minimum_size = Vector2(0, 42)
	_bind_touch_button(save_b, _on_save_pressed)

	var exit_b := _make_action_btn("PauseExitBtn", "EXIT", Color(0.24, 0.09, 0.10, 0.90), Color.WHITE, 14, vb)
	exit_b.custom_minimum_size = Vector2(0, 42)
	_bind_touch_button(exit_b, func():
		_on_save_pressed()
		if get_tree() != null:
			get_tree().paused = false
			get_tree().quit()
	)


func _toggle_pause_menu() -> void:
	_set_game_paused(not _is_paused)


func _set_game_paused(paused: bool) -> void:
	_is_paused = paused
	_set_fire_held(false)
	if is_instance_valid(_pause_menu_overlay):
		_pause_menu_overlay.visible = paused
		if paused:
			_pause_menu_overlay.move_to_front()
	if not paused:
		if is_instance_valid(_settings_panel): _settings_panel.visible = false
		if is_instance_valid(_settings_backdrop): _settings_backdrop.visible = false
	if get_tree() != null:
		get_tree().paused = paused
