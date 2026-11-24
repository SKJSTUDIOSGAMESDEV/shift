extends VehicleBody3D
class_name SimpleVehicle

enum SteerControlMode {
	BUTTONS,
	STEERING_WHEEL,
	TILT
}

enum GearMode {
	REVERSE = -1,
	NEUTRAL = 0,
	DRIVE = 1
}

enum DoorOpenFilter {
	ALL_DOORS_AND_LIDS,
	ONLY_DOORS,
	FRONT_DOORS_ONLY,
	NO_BONNET_OR_DIGGI,
	LOCKED_NONE
}

var _tilt_neutral: float = 0.0
var _tilt_calibrated: bool = false

	
												


@export_group("Inspector Sliders: Damage, Explosion & Part Spawn")
@export_range(0.1, 3.0, 0.05) var damage_factor: float = 1.0
@export_range(0, 12, 1) var parts_spawn_count: int = 4
@export_range(0.0, 100.0, 1.0) var min_part_condition: float = 25.0
@export_range(0.0, 100.0, 1.0) var max_part_condition: float = 100.0
@export var door_open_filter: DoorOpenFilter = DoorOpenFilter.ALL_DOORS_AND_LIDS
@export var enable_vehicle_explosion: bool = true
@export var explode_impact_threshold: float = 28.0

@export_group("Engine Audio (Inspector Selectable Start + Loop)")
@export var engine_start_sfx: AudioStream = null
@export var engine_start_volume_db: float = 2.0
@export var idle_switch_speed_kmh: float = 8.0
@export var throttle_loop_back_min: float = 6.0
@export var throttle_loop_back_max: float = 8.0

@export_group("BeamNG-Style Soft-Body Crash Deformation")
@export var enable_softbody_smash: bool = true
@export_range(0.5, 3.5, 0.05) var smash_radius: float = 1.75
@export_range(0.05, 0.85, 0.01) var smash_max_dent_depth: float = 0.48
@export var smash_strength_mult: float = 0.026

@export_group("Driving & Exact 1:1 Responsive Steering")
@export var max_engine_force: float = 920.0
@export var max_brake_force: float = 48.0
@export var max_steering: float = 0.48
@export var steering_response_speed: float = 22.0
@export var max_speed_kmh: float = 100.0
@export var invert_throttle: bool = false
@export var throttle_ramp_up: float = 2.6
@export var throttle_ramp_down: float = 3.2
@export var max_accel_ms2: float = 4.6
@export var coast_brake_force: float = 0.55
@export var coast_air_drag: float = 0.016
@export var steering_visual_max_deg: float = 240.0
@export var steering_spin_axis: Vector3 = Vector3(0.0, 1.0, 0.0)
@export var invert_steering_visual: bool = false

@export_group("Engine Ignition & Hill Stall")
@export var auto_start_on_enter: bool = false
@export var max_climb_angle_good_tyres: float = 28.0
@export var max_climb_angle_bad_tyres: float = 10.0
@export var climb_stall_delay: float = 0.70

@export_group("Tyre Condition, Stability & Puncture Drift")
@export var flat_tyre_threshold: float = 15.0
@export var flat_tyre_speed_mult: float = 0.42
@export var flat_tyre_pull_strength: float = 0.30
@export var flat_tyre_drift_strength: float = 1.35
@export var flat_tyre_tilt_strength: float = 0.90
@export var worn_tyre_sway_strength: float = 0.45
@export var speed_shake_strength: float = 0.42

@export_group("Ground Stick & Anti-Fly Fix")
@export var vehicle_gravity_scale: float = 1.65
@export var ground_downforce: float = 22.0
@export var airborne_pull_mult: float = 1.6
@export var max_upward_pop_vel: float = 1.8

@export_group("Fuel, Radiator Water, Engine Oil & Heat")
@export var show_inbuilt_hud: bool = true
@export var steer_control_mode: SteerControlMode = SteerControlMode.STEERING_WHEEL
@export var tilt_sensitivity: float = 3.0
@export var max_fuel: float = 100.0
@export var fuel_burn_per_sec: float = 0.35
@export var idle_fuel_burn: float = 0.03
@export var max_water: float = 100.0
@export var water_use_rate: float = 0.14
@export var water_boil_rate: float = 1.35
@export var max_oil: float = 5.0
@export var oil_use_per_sec: float = 0.012
@export var max_engine_heat: float = 100.0
@export var ambient_temp: float = 24.0
@export var heat_rise_rate: float = 6.5
@export var heat_cool_rate: float = 8.5
@export var break_engine_at_100_heat: bool = true
@export var radiator_local_offset: Vector3 = Vector3(0.0, 0.9, 1.85)
@export var radiator_interact_radius: float = 4.2

@export_group("Inbuilt Lights (Headlights + Brake Lights)")
@export var enable_inbuilt_lights: bool = true
@export var flip_lights_z: bool = false
@export var headlight_local_offset: Vector3 = Vector3(0.68, 0.72, 2.05)
@export var brakelight_local_offset: Vector3 = Vector3(0.68, 0.76, -2.05)
@export var headlight_energy: float = 4.5
@export var headlight_range: float = 45.0

@export_group("Diggi (Trunk Cargo Storage)")
@export var enable_diggi: bool = true
@export var diggi_local_offset: Vector3 = Vector3(0.0, 0.85, -1.65)
@export var diggi_box_size: Vector3 = Vector3(1.5, 1.1, 1.4)
@export var diggi_max_items: int = 8

@export_group("Camera Drag & G-Force")
@export var cam_drag_sensitivity: float = 0.005
@export var auto_center_cam: bool = false
@export var auto_center_delay: float = 2.0
@export var g_force_strength: float = 0.75
@export var cam_shake_strength: float = 0.65
@export var exit_ground_clearance: float = 1.15

@export_group("Controls (FB / LR InputMap Actions)")
@export var action_forward: String = "F"
@export var action_back: String = "B"
@export var action_left: String = "L"
@export var action_right: String = "R"
@export var action_brake: String = "brake"
@export var action_exit: String = "exit"
@export var action_camera: String = "camera"

@export_group("Physics Anti-Dance & Anti-Sink Fix")
@export var auto_fix_physics: bool = true
@export var enable_park_freeze: bool = true
@export var vehicle_mass: float = 180.0
@export var center_of_mass_offset: Vector3 = Vector3(0.0, -0.40, 0.0)
@export var suspension_stiffness: float = 32.0
@export var suspension_damping_comp: float = 3.2
@export var suspension_damping_relax: float = 3.8
@export var wheel_roll_influence: float = 0.14

@export_group("Part Spawn Filters")
@export var enable_part_spawn: bool = true
@export var spawn_all_parts_loose: bool = false
@export var allow_missing_wheels: bool = true
@export var allow_missing_engine: bool = false
@export var spawn_min_dist: float = 4.5
@export var spawn_max_dist: float = 14.0
@export var spawn_height_offset: float = 0.35

@export_group("Wear & Crash Thresholds")
@export var tyre_wear_per_100m: float = 1.8
@export var crash_damage_threshold: float = 5.5
@export var part_flyoff_threshold: float = 17.0

@onready var fps_cam: Camera3D = get_node_or_null("FPS")
@onready var tps_arm: SpringArm3D = get_node_or_null("SpringArm3D")
@onready var tps_cam: Camera3D = get_node_or_null("SpringArm3D/TPS")
@onready var exit_point: Marker3D = get_node_or_null("ExitPoint")
@onready var radiator_point: Marker3D = get_node_or_null("RadiatorPoint")
@onready var diggi_marker: Marker3D = get_node_or_null("Diggi") if has_node("Diggi") else get_node_or_null("Trunk")
@onready var ui: Control = get_node_or_null("UI")
@onready var idle_sfx = get_node_or_null("idle")
@onready var throttle_sfx = get_node_or_null("throttle")
@onready var engine_bracking = get_node_or_null("engine_barcking") if has_node("engine_barcking") else (get_node_or_null("engine_brakeing") if has_node("engine_brakeing") else get_node_or_null("engine_braking"))
@onready var Steering = get_node_or_null("Steering")


# ==========================================
# INNER CLASS 1: IN-CAR TACTICAL RADAR MINI-MAP
# ==========================================
class VehicleRadarMiniMap extends Control:
	var vehicle_ref: Node3D = null
	var road_node: Node = null
	var scan_range: float = 110.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var sz := size
		var center := sz * 0.5
		var radius := minf(sz.x, sz.y) * 0.5 - 3.0

		draw_circle(center, radius, Color(0.04, 0.055, 0.075, 0.88))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.42, 0.76, 0.56, 0.72), 2.0)
		draw_arc(center, radius * 0.60, 0.0, TAU, 36, Color(0.42, 0.76, 0.56, 0.16), 1.0)
		draw_line(center - Vector2(radius, 0), center + Vector2(radius, 0), Color(1, 1, 1, 0.07), 1.0)
		draw_line(center - Vector2(0, radius), center + Vector2(0, radius), Color(1, 1, 1, 0.07), 1.0)

		if not is_instance_valid(vehicle_ref):
			return

		var v_pos := vehicle_ref.global_position
		var v_yaw := vehicle_ref.global_rotation.y
		var scale_f := radius / scan_range

		if not is_instance_valid(road_node) and get_tree() != null and get_tree().current_scene != null:
			for ch in get_tree().current_scene.find_children("*", "Node", true, false):
				if ch.has_method("get_road_x"):
					road_node = ch
					break

		if is_instance_valid(road_node):
			var pts := PackedVector2Array()
			for i in range(-7, 8):
				var wz := v_pos.z + float(i) * 16.0
				var wx := float(road_node.call("get_road_x", wz))
				var rel := Vector2(wx - v_pos.x, wz - v_pos.z).rotated(v_yaw) * scale_f
				var pt := center + rel
				if pt.distance_to(center) <= radius - 2.0:
					pts.append(pt)
			if pts.size() >= 2:
				draw_polyline(pts, Color(0.92, 0.72, 0.34, 0.78), 4.5, true)

		if get_tree() != null:
			for grp in ["item", "car_part"]:
				for node in get_tree().get_nodes_in_group(grp):
					if node is Node3D and node.visible:
						var rel_i := Vector2((node as Node3D).global_position.x - v_pos.x, (node as Node3D).global_position.z - v_pos.z)
						if rel_i.length() <= scan_range:
							var dot_p := center + rel_i.rotated(v_yaw) * scale_f
							draw_circle(dot_p, 2.2, Color(0.32, 0.86, 1.0, 0.88))

		var north_dir := Vector2(0.0, -1.0).rotated(v_yaw)
		draw_circle(center + north_dir * (radius - 6.0), 4.0, Color(0.92, 0.24, 0.20, 0.95))

		var arrow := PackedVector2Array([
			center + Vector2(0.0, -7.0),
			center + Vector2(5.0, 5.0),
			center + Vector2(0.0, 2.0),
			center + Vector2(-5.0, 5.0)
		])
		draw_colored_polygon(arrow, Color(1.0, 0.68, 0.22))


# ==========================================
# INNER CLASS 2: EXACT 1:1 MULTI-TOUCH STEERING WHEEL + REAL VAN SPEED CASTER RETURN
# ==========================================
class InbuiltSteeringWheel extends Control:
	var steer_value: float = 0.0
	var current_speed_kmh: float = 0.0
	var is_dragging: bool = false
	var _touch_idx: int = -1
	var _prev_angle: float = 0.0
	var _wheel_angle_rad: float = 0.0
	const MAX_WHEEL_RAD: float = deg_to_rad(240.0) # Exact 1:1 match with steering_visual_max_deg

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _update_exact_steer_value() -> void:
		# Exact 1:1 Linear Mapping — na 1% zyada, na 1% kam!
		steer_value = clampf(-_wheel_angle_rad / MAX_WHEEL_RAD, -1.0, 1.0)

	func _gui_input(event: InputEvent) -> void:
		if not visible:
			return
		var center := size * 0.5

		if event is InputEventScreenTouch:
			var st := event as InputEventScreenTouch
			if st.pressed and not is_dragging:
				is_dragging = true
				_touch_idx = st.index
				_prev_angle = (st.position - center).angle()
				queue_redraw()
				accept_event()
			elif not st.pressed and st.index == _touch_idx:
				is_dragging = false
				_touch_idx = -1
				queue_redraw()
				accept_event()

		elif event is InputEventScreenDrag and is_dragging:
			var sd := event as InputEventScreenDrag
			if sd.index == _touch_idx:
				var cur_ang := (sd.position - center).angle()
				var diff := wrapf(cur_ang - _prev_angle, -PI, PI)
				_prev_angle = cur_ang
				_wheel_angle_rad = clampf(_wheel_angle_rad + diff, -MAX_WHEEL_RAD, MAX_WHEEL_RAD)
				_update_exact_steer_value()
				queue_redraw()
				accept_event()

		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					is_dragging = true
					_prev_angle = (mb.position - center).angle()
				else:
					is_dragging = false
				queue_redraw()
				accept_event()

		elif event is InputEventMouseMotion and is_dragging:
			var mm := event as InputEventMouseMotion
			var cur_ang := (mm.position - center).angle()
			var diff := wrapf(cur_ang - _prev_angle, -PI, PI)
			_prev_angle = cur_ang
			_wheel_angle_rad = clampf(_wheel_angle_rad + diff, -MAX_WHEEL_RAD, MAX_WHEEL_RAD)
			_update_exact_steer_value()
			queue_redraw()
			accept_event()

	func reset_wheel() -> void:
		is_dragging = false
		_touch_idx = -1
		_wheel_angle_rad = 0.0
		steer_value = 0.0
		queue_redraw()

	func _process(delta: float) -> void:
		if not visible:
			if absf(_wheel_angle_rad) > 0.001 or is_dragging:
				reset_wheel()
			return

		# Real Van Speed-Based Caster Self-Centering:
		# Khadi van (0-2 km/h) par steering wahin ruka rahega; speed badhne par real caster force se wapas seedha hoga!
		if not is_dragging and absf(_wheel_angle_rad) > 0.0005:
			if current_speed_kmh > 2.0:
				var speed_factor := clampf((current_speed_kmh - 2.0) / 70.0, 0.08, 1.0)
				var return_rate_rad := deg_to_rad(lerpf(45.0, 440.0, speed_factor))
				_wheel_angle_rad = move_toward(_wheel_angle_rad, 0.0, return_rate_rad * delta)
				_update_exact_steer_value()
				queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 10.0

		draw_arc(center + Vector2(0, 3), r, 0.0, TAU, 56, Color(0.0, 0.0, 0.0, 0.55), 18.0)
		draw_arc(center, r, 0.0, TAU, 56, Color(0.09, 0.10, 0.12, 0.94), 16.0)
		draw_arc(center, r - 4.0, 0.0, TAU, 56, Color(0.24, 0.26, 0.29, 0.85), 5.0)
		draw_arc(center, r + 6.5, 0.0, TAU, 56, Color(0.62, 0.66, 0.72, 0.35 if not is_dragging else 0.75), 1.5)

		for notch_deg in [-55.0, 55.0]:
			var nd := Vector2(0.0, -1.0).rotated(deg_to_rad(notch_deg) + _wheel_angle_rad)
			draw_line(center + nd * (r - 7.0), center + nd * (r + 7.0), Color(0.05, 0.06, 0.07, 0.95), 4.0)

		var top_dir := Vector2(0.0, -1.0).rotated(_wheel_angle_rad)
		draw_line(center + top_dir * (r - 7.0), center + top_dir * (r + 7.0), Color(0.86, 0.56, 0.18, 0.98), 5.5)

		for ang_deg in [180.0, 0.0, 90.0]:
			var spoke_dir := Vector2.RIGHT.rotated(deg_to_rad(ang_deg) + _wheel_angle_rad)
			draw_line(center + spoke_dir * 20.0, center + spoke_dir * (r - 6.0), Color(0.32, 0.35, 0.39, 0.96), 9.0)
			draw_line(center + spoke_dir * 20.0, center + spoke_dir * (r - 6.0), Color(0.65, 0.68, 0.72, 0.45), 2.5)

		draw_circle(center, 25.0, Color(0.07, 0.08, 0.10, 0.98))
		draw_arc(center, 25.0, 0.0, TAU, 28, Color(0.76, 0.62, 0.32, 0.72), 2.0)
		draw_arc(center, 15.0, 0.0, TAU, 20, Color(0.45, 0.48, 0.52, 0.40), 1.0)


# ==========================================
# INNER CLASS 3: TACTILE R - N - D GEARBOX SHIFTER
# ==========================================
class InbuiltGearbox extends Control:
	signal gear_changed(new_gear: int)
	var current_gear: int = 1
	var _knob_y_ratio: float = 1.0
	var _touch_idx: int = -1
	var _dragging: bool = false
	var _font: Font = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		_font = ThemeDB.fallback_font

	func set_gear(g: int, emit_sig: bool = true) -> void:
		current_gear = clampi(g, -1, 1)
		queue_redraw()
		if emit_sig:
			gear_changed.emit(current_gear)

	func _pick_gear_from_y(local_y: float) -> void:
		var h := maxf(size.y, 1.0)
		var norm := clampf(local_y / h, 0.0, 1.0)
		var target_g := 1
		if norm < 0.34:
			target_g = -1
		elif norm < 0.67:
			target_g = 0
		else:
			target_g = 1
		if target_g != current_gear:
			set_gear(target_g, true)

	func _gui_input(event: InputEvent) -> void:
		if not visible:
			return
		if event is InputEventScreenTouch:
			var st := event as InputEventScreenTouch
			if st.pressed and not _dragging:
				_dragging = true
				_touch_idx = st.index
				_pick_gear_from_y(st.position.y)
				accept_event()
			elif not st.pressed and st.index == _touch_idx:
				_dragging = false
				_touch_idx = -1
				accept_event()
		elif event is InputEventScreenDrag and _dragging:
			var sd := event as InputEventScreenDrag
			if sd.index == _touch_idx:
				_pick_gear_from_y(sd.position.y)
				accept_event()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_dragging = true
					_pick_gear_from_y(mb.position.y)
				else:
					_dragging = false
				accept_event()
		elif event is InputEventMouseMotion and _dragging:
			_pick_gear_from_y((event as InputEventMouseMotion).position.y)
			accept_event()

	func _process(delta: float) -> void:
		var target_ratio := 1.0
		if current_gear == -1: target_ratio = 0.0
		elif current_gear == 0: target_ratio = 0.5
		if absf(_knob_y_ratio - target_ratio) > 0.002:
			_knob_y_ratio = lerpf(_knob_y_ratio, target_ratio, clampf(delta * 18.0, 0.0, 1.0))
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y

		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.075, 0.90), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.60, 0.66, 0.45), false, 1.5)
		draw_line(Vector2(2, 1), Vector2(w - 2, 1), Color(1, 1, 1, 0.25), 1.5)

		var track_x := w * 0.68
		var top_y := 22.0
		var bot_y := h - 22.0
		draw_line(Vector2(track_x, top_y), Vector2(track_x, bot_y), Color(0.01, 0.015, 0.02, 0.98), 7.0)
		draw_line(Vector2(track_x, top_y), Vector2(track_x, bot_y), Color(0.35, 0.38, 0.42, 0.55), 1.5)

		var gears := [
			{ "g": -1, "txt": "R", "y": top_y, "col": Color(0.95, 0.30, 0.24) },
			{ "g": 0,  "txt": "N", "y": (top_y + bot_y) * 0.5, "col": Color(0.95, 0.82, 0.35) },
			{ "g": 1,  "txt": "D", "y": bot_y, "col": Color(0.30, 0.92, 0.48) }
		]

		for item in gears:
			var gy: float = item["y"]
			var active: bool = (current_gear == int(item["g"]))
			var col: Color = item["col"] if active else Color(0.55, 0.58, 0.62, 0.70)

			draw_line(Vector2(track_x - 8.0, gy), Vector2(track_x + 4.0, gy), Color(0.01, 0.015, 0.02, 0.98), 4.0)
			if active:
				draw_circle(Vector2(14.0, gy), 3.5, col)
			if _font != null:
				draw_string(_font, Vector2(22.0, gy + 5.0), str(item["txt"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)

		var knob_y := lerpf(top_y, bot_y, _knob_y_ratio)
		var knob_pos := Vector2(track_x, knob_y)
		draw_circle(knob_pos + Vector2(0, 2), 12.5, Color(0.0, 0.0, 0.0, 0.60))
		draw_circle(knob_pos, 12.0, Color(0.24, 0.27, 0.31, 0.98))
		draw_arc(knob_pos, 12.0, 0.0, TAU, 24, Color(0.82, 0.85, 0.90, 0.75), 1.5)
		draw_circle(knob_pos - Vector2(2, 2), 4.0, Color(0.75, 0.78, 0.82, 0.35))


var driver: CharacterBody3D = null
var is_occupied: bool = false
var is_tps: bool = false

# Part Slots
var all_slots: Array[PartSlot] = []
var wheel_slots: Dictionary = {}
var wheel_defaults: Dictionary = {}
var engine_slot: PartSlot = null
var battery_slot: PartSlot = null
var fuel_tank_slot: PartSlot = null
var steering_slot: PartSlot = null
var armor_slots: Array[PartSlot] = []
var _steering_base_basis: Basis = Basis.IDENTITY
var _last_engine_part: SimplePart = null

# BeamNG-Style Soft-Body Mesh Registry, Explosion State & Audio Players
var _softbody_meshes: Dictionary = {}
var _body_chassis_condition: float = 100.0
var _last_body_chassis_cond: float = 100.0
var is_exploded: bool = false
var _last_contact_world_pos: Vector3 = Vector3.ZERO
var _last_contact_normal: Vector3 = Vector3.ZERO
var _has_recent_contact: bool = false
var _crash_sfx_player: AudioStreamPlayer3D = null
var _start_sfx_player: AudioStreamPlayer3D = null
var _crash_wav: AudioStreamWAV = null
var _explosion_wav: AudioStreamWAV = null
var _default_start_wav: AudioStreamWAV = null

# Live Engine, Tyre & Overall Vehicle Condition Status
var engine_started: bool = false
var handbrake_engaged: bool = false
var active_gear: GearMode = GearMode.DRIVE
var active_power_mult: float = 1.0
var can_run_engine: bool = true
var has_battery_power: bool = true
var has_fuel_tank: bool = true
var has_steering_wheel: bool = true
var active_wheels: int = 0
var missing_wheels: int = 0
var flat_wheels: int = 0
var avg_tyre_condition: float = 100.0
var vehicle_condition: float = 100.0
var tyre_stability: float = 1.0
var cam_trauma: float = 0.0

var _tyre_pull_bias: float = 0.0
var _tyre_pitch_bias: float = 0.0
var _tyre_wobble_phase: float = 0.0
var _drift_sway_phase: float = 0.0
var _climb_stall_timer: float = 0.0
var _stall_warn_msg: String = ""
var _stall_warn_timer: float = 0.0

# Fuel, Water, Oil & Heat
var current_fuel: float = 100.0
var current_water: float = 100.0
var current_oil: float = 5.0

var fuel: float:
	get: return current_fuel
	set(v): current_fuel = clampf(v, 0.0, max_fuel)

var water: float:
	get: return current_water
	set(v):
		current_water = clampf(v, 0.0, max_water)
		if current_water > max_water * 0.25 and not is_engine_blown:
			is_overheated = false

var oil: float:
	get: return current_oil
	set(v): current_oil = clampf(v, 0.0, max_oil)

var engine_heat: float = 24.0
var is_overheated: bool = false
var is_engine_blown: bool = false
var total_distance_m: float = 0.0

# Lights state
var headlights_on: bool = false
var _is_braking: bool = false
var _headlights: Array[SpotLight3D] = []
var _headlight_mats: Array[StandardMaterial3D] = []
var _brakelight_mats: Array[StandardMaterial3D] = []
var _brake_omni: OmniLight3D = null

# Diggi Storage
var _diggi_holder: Node3D = null
var _diggi_area: Area3D = null
var _diggi_items: Array[Node3D] = []
var _diggi_ignore_until: Dictionary = {}

# Port-Grade HUD & In-Car Radar Mini-Map
static var _ui_tex_cache: Dictionary = {}
var _hud_layer: CanvasLayer = null
var _hud_root: Control = null
var _tl_panel: PanelContainer = null
var _tc_panel: PanelContainer = null
var _veh_minimap: VehicleRadarMiniMap = null

var _fps_lbl: Label = null
var _cond_bar: ProgressBar = null
var _cond_fill_style: StyleBoxFlat = null
var _cond_val_lbl: Label = null

var _fuel_bar: ProgressBar = null
var _fuel_fill_style: StyleBoxFlat = null
var _fuel_val_lbl: Label = null

var _oil_bar: ProgressBar = null
var _oil_fill_style: StyleBoxFlat = null
var _oil_val_lbl: Label = null

var _water_bar: ProgressBar = null
var _water_fill_style: StyleBoxFlat = null
var _water_val_lbl: Label = null

var _heat_bar: ProgressBar = null
var _heat_fill_style: StyleBoxFlat = null
var _heat_val_lbl: Label = null

var _speed_lbl: Label = null
var _gear_lbl: Label = null
var _dist_lbl: Label = null
var _warn_lbl: Label = null

# Top-Right Utility & Door Box
var _exit_btn: Button = null
var _cam_btn: Button = null
var _ctrl_switch_btn: Button = null
var _doors_toggle_btn: Button = null
var _doors_box_panel: PanelContainer = null
var _doors_box_vbox: VBoxContainer = null
var _detected_doors: Array[Dictionary] = []

var _light_btn: Button = null
var _light_btn_style_off: StyleBoxFlat = null
var _light_btn_style_on: StyleBoxFlat = null
var _engine_btn: Button = null
var _engine_btn_style_off: StyleBoxFlat = null
var _engine_btn_style_on: StyleBoxFlat = null

# Bottom Driving Controls
var _steer_btns_box: HBoxContainer = null
var _left_btn: Button = null
var _right_btn: Button = null
var _virtual_wheel: InbuiltSteeringWheel = null
var _tilt_panel: PanelContainer = null
var _tilt_bar: ProgressBar = null
var _tilt_accum: float = 0.0

var _gearbox: InbuiltGearbox = null
var _pedals_box: Control = null
var _gas_btn: Button = null
var _brk_btn: Button = null
var _handbrake_btn: Button = null
var _hb_style_off: StyleBoxFlat = null
var _hb_style_on: StyleBoxFlat = null

var _hud_timer: float = 0.0
var _prev_vel: Vector3 = Vector3.ZERO
var _prev_speed_ms: float = 0.0
var _grace_timer: float = 1.0
var _park_settle_timer: float = 1.8
var _crash_cd: float = 0.0

var _raw_throttle_input: float = 0.0
var _is_actually_throttling: bool = false
var _is_revving_neutral: bool = false
var _smooth_throttle: float = 0.0
var _smooth_force: float = 0.0

var _throttle_len: float = 0.0
var _throttle_saved_pos: float = 0.0
var _was_throttling: bool = false

var _fps_base_pos: Vector3 = Vector3.ZERO
var _fps_base_basis: Basis = Basis.IDENTITY
var _fps_base_fov: float = 75.0
var _tps_base_rot: Vector3 = Vector3.ZERO
var _tps_base_fov: float = 75.0
var _look_yaw: float = 0.0
var _look_pitch: float = 0.0
var _look_idle_timer: float = 0.0
var _look_touch_idx: int = -1
var _g_fwd: float = 0.0
var _g_side: float = 0.0
var _g_up: float = 0.0
var _shake_time: float = 0.0

var _btn_f: bool = false
var _btn_b: bool = false
var _btn_l: bool = false
var _btn_r: bool = false
var _btn_brake: bool = false
var _mobile_throttle: float = 0.0
var _mobile_brake: float = 0.0
var _mobile_steer: float = 0.0


func _ready() -> void:
	
	if Steering is Node3D:
		_steering_base_basis = (Steering as Node3D).basis

	contact_monitor = true
	max_contacts_reported = 6

	_auto_create_slots()
	_bind_loose_wheel_slots()
	add_to_group("vehicle")

	current_fuel = max_fuel
	current_water = max_water
	current_oil = max_oil
	engine_heat = ambient_temp

	if ui:
		ui.hide()

	if show_inbuilt_hud:
		_ensure_port_ui_assets()
		_build_inbuilt_hud()

	if enable_inbuilt_lights:
		_setup_inbuilt_lights()

	if enable_diggi:
		_setup_diggi()

	_setup_crash_and_start_audio()

	if fps_cam:
		_fps_base_pos = fps_cam.position
		_fps_base_basis = fps_cam.basis
		_fps_base_fov = fps_cam.fov
	if tps_arm:
		_tps_base_rot = tps_arm.rotation
	if tps_cam:
		_tps_base_fov = tps_cam.fov

	if throttle_sfx and throttle_sfx.stream:
		_throttle_len = throttle_sfx.stream.get_length()

	if auto_fix_physics:
		_apply_stable_physics()

	var any_traction := false
	for child in get_children():
		if child is VehicleWheel3D:
			var w := child as VehicleWheel3D
			if auto_fix_physics:
				w.suspension_stiffness = suspension_stiffness
				w.damping_compression = suspension_damping_comp
				w.damping_relaxation = suspension_damping_relax
				w.wheel_roll_influence = wheel_roll_influence
				w.suspension_travel = maxf(w.suspension_travel, 0.34)
				w.suspension_max_force = maxf(w.suspension_max_force, vehicle_mass * 38.0)
				if w.wheel_friction_slip < 1.5:
					w.wheel_friction_slip = 3.0

			if w.use_as_traction:
				any_traction = true

			wheel_defaults[w] = {
				"radius": w.wheel_radius,
				"rest": w.wheel_rest_length,
				"grip": w.wheel_friction_slip,
				"stiffness": w.suspension_stiffness,
				"traction": w.use_as_traction
			}
			for sub in w.get_children():
				if sub is PartSlot:
					wheel_slots[w] = sub
					break

	if not any_traction:
		for w: VehicleWheel3D in wheel_defaults.keys():
			w.use_as_traction = true
			wheel_defaults[w]["traction"] = true

	for node in find_children("*", "PartSlot", true, false):
		var slot := node as PartSlot
		all_slots.append(slot)
		slot.part_changed.connect(_refresh_parts)

		match slot.accepted_type:
			SimplePart.PartType.ENGINE:
				engine_slot = slot
				_last_engine_part = _get_slot_part(slot)
			SimplePart.PartType.BATTERY:
				battery_slot = slot
			SimplePart.PartType.FUEL_TANK:
				fuel_tank_slot = slot
			SimplePart.PartType.STEERING:
				steering_slot = slot
				_steering_base_basis = slot.basis
			SimplePart.PartType.BUMPER_F, SimplePart.PartType.BUMPER_R, SimplePart.PartType.FRONT_FASCIA, SimplePart.PartType.ARCH_FLARES:
				armor_slots.append(slot)

	if enable_softbody_smash:
		_register_softbody_meshes()

	if enable_part_spawn:
		_spawn_loose_parts_deferred()
	else:
		_refresh_parts()


func _apply_stable_physics() -> void:
	mass = vehicle_mass
	gravity_scale = vehicle_gravity_scale
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = center_of_mass_offset
	linear_damp = 0.04
	angular_damp = 0.72
	can_sleep = false


# ==========================================
# AUDIO SETUP (INSPECTOR START AUDIO + CRASH + EXPLOSION)
# ==========================================

func _make_wav(samples: PackedFloat32Array, rate: int = 22050) -> AudioStreamWAV:
	var buf := PackedByteArray()
	buf.resize(samples.size() * 2)
	for i in range(samples.size()):
		buf.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = buf
	return wav


func _setup_crash_and_start_audio() -> void:
	var rate := 22050
	var rng := RandomNumberGenerator.new()

	_start_sfx_player = AudioStreamPlayer3D.new()
	_start_sfx_player.name = "EngineIgnitionStartSFX"
	_start_sfx_player.max_distance = 40.0
	_start_sfx_player.volume_db = engine_start_volume_db
	add_child(_start_sfx_player)

	rng.seed = 3344
	var st_len := int(0.85 * rate)
	var st_s := PackedFloat32Array(); st_s.resize(st_len)
	var ph_st := 0.0
	for i in range(st_len):
		var t := float(i) / float(rate)
		if t < 0.52:
			var crank := 0.5 + 0.5 * sin(TAU * 13.0 * t)
			ph_st += (TAU * (185.0 + crank * 55.0)) / float(rate)
			st_s[i] = (sin(ph_st) * 0.45 + rng.randf_range(-0.25, 0.25)) * crank * 0.65
		else:
			var dt := t - 0.52
			var env := sin(minf(dt / 0.06, 1.0) * PI * 0.5) * exp(-dt * 4.5)
			ph_st += (TAU * lerpf(65.0, 145.0, clampf(dt * 4.0, 0.0, 1.0))) / float(rate)
			st_s[i] = (sin(ph_st) * 0.75 + sin(ph_st * 2.0) * 0.35 + rng.randf_range(-0.3, 0.3)) * env * 0.85
	_default_start_wav = _make_wav(st_s, rate)

	_crash_sfx_player = AudioStreamPlayer3D.new()
	_crash_sfx_player.name = "SoftBodyCrashSFX"
	_crash_sfx_player.max_distance = 65.0
	_crash_sfx_player.volume_db = 4.5
	add_child(_crash_sfx_player)

	rng.seed = 7711
	var cr_len := int(0.82 * rate)
	var cr_s := PackedFloat32Array(); cr_s.resize(cr_len)
	var p1 := 0.0
	var prev_n := 0.0
	for i in range(cr_len):
		var t := float(i) / float(rate)
		p1 += (TAU * lerpf(125.0, 28.0, clampf(t * 7.0, 0.0, 1.0))) / float(rate)
		var sub_boom := sin(p1) * exp(-t * 6.5) * 0.95
		var ring := (sin(TAU * 310.0 * t) * 0.4 + sin(TAU * 525.0 * t) * 0.3) * exp(-t * 11.0)
		prev_n = lerpf(prev_n, rng.randf_range(-1.0, 1.0), 0.52)
		var crunch := prev_n * exp(-t * 8.0) * 0.85
		cr_s[i] = (sub_boom + ring + crunch) * 0.92
	_crash_wav = _make_wav(cr_s, rate)

	rng.seed = 9988
	var ex_len := int(1.65 * rate)
	var ex_s := PackedFloat32Array(); ex_s.resize(ex_len)
	var p_ex := 0.0
	var prev_ex := 0.0
	for i in range(ex_len):
		var t := float(i) / float(rate)
		p_ex += (TAU * lerpf(95.0, 18.0, clampf(t * 3.5, 0.0, 1.0))) / float(rate)
		var blast := sin(p_ex) * exp(-t * 2.8) * 1.1
		prev_ex = lerpf(prev_ex, rng.randf_range(-1.0, 1.0), 0.38)
		var roar := prev_ex * exp(-t * 2.2) * 0.95
		ex_s[i] = (blast + roar) * 0.95
	_explosion_wav = _make_wav(ex_s, rate)


# ==========================================
# BEAMNG-STYLE SOFT-BODY CRASH + EXPLOSION + 100% REPAIR RESTORE
# ==========================================
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var c_count := state.get_contact_count()
	if c_count <= 0:
		return

	var best_imp := 0.0
	for i in range(c_count):
		var collider := state.get_contact_collider_object(i)
		# Terrain aur road ke normal contact ko crash contact mat maanein
		if collider is Node:
			var n := collider as Node
			if n.is_in_group("terrain") or n.is_in_group("road") or n.is_in_group("P"):
				continue
		var imp := state.get_contact_impulse(i).length()
		if imp > best_imp:
			best_imp = imp
			_last_contact_world_pos = state.get_contact_collider_position(i)
			_last_contact_normal = state.get_contact_local_normal(i)
			_has_recent_contact = true


func _guard_against_ground_sink() -> void:
	var wrm := get_node_or_null("/root/WorldRoadMath")
	if wrm == null or not wrm.has_method("get_terrain_height"):
		return
	var raw_h: float = wrm.get_terrain_height(global_position.x, global_position.z)
	var road_h: float = wrm.get_road_y(global_position.z) if wrm.has_method("get_road_y") else raw_h
	# Match exact clamped terrain height from LiveWorldGenerator
	var ground_y: float = clampf(raw_h, road_h - 3.2, road_h + 3.8)
	if global_position.y < ground_y - 0.55:
		global_position.y = ground_y + 0.45
		if linear_velocity.y < 0.0:
			linear_velocity.y = 0.0
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)


func _find_owner_simple_part(node: Node) -> SimplePart:
	var cur: Node = node
	var hops := 0
	while cur != null and cur != self and hops < 5:
		if cur is SimplePart:
			return cur as SimplePart
		cur = cur.get_parent()
		hops += 1
	return null


func _register_softbody_meshes() -> void:
	_softbody_meshes.clear()
	for mi_node in find_children("*", "MeshInstance3D", true, false):
		var mi := mi_node as MeshInstance3D
		if mi.mesh == null or mi.name == "AutoGhost":
			continue
		if mi.get_parent() != null and mi.get_parent().name == "AutoGhost":
			continue
		if mi.get_parent() is VehicleWheel3D:
			continue

		var m := mi.mesh
		var surf_count := m.get_surface_count()
		if surf_count <= 0:
			continue

		var surfaces_data: Array[Dictionary] = []
		var total_verts := 0
		for s_idx in range(surf_count):
			var arrays := m.surface_get_arrays(s_idx)
			if arrays.is_empty() or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var verts: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			if verts.size() < 3:
				continue
			total_verts += verts.size()
			surfaces_data.append({
				"arrays": arrays,
				"orig_verts": verts,
				"cur_verts": verts.duplicate(),
				"mat": m.surface_get_material(s_idx)
			})

		if total_verts < 3:
			continue

		var owner_p := _find_owner_simple_part(mi)
		_softbody_meshes[mi.get_instance_id()] = {
			"mi": mi,
			"orig_mesh": m,
			"surfaces": surfaces_data,
			"owner_part": owner_p,
			"last_cond": owner_p.condition if is_instance_valid(owner_p) else _body_chassis_condition
		}


func _deform_mesh_at_impact(world_hit_pos: Vector3, world_push_dir: Vector3, impact_strength: float) -> Array[SimplePart]:
	var hit_parts: Array[SimplePart] = []
	if not enable_softbody_smash or _softbody_meshes.is_empty():
		return hit_parts

	var scaled_impact := impact_strength * damage_factor
	var dent_depth := clampf((scaled_impact - crash_damage_threshold * 0.45) * smash_strength_mult, 0.05, smash_max_dent_depth)
	var rad_sq := smash_radius * smash_radius

	for id in _softbody_meshes.keys():
		var data: Dictionary = _softbody_meshes[id]
		var mi := data["mi"] as MeshInstance3D
		if not is_instance_valid(mi):
			continue

		var owner_p := data["owner_part"] as SimplePart
		if is_instance_valid(owner_p) and not owner_p.is_mounted:
			continue

		var inv_tf := mi.global_transform.affine_inverse()
		var local_hit := inv_tf * world_hit_pos
		var local_push := (inv_tf.basis * world_push_dir).normalized()
		if local_push.length_squared() < 0.01:
			local_push = Vector3.DOWN

		var modified := false
		var surfaces: Array = data["surfaces"]
		for s_data in surfaces:
			var cur_verts: PackedVector3Array = s_data["cur_verts"]
			var orig_verts: PackedVector3Array = s_data["orig_verts"]

			for i in range(cur_verts.size()):
				var v := cur_verts[i]
				var d_sq := v.distance_squared_to(local_hit)
				if d_sq < rad_sq:
					var norm_d := sqrt(d_sq) / smash_radius
					var falloff := pow(cos(norm_d * PI * 0.5), 2.0)
					var buckle := sin(v.x * 8.5 + v.z * 7.5) * cos(v.y * 8.5) * 0.24 * dent_depth * falloff
					var inward := (local_hit - v).normalized() * (dent_depth * 0.26 * falloff)

					var displaced := v + (local_push * dent_depth * falloff) + inward + (local_push * buckle)
					var offset_from_orig := displaced - orig_verts[i]
					if offset_from_orig.length() > smash_max_dent_depth:
						displaced = orig_verts[i] + offset_from_orig.normalized() * smash_max_dent_depth

					cur_verts[i] = displaced
					modified = true
			s_data["cur_verts"] = cur_verts

		if modified:
			_rebuild_deformed_mesh(data)
			if is_instance_valid(owner_p) and not hit_parts.has(owner_p):
				hit_parts.append(owner_p)

	return hit_parts


func _restore_softbody_for_part(target_part: SimplePart, restore_ratio: float, full_restore: bool = false) -> void:
	for id in _softbody_meshes.keys():
		var data: Dictionary = _softbody_meshes[id]
		var owner_p := data["owner_part"] as SimplePart
		if owner_p != target_part:
			continue

		var mi := data["mi"] as MeshInstance3D
		var surfaces: Array = data["surfaces"]

		if full_restore or restore_ratio >= 0.96:
			for s_data in surfaces:
				s_data["cur_verts"] = (s_data["orig_verts"] as PackedVector3Array).duplicate()
			if is_instance_valid(mi) and data.has("orig_mesh"):
				mi.mesh = data["orig_mesh"]
			continue

		var changed := false
		for s_data in surfaces:
			var cur_verts: PackedVector3Array = s_data["cur_verts"]
			var orig_verts: PackedVector3Array = s_data["orig_verts"]
			for i in range(cur_verts.size()):
				if cur_verts[i].distance_squared_to(orig_verts[i]) > 0.00001:
					cur_verts[i] = cur_verts[i].lerp(orig_verts[i], clampf(restore_ratio, 0.0, 1.0))
					changed = true
			s_data["cur_verts"] = cur_verts

		if changed:
			_rebuild_deformed_mesh(data)


func _rebuild_deformed_mesh(data: Dictionary) -> void:
	var mi := data["mi"] as MeshInstance3D
	if not is_instance_valid(mi):
		return

	var arr_mesh := ArrayMesh.new()
	var surfaces: Array = data["surfaces"]
	for s_data in surfaces:
		var arrays: Array = (s_data["arrays"] as Array).duplicate(true)
		arrays[Mesh.ARRAY_VERTEX] = s_data["cur_verts"]
		arr_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mat = s_data["mat"]
		if mat != null:
			arr_mesh.surface_set_material(arr_mesh.get_surface_count() - 1, mat)

	mi.mesh = arr_mesh


func _sync_softbody_with_part_conditions() -> void:
	if not enable_softbody_smash or _softbody_meshes.is_empty():
		return

	for id in _softbody_meshes.keys():
		var data: Dictionary = _softbody_meshes[id]
		var owner_p := data["owner_part"] as SimplePart
		var cur_cond := owner_p.condition if is_instance_valid(owner_p) else _body_chassis_condition
		var prev_cond := float(data.get("last_cond", cur_cond))

		if cur_cond > prev_cond + 0.05:
			var is_full := cur_cond >= 99.0
			var ratio := 1.0 if is_full else ((cur_cond - prev_cond) / maxf(100.0 - prev_cond, 0.01))
			_restore_softbody_for_part(owner_p, ratio, is_full)
			if is_full and owner_p == null:
				is_exploded = false
			_refresh_parts()

		data["last_cond"] = cur_cond


func _trigger_vehicle_explosion(blast_world_pos: Vector3) -> void:
	if is_exploded or not enable_vehicle_explosion:
		return
	is_exploded = true
	is_engine_blown = true
	engine_started = false
	can_run_engine = false
	active_power_mult = 0.0
	current_fuel = 0.0
	_body_chassis_condition = 0.0
	cam_trauma = 1.0
	_refresh_engine_button()

	if is_instance_valid(_crash_sfx_player) and _explosion_wav != null:
		_crash_sfx_player.stream = _explosion_wav
		_crash_sfx_player.global_position = blast_world_pos
		_crash_sfx_player.play()

	apply_central_impulse(Vector3(randf_range(-120, 120), vehicle_mass * 5.2, randf_range(-120, 120)))
	apply_torque_impulse(Vector3(randf_range(-80, 80), randf_range(-60, 60), randf_range(-80, 80)))

	_deform_mesh_at_impact(global_position + global_basis.z * 1.4, -global_basis.z, 35.0)
	_deform_mesh_at_impact(global_position - global_basis.z * 1.4, global_basis.z, 35.0)

	var world_root := get_parent() if get_parent() else get_tree().current_scene
	for slot in all_slots:
		var p := _get_slot_part(slot)
		if p != null and p.part_type != SimplePart.PartType.ENGINE:
			p.take_damage(85.0)
			if randf() < 0.65:
				var eject := (p.global_position - global_position).normalized() * 6.5 + Vector3(0, 5.5, 0)
				slot.detach(world_root, eject)

	_spawn_explosion_vfx(blast_world_pos)
	_show_temp_warning("VEHICLE EXPLODED!", 3.5)
	_refresh_parts()


func _spawn_explosion_vfx(world_pos: Vector3) -> void:
	var root := get_tree().current_scene
	if root == null:
		return

	var fireball := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.8
	sph.height = 1.6
	fireball.mesh = sph
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.55, 0.12, 0.95)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.42, 0.08)
	fmat.emission_energy_multiplier = 8.0
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fireball.material_override = fmat
	root.add_child(fireball)
	fireball.global_position = world_pos + Vector3(0, 0.6, 0)

	var tw := fireball.create_tween().set_parallel(true)
	tw.tween_property(fireball, "scale", Vector3(4.2, 4.2, 4.2), 0.42)
	tw.tween_property(fmat, "albedo_color:a", 0.0, 0.55)
	tw.chain().tween_callback(fireball.queue_free)

	_spawn_crash_sparks(world_pos, 28)


func _spawn_crash_sparks(world_pos: Vector3, count: int = 16) -> void:
	var root := get_tree().current_scene
	if root == null:
		return

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.72, 0.25)
	flash.light_energy = 6.5
	flash.omni_range = 8.5
	flash.shadow_enabled = false
	root.add_child(flash)
	flash.global_position = world_pos + Vector3(0, 0.25, 0)
	var ltw := flash.create_tween()
	ltw.tween_property(flash, "light_energy", 0.0, 0.24)
	ltw.tween_callback(flash.queue_free)

	for i in range(count):
		var sp := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.07, 0.07, 0.30)
		sp.mesh = bm

		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.92, 0.45)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.68, 0.14)
		mat.emission_energy_multiplier = 6.5
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sp.material_override = mat
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(sp)

		var start_p := world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(-0.1, 0.45), randf_range(-0.35, 0.35))
		sp.global_position = start_p
		var fly_dir := Vector3(randf_range(-3.6, 3.6), randf_range(1.4, 4.6), randf_range(-3.6, 3.6))
		var end_p := start_p + fly_dir * 0.60
		sp.look_at(end_p, Vector3.UP)

		var tw := sp.create_tween().set_parallel(true)
		tw.tween_property(sp, "global_position", end_p, 0.38)
		tw.tween_property(sp, "scale", Vector3(0.1, 0.1, 0.1), 0.38)
		tw.chain().tween_callback(sp.queue_free)


# ==========================================
# ENGINE ON / OFF, HANDBRAKE & GEARBOX CONTROL
# ==========================================

func _can_engine_hardware_run() -> bool:
	return can_run_engine and has_battery_power and has_fuel_tank and current_fuel > 0.01 and not is_overheated and not is_engine_blown


func _is_engine_operational() -> bool:
	return engine_started and _can_engine_hardware_run()


func toggle_engine() -> void:
	if not is_occupied:
		return

	if engine_started:
		engine_started = false
		_climb_stall_timer = 0.0
		_stall_warn_timer = 0.0
		_refresh_engine_button()
		return

	if _can_engine_hardware_run():
		engine_started = true
		_climb_stall_timer = 0.0
		_stall_warn_timer = 0.0
		cam_trauma = minf(1.0, cam_trauma + 0.16)

		if is_instance_valid(_start_sfx_player):
			_start_sfx_player.stream = engine_start_sfx if engine_start_sfx != null else _default_start_wav
			_start_sfx_player.volume_db = engine_start_volume_db
			_start_sfx_player.play()
	else:
		engine_started = false
		cam_trauma = minf(1.0, cam_trauma + 0.08)
		if is_exploded:
			_show_temp_warning("CAR EXPLODED! REPAIR ALL", 2.4)
		elif is_engine_blown:
			_show_temp_warning("ENGINE BLOWN! REPLACE", 2.0)
		elif not can_run_engine:
			_show_temp_warning("NO ENGINE!", 2.0)
		elif current_fuel <= 0.05:
			_show_temp_warning("OUT OF FUEL!", 2.0)
		elif is_overheated:
			_show_temp_warning("OVERHEATED! ADD WATER", 2.0)
		elif not has_battery_power:
			_show_temp_warning("NO BATTERY!", 2.0)
		elif not has_fuel_tank:
			_show_temp_warning("NO FUEL TANK!", 2.0)

	_refresh_engine_button()


func toggle_handbrake() -> void:
	handbrake_engaged = not handbrake_engaged
	if not handbrake_engaged:
		_unpark_van()
	_refresh_handbrake_button()


func _refresh_handbrake_button() -> void:
	if not is_instance_valid(_handbrake_btn):
		return
	_handbrake_btn.text = "P-BRAKE\nON" if handbrake_engaged else "P-BRAKE\nOFF"
	var st := _hb_style_on if handbrake_engaged else _hb_style_off
	_handbrake_btn.add_theme_stylebox_override("normal", st)
	_handbrake_btn.add_theme_stylebox_override("hover", st)
	_handbrake_btn.add_theme_stylebox_override("pressed", st)
	_handbrake_btn.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34) if handbrake_engaged else Color(0.84, 0.86, 0.90))


func _on_gear_changed(new_gear: int) -> void:
	active_gear = new_gear as GearMode
	_hud_timer = 0.0


func _stall_engine(reason: String) -> void:
	engine_started = false
	_climb_stall_timer = 0.0
	_smooth_throttle = 0.0
	_smooth_force = 0.0
	engine_force = 0.0
	cam_trauma = minf(1.0, cam_trauma + 0.38)
	_show_temp_warning(reason, 2.6)
	_refresh_engine_button()


func _show_temp_warning(msg: String, duration: float) -> void:
	_stall_warn_msg = msg
	_stall_warn_timer = duration
	_hud_timer = 0.0


func _refresh_engine_button() -> void:
	if not is_instance_valid(_engine_btn):
		return
	var is_on := engine_started and _can_engine_hardware_run()
	_engine_btn.text = "ENG: ON" if is_on else "ENG: OFF"
	var st := _engine_btn_style_on if is_on else _engine_btn_style_off
	_engine_btn.add_theme_stylebox_override("normal", st)
	_engine_btn.add_theme_stylebox_override("hover", st)
	_engine_btn.add_theme_stylebox_override("pressed", st)
	_engine_btn.add_theme_color_override("font_color", Color(0.62, 0.92, 0.66) if is_on else Color(0.92, 0.52, 0.48))


# ==========================================
# INBUILT FRONT HEADLIGHTS & BRAKE LIGHTS
# ==========================================

func _setup_inbuilt_lights() -> void:
	var z_sign := (-1.0 if invert_throttle else 1.0) * (-1.0 if flip_lights_z else 1.0)
	var light_root := Node3D.new()
	light_root.name = "InbuiltLights"
	add_child(light_root)

	for side in [-1.0, 1.0]:
		var pos := Vector3(headlight_local_offset.x * side, headlight_local_offset.y, headlight_local_offset.z * z_sign)
		var spot := SpotLight3D.new()
		spot.position = pos
		spot.light_color = Color(1.0, 0.94, 0.80)
		spot.light_energy = headlight_energy
		spot.spot_range = headlight_range
		spot.spot_angle = 42.0
		spot.spot_attenuation = 1.25
		spot.shadow_enabled = false
		spot.visible = false
		spot.rotation_degrees = Vector3(-9.0, 180.0 if z_sign > 0.0 else 0.0, 0.0)
		light_root.add_child(spot)
		_headlights.append(spot)

		var bulb := MeshInstance3D.new()
		var b_mesh := BoxMesh.new()
		b_mesh.size = Vector3(0.22, 0.12, 0.04)
		var b_mat := StandardMaterial3D.new()
		b_mat.albedo_color = Color(0.85, 0.85, 0.82)
		b_mat.emission_enabled = true
		b_mat.emission = Color(1.0, 0.94, 0.78)
		b_mat.emission_energy_multiplier = 0.0
		bulb.mesh = b_mesh
		bulb.material_override = b_mat
		bulb.position = pos
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		light_root.add_child(bulb)
		_headlight_mats.append(b_mat)

	for side in [-1.0, 1.0]:
		var bpos := Vector3(brakelight_local_offset.x * side, brakelight_local_offset.y, brakelight_local_offset.z * z_sign)
		var lens := MeshInstance3D.new()
		var l_mesh := BoxMesh.new()
		l_mesh.size = Vector3(0.24, 0.14, 0.04)
		var l_mat := StandardMaterial3D.new()
		l_mat.albedo_color = Color(0.45, 0.05, 0.04)
		l_mat.emission_enabled = true
		l_mat.emission = Color(1.0, 0.08, 0.04)
		l_mat.emission_energy_multiplier = 0.0
		lens.mesh = l_mesh
		lens.material_override = l_mat
		lens.position = bpos
		lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		light_root.add_child(lens)
		_brakelight_mats.append(l_mat)

	_brake_omni = OmniLight3D.new()
	_brake_omni.position = Vector3(0.0, brakelight_local_offset.y, (brakelight_local_offset.z - 0.25) * z_sign)
	_brake_omni.light_color = Color(1.0, 0.12, 0.06)
	_brake_omni.omni_range = 4.2
	_brake_omni.light_energy = 0.0
	_brake_omni.shadow_enabled = false
	_brake_omni.visible = false
	light_root.add_child(_brake_omni)


func toggle_headlights() -> void:
	headlights_on = not headlights_on
	_update_lights()
	_refresh_light_button()


func _update_lights() -> void:
	if not enable_inbuilt_lights:
		return

	var front_active := headlights_on and has_battery_power and not is_exploded
	for sp in _headlights:
		if is_instance_valid(sp):
			sp.visible = front_active
	for bm in _headlight_mats:
		bm.emission_energy_multiplier = 3.5 if front_active else 0.0

	var brake_active := (_is_braking or handbrake_engaged) and is_occupied and has_battery_power and not is_exploded
	var tail_glow := 5.5 if brake_active else (1.1 if front_active else 0.0)
	for lm in _brakelight_mats:
		lm.emission_energy_multiplier = tail_glow

	if is_instance_valid(_brake_omni):
		_brake_omni.visible = brake_active or front_active
		_brake_omni.light_energy = 2.6 if brake_active else (0.45 if front_active else 0.0)


func _refresh_light_button() -> void:
	if not is_instance_valid(_light_btn):
		return
	var st := _light_btn_style_on if headlights_on else _light_btn_style_off
	_light_btn.add_theme_stylebox_override("normal", st)
	_light_btn.add_theme_stylebox_override("hover", st)
	_light_btn.add_theme_stylebox_override("pressed", st)


# ==========================================
# INSPECTOR-CONTROLLED DOOR / BONNET / DIGGI BOX
# ==========================================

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


func _format_door_label(target: Node3D, hinge: Marker3D) -> String:
	var raw := (target.name + " " + hinge.name).to_lower()
	if raw.contains("bonnet") or raw.contains("hood") or raw.contains("boonet"):
		return "BONNET"
	if raw.contains("diggi") or raw.contains("trunk") or raw.contains("boot") or raw.contains("hatch"):
		return "DIGGI"

	var lp := to_local(target.global_position)
	var side_str := "LEFT" if lp.x < -0.15 else ("RIGHT" if lp.x > 0.15 else "")
	var fb_str := "FRONT" if lp.z > 0.25 else ("REAR" if lp.z < -0.55 else "")
	if side_str != "" and fb_str != "":
		return "%s %s DOOR" % [fb_str, side_str]
	elif side_str != "":
		return "%s DOOR" % side_str
	return target.name.replace("_", " ").to_upper()


func _detect_door_kind(target: Node3D, hinge: Marker3D) -> String:
	var check := (hinge.name + " " + target.name).to_lower()
	if check.contains("bonnet") or check.contains("hood") or check.contains("boonet"):
		return "bonnet"
	if check.contains("diggi") or check.contains("trunk") or check.contains("boot") or check.contains("hatch"):
		return "diggi"
	return "door"


func _is_door_allowed_by_inspector(target: Node3D, kind: String) -> bool:
	match door_open_filter:
		DoorOpenFilter.LOCKED_NONE:
			return false
		DoorOpenFilter.ONLY_DOORS, DoorOpenFilter.NO_BONNET_OR_DIGGI:
			return kind == "door"
		DoorOpenFilter.FRONT_DOORS_ONLY:
			if kind != "door":
				return false
			var lp := to_local(target.global_position)
			return lp.z >= -0.35
		_:
			return true


func _rebuild_doors_box() -> void:
	_detected_doors.clear()
	if not is_instance_valid(_doors_box_vbox):
		return

	for ch in _doors_box_vbox.get_children():
		ch.queue_free()

	for child in find_children("*", "Node3D", true, false):
		var n3d := child as Node3D
		if n3d == self or n3d is PartSlot or n3d is VehicleWheel3D:
			continue
		if n3d is SimplePart and not (n3d as SimplePart).is_mounted:
			continue

		var hinge := _find_direct_hinge_marker(n3d)
		if hinge != null:
			var kind := _detect_door_kind(n3d, hinge)
			if not _is_door_allowed_by_inspector(n3d, kind):
				continue

			var label_txt := _format_door_label(n3d, hinge)
			var btn := _make_port_btn("OPEN " + label_txt, Color(0.09, 0.10, 0.12, 0.90), Color(0.55, 0.58, 0.62, 0.40), 11, false)
			btn.custom_minimum_size = Vector2(148, 32)
			btn.pressed.connect(func():
				_toggle_vehicle_hinge_door(n3d, hinge, kind)
				_refresh_doors_box_buttons()
			)

			_detected_doors.append({
				"node": n3d,
				"hinge": hinge,
				"kind": kind,
				"label": label_txt,
				"btn": btn
			})
			_doors_box_vbox.add_child(btn)

	if _detected_doors.is_empty():
		var none_lbl := _make_sleek_label("No Doors Enabled", 11, Color(0.65, 0.68, 0.72), HORIZONTAL_ALIGNMENT_CENTER)
		_doors_box_vbox.add_child(none_lbl)

	if is_instance_valid(_doors_toggle_btn):
		_doors_toggle_btn.text = "DOORS (%d)" % _detected_doors.size()

	_refresh_doors_box_buttons()


func _refresh_doors_box_buttons() -> void:
	for entry in _detected_doors:
		var n3d := entry["node"] as Node3D
		var btn := entry["btn"] as Button
		var lbl := str(entry["label"])
		if not is_instance_valid(n3d) or not is_instance_valid(btn):
			continue
		var is_open := n3d.has_meta("_hinge_is_open") and bool(n3d.get_meta("_hinge_is_open"))
		btn.text = ("CLOSE " if is_open else "OPEN ") + lbl
		btn.add_theme_stylebox_override("normal", _ui_tex_cache["btn_green"] if is_open else _ui_tex_cache["btn_dark"])


func _toggle_vehicle_hinge_door(target: Node3D, hinge: Marker3D, kind: String) -> void:
	if not is_instance_valid(target) or not is_instance_valid(hinge):
		return
	if not _is_door_allowed_by_inspector(target, kind):
		return
	var parent_3d := target.get_parent() as Node3D
	if parent_3d == null:
		return

	var was_open := target.has_meta("_hinge_is_open") and bool(target.get_meta("_hinge_is_open"))
	var cur_ang: float = float(target.get_meta("_hinge_cur_angle")) if target.has_meta("_hinge_cur_angle") else 0.0

	if not target.has_meta("_hinge_base_tf") or (not was_open and absf(cur_ang) < 0.005):
		var base_tf: Transform3D = target.transform
		var pivot_in_parent: Vector3 = base_tf * hinge.position

		var axis_world := global_basis.x.normalized() if (kind == "bonnet" or kind == "diggi") else global_basis.y.normalized()
		var parent_inv_basis := parent_3d.global_basis.orthonormalized().inverse()
		var axis_in_parent := (parent_inv_basis * axis_world).normalized()
		if axis_in_parent.length_squared() < 0.01:
			axis_in_parent = Vector3.RIGHT if (kind == "bonnet" or kind == "diggi") else Vector3.UP

		var base_deg := 55.0 if kind == "bonnet" else (65.0 if kind == "diggi" else 65.0)
		var open_sign := 1.0
		var h_world := hinge.global_position
		var c_world := target.to_global(_get_part_bounds(target)["center"])
		var v_world := c_world - h_world
		if v_world.length_squared() > 0.0004:
			var test_rad := deg_to_rad(28.0)
			var p_plus := to_local(h_world + v_world.rotated(axis_world, test_rad))
			var p_minus := to_local(h_world + v_world.rotated(axis_world, -test_rad))
			if kind == "bonnet" or kind == "diggi":
				open_sign = 1.0 if p_plus.y >= p_minus.y else -1.0
			else:
				open_sign = 1.0 if Vector2(p_plus.x, p_plus.z).length() >= Vector2(p_minus.x, p_minus.z).length() else -1.0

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
		var rot_b := Basis(stored_axis, ang)
		var new_origin := stored_pivot + (rot_b * (stored_base.origin - stored_pivot))
		target.transform = Transform3D(rot_b * stored_base.basis, new_origin)
		target.set_meta("_hinge_cur_angle", ang)
		if target is RigidBody3D:
			PhysicsServer3D.body_set_state((target as RigidBody3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target.global_transform)
	, cur_ang, target_ang, 0.32)
	target.set_meta("_hinge_tween", tw)


# ==========================================
# PORT-GRADE SHADER, IN-CAR MINI-MAP & SCULPTED HUD
# ==========================================

func _ensure_port_ui_assets() -> void:
	if not _ui_tex_cache.is_empty():
		return

	var pw := 64
	var ph := 64
	var p_img := Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	for y in range(ph):
		for x in range(pw):
			var diag := (x + y) % 12
			var groove := 0.72 if (diag < 4) else 1.0
			p_img.set_pixel(x, y, Color(groove, groove, groove, 1.0))
	p_img.generate_mipmaps()
	_ui_tex_cache["pedal_tread"] = ImageTexture.create_from_image(p_img)

	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform sampler2D tread_tex : repeat_enable, filter_linear;
uniform float tread_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sheen_strength : hint_range(0.0, 1.0) = 0.22;

void fragment() {
	vec4 base = COLOR;
	float grad = mix(1.16, 0.82, UV.y);
	float top_rim = smoothstep(0.10, 0.0, UV.y) * sheen_strength;
	float tread = mix(1.0, texture(tread_tex, UV * vec2(2.0, 3.0)).r, tread_strength);
	vec3 final_rgb = base.rgb * grad * tread + vec3(top_rim);
	COLOR = vec4(final_rgb, base.a);
}
"""
	var mat_metal := ShaderMaterial.new()
	mat_metal.shader = sh
	mat_metal.set_shader_parameter("tread_tex", _ui_tex_cache["pedal_tread"])
	mat_metal.set_shader_parameter("tread_strength", 0.0)
	mat_metal.set_shader_parameter("sheen_strength", 0.18)
	_ui_tex_cache["shader_metal"] = mat_metal

	var mat_pedal := ShaderMaterial.new()
	mat_pedal.shader = sh
	mat_pedal.set_shader_parameter("tread_tex", _ui_tex_cache["pedal_tread"])
	mat_pedal.set_shader_parameter("tread_strength", 0.55)
	mat_pedal.set_shader_parameter("sheen_strength", 0.24)
	_ui_tex_cache["shader_pedal"] = mat_pedal

	_ui_tex_cache["panel"] = _make_sculpted_style(Color(0.055, 0.06, 0.072, 0.84), Color(0.55, 0.60, 0.66, 0.28), 7, 1, 2)
	_ui_tex_cache["btn_dark"] = _make_sculpted_style(Color(0.085, 0.095, 0.115, 0.90), Color(0.58, 0.62, 0.68, 0.42), 8, 2, 3)
	_ui_tex_cache["btn_green"] = _make_sculpted_style(Color(0.09, 0.20, 0.13, 0.92), Color(0.35, 0.72, 0.45, 0.75), 8, 2, 3)
	_ui_tex_cache["btn_red"] = _make_sculpted_style(Color(0.24, 0.09, 0.09, 0.92), Color(0.76, 0.30, 0.28, 0.75), 8, 2, 3)
	_ui_tex_cache["btn_amber"] = _make_sculpted_style(Color(0.26, 0.16, 0.08, 0.92), Color(0.84, 0.56, 0.24, 0.80), 8, 2, 3)


func _make_sculpted_style(bg: Color, border: Color, radius: int = 8, top_bw: int = 2, bot_bw: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = top_bw
	sb.border_width_bottom = bot_bw
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _make_port_btn(txt: String, bg: Color, border: Color, font_sz: int = 12, is_pedal: bool = false) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.material = _ui_tex_cache["shader_pedal"] if is_pedal else _ui_tex_cache["shader_metal"]
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color(0.92, 0.93, 0.95))

	var st_n := _make_sculpted_style(bg, border, 9 if is_pedal else 7, 2, 4 if is_pedal else 2)
	var st_p := _make_sculpted_style(bg.lightened(0.14), border.lightened(0.22), 9 if is_pedal else 7, 3, 1)

	b.add_theme_stylebox_override("normal", st_n)
	b.add_theme_stylebox_override("hover", st_n)
	b.add_theme_stylebox_override("pressed", st_p)
	return b


func _make_sleek_bar(fill_color: Color, max_val: float) -> Dictionary:
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = max_val
	bar.custom_minimum_size = Vector2(124.0, 5.0)

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.09, 0.11, 0.92)
	bg.set_corner_radius_all(2)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(2)

	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return { "bar": bar, "fill": fill }


func _make_sleek_label(txt: String, font_sz: int, col: Color = Color(0.92, 0.93, 0.95), align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = txt
	lbl.horizontal_alignment = align
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	lbl.add_theme_constant_override("outline_size", 2)
	return lbl


func _make_stat_row(parent: VBoxContainer, title: String, init_val: String, bar_col: Color, max_val: float) -> Dictionary:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)

	var title_lbl := _make_sleek_label(title, 10, Color(0.70, 0.73, 0.77))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title_lbl)

	var val_lbl := _make_sleek_label(init_val, 10, Color(0.93, 0.94, 0.96), HORIZONTAL_ALIGNMENT_RIGHT)
	row.add_child(val_lbl)

	var b_res := _make_sleek_bar(bar_col, max_val)
	parent.add_child(b_res["bar"])
	return { "val_lbl": val_lbl, "bar": b_res["bar"], "fill": b_res["fill"] }


func _build_inbuilt_hud() -> void:
	_hud_root = Control.new()
	_hud_root.name = "InbuiltVehicleHUD"
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.visible = false

	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "InbuiltVehicleHUDLayer"
	_hud_layer.layer = 12
	add_child(_hud_layer)
	_hud_layer.add_child(_hud_root)

	# --- 1. TOP-LEFT: DASHBOARD PANEL + LIVE RADAR MINI-MAP ---
	var tl_hbox := HBoxContainer.new()
	tl_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl_hbox.anchor_left = 0.0
	tl_hbox.anchor_top = 0.0
	tl_hbox.offset_left = 14.0
	tl_hbox.offset_top = 12.0
	tl_hbox.add_theme_constant_override("separation", 8)
	_hud_root.add_child(tl_hbox)

	_tl_panel = PanelContainer.new()
	_tl_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tl_panel.add_theme_stylebox_override("panel", _ui_tex_cache["panel"])
	tl_hbox.add_child(_tl_panel)

	var tl_vbox := VBoxContainer.new()
	tl_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl_vbox.add_theme_constant_override("separation", 3)
	_tl_panel.add_child(tl_vbox)

	var hdr_row := HBoxContainer.new()
	hdr_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl_vbox.add_child(hdr_row)

	var veh_title := _make_sleek_label("DASHBOARD", 10, Color(0.84, 0.70, 0.40))
	veh_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(veh_title)

	_fps_lbl = _make_sleek_label("60 FPS", 10, Color(0.50, 0.86, 0.56), HORIZONTAL_ALIGNMENT_RIGHT)
	hdr_row.add_child(_fps_lbl)

	var c_row := _make_stat_row(tl_vbox, "COND", "100%", Color(0.36, 0.74, 0.48), 100.0)
	_cond_val_lbl = c_row["val_lbl"]
	_cond_bar = c_row["bar"]
	_cond_fill_style = c_row["fill"]

	var f_row := _make_stat_row(tl_vbox, "FUEL", "100%", Color(0.82, 0.62, 0.24), max_fuel)
	_fuel_val_lbl = f_row["val_lbl"]
	_fuel_bar = f_row["bar"]
	_fuel_fill_style = f_row["fill"]
	_fuel_bar.value = current_fuel

	var o_row := _make_stat_row(tl_vbox, "OIL", "100%", Color(0.76, 0.50, 0.22), max_oil)
	_oil_val_lbl = o_row["val_lbl"]
	_oil_bar = o_row["bar"]
	_oil_fill_style = o_row["fill"]
	_oil_bar.value = current_oil

	var w_row := _make_stat_row(tl_vbox, "WATER", "100%", Color(0.28, 0.60, 0.82), max_water)
	_water_val_lbl = w_row["val_lbl"]
	_water_bar = w_row["bar"]
	_water_fill_style = w_row["fill"]
	_water_bar.value = current_water

	var h_row := _make_stat_row(tl_vbox, "HEAT", "24°C", Color(0.36, 0.72, 0.48), max_engine_heat)
	_heat_val_lbl = h_row["val_lbl"]
	_heat_bar = h_row["bar"]
	_heat_fill_style = h_row["fill"]
	_heat_bar.value = engine_heat

	_veh_minimap = VehicleRadarMiniMap.new()
	_veh_minimap.name = "VehicleRadarMiniMap"
	_veh_minimap.vehicle_ref = self
	_veh_minimap.custom_minimum_size = Vector2(96, 96)
	_veh_minimap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tl_hbox.add_child(_veh_minimap)

	# --- 2. TOP-CENTER: DIGITAL SPEEDOMETER + GEAR + DISTANCE ---
	_tc_panel = PanelContainer.new()
	_tc_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tc_panel.anchor_left = 0.5
	_tc_panel.anchor_right = 0.5
	_tc_panel.anchor_top = 0.0
	_tc_panel.offset_left = -94.0
	_tc_panel.offset_right = 94.0
	_tc_panel.offset_top = 12.0
	_tc_panel.add_theme_stylebox_override("panel", _ui_tex_cache["panel"])
	_hud_root.add_child(_tc_panel)

	var tc_vbox := VBoxContainer.new()
	tc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tc_vbox.add_theme_constant_override("separation", 1)
	_tc_panel.add_child(tc_vbox)

	var spd_row := HBoxContainer.new()
	spd_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spd_row.alignment = BoxContainer.ALIGNMENT_CENTER
	spd_row.add_theme_constant_override("separation", 8)
	tc_vbox.add_child(spd_row)

	_gear_lbl = _make_sleek_label("[D]", 16, Color(0.32, 0.90, 0.48), HORIZONTAL_ALIGNMENT_CENTER)
	spd_row.add_child(_gear_lbl)

	_speed_lbl = _make_sleek_label("0 KM/H", 20, Color(0.94, 0.95, 0.97), HORIZONTAL_ALIGNMENT_CENTER)
	spd_row.add_child(_speed_lbl)

	_dist_lbl = _make_sleek_label("0 m", 11, Color(0.70, 0.74, 0.78), HORIZONTAL_ALIGNMENT_CENTER)
	tc_vbox.add_child(_dist_lbl)

	_warn_lbl = _make_sleek_label("", 11, Color(0.92, 0.34, 0.28), HORIZONTAL_ALIGNMENT_CENTER)
	_warn_lbl.visible = false
	tc_vbox.add_child(_warn_lbl)

	# --- 3. TOP-RIGHT UTILITY STACK ---
	var tr_vbox := VBoxContainer.new()
	tr_vbox.name = "TopRightUtilityStack"
	tr_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr_vbox.anchor_left = 1.0
	tr_vbox.anchor_right = 1.0
	tr_vbox.anchor_top = 0.0
	tr_vbox.offset_left = -188.0
	tr_vbox.offset_right = -14.0
	tr_vbox.offset_top = 12.0
	tr_vbox.add_theme_constant_override("separation", 6)
	_hud_root.add_child(tr_vbox)

	var row1 := HBoxContainer.new()
	row1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row1.add_theme_constant_override("separation", 6)
	tr_vbox.add_child(row1)

	_exit_btn = _make_port_btn("EXIT", Color(0.26, 0.09, 0.09, 0.90), Color(0.75, 0.30, 0.28, 0.70), 11, false)
	_exit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exit_btn.custom_minimum_size = Vector2(0, 34)
	_exit_btn.pressed.connect(exit_vehicle)
	row1.add_child(_exit_btn)

	_cam_btn = _make_port_btn("CAM: FPS", Color(0.09, 0.12, 0.16, 0.90), Color(0.45, 0.56, 0.68, 0.55), 11, false)
	_cam_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_btn.custom_minimum_size = Vector2(0, 34)
	_cam_btn.pressed.connect(toggle_camera)
	row1.add_child(_cam_btn)

	var row2 := HBoxContainer.new()
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_theme_constant_override("separation", 6)
	tr_vbox.add_child(row2)

	_ctrl_switch_btn = _make_port_btn("CTRL: WHEEL", Color(0.09, 0.10, 0.13, 0.90), Color(0.58, 0.62, 0.68, 0.45), 10, false)
	_ctrl_switch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ctrl_switch_btn.custom_minimum_size = Vector2(0, 34)
	_ctrl_switch_btn.pressed.connect(cycle_steer_control_mode)
	row2.add_child(_ctrl_switch_btn)

	_doors_toggle_btn = _make_port_btn("DOORS (0)", Color(0.09, 0.10, 0.13, 0.90), Color(0.58, 0.62, 0.68, 0.45), 10, false)
	_doors_toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_doors_toggle_btn.custom_minimum_size = Vector2(0, 34)
	_doors_toggle_btn.pressed.connect(func():
		if is_instance_valid(_doors_box_panel):
			_doors_box_panel.visible = not _doors_box_panel.visible
			if _doors_box_panel.visible:
				_rebuild_doors_box()
	)
	row2.add_child(_doors_toggle_btn)

	var row3 := HBoxContainer.new()
	row3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row3.add_theme_constant_override("separation", 6)
	tr_vbox.add_child(row3)

	if enable_inbuilt_lights:
		_light_btn = _make_port_btn("LIGHT", Color(0.09, 0.10, 0.12, 0.90), Color(0.58, 0.62, 0.68, 0.45), 11, false)
		_light_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_light_btn.custom_minimum_size = Vector2(0, 34)
		_light_btn_style_off = _ui_tex_cache["btn_dark"]
		_light_btn_style_on = _ui_tex_cache["btn_amber"]
		_light_btn.pressed.connect(toggle_headlights)
		row3.add_child(_light_btn)
		_refresh_light_button()

	_engine_btn = _make_port_btn("ENG: OFF", Color(0.24, 0.09, 0.09, 0.90), Color(0.75, 0.30, 0.28, 0.70), 11, false)
	_engine_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_engine_btn.custom_minimum_size = Vector2(0, 34)
	_engine_btn_style_off = _ui_tex_cache["btn_red"]
	_engine_btn_style_on = _ui_tex_cache["btn_green"]
	_engine_btn.pressed.connect(toggle_engine)
	row3.add_child(_engine_btn)
	_refresh_engine_button()

	_doors_box_panel = PanelContainer.new()
	_doors_box_panel.name = "VehicleDoorsControlBox"
	_doors_box_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doors_box_panel.add_theme_stylebox_override("panel", _ui_tex_cache["panel"])
	_doors_box_panel.visible = false
	tr_vbox.add_child(_doors_box_panel)

	_doors_box_vbox = VBoxContainer.new()
	_doors_box_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doors_box_vbox.add_theme_constant_override("separation", 5)
	_doors_box_panel.add_child(_doors_box_vbox)

	# --- 4. BOTTOM-LEFT STEERING MODES ---
	_steer_btns_box = HBoxContainer.new()
	_steer_btns_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_steer_btns_box.anchor_left = 0.0
	_steer_btns_box.anchor_top = 1.0
	_steer_btns_box.anchor_bottom = 1.0
	_steer_btns_box.offset_left = 18.0
	_steer_btns_box.offset_top = -104.0
	_steer_btns_box.offset_bottom = -18.0
	_steer_btns_box.add_theme_constant_override("separation", 14)
	_hud_root.add_child(_steer_btns_box)

	_left_btn = _make_port_btn("◀", Color(0.08, 0.09, 0.11, 0.88), Color(0.58, 0.62, 0.68, 0.50), 24, true)
	_left_btn.custom_minimum_size = Vector2(96, 84)
	_left_btn.button_down.connect(_on_l_button_down)
	_left_btn.button_up.connect(_on_l_button_up)
	_left_btn.focus_exited.connect(_on_l_button_up)
	_steer_btns_box.add_child(_left_btn)

	_right_btn = _make_port_btn("▶", Color(0.08, 0.09, 0.11, 0.88), Color(0.58, 0.62, 0.68, 0.50), 24, true)
	_right_btn.custom_minimum_size = Vector2(96, 84)
	_right_btn.button_down.connect(_on_r_button_down)
	_right_btn.button_up.connect(_on_r_button_up)
	_right_btn.focus_exited.connect(_on_r_button_up)
	_steer_btns_box.add_child(_right_btn)

	_virtual_wheel = InbuiltSteeringWheel.new()
	_virtual_wheel.name = "InbuiltSteeringWheel"
	_virtual_wheel.anchor_left = 0.0
	_virtual_wheel.anchor_top = 1.0
	_virtual_wheel.anchor_bottom = 1.0
	_virtual_wheel.offset_left = 18.0
	_virtual_wheel.offset_right = 246.0
	_virtual_wheel.offset_top = -244.0
	_virtual_wheel.offset_bottom = -16.0
	_hud_root.add_child(_virtual_wheel)

	_tilt_panel = PanelContainer.new()
	_tilt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tilt_panel.anchor_left = 0.0
	_tilt_panel.anchor_top = 1.0
	_tilt_panel.anchor_bottom = 1.0
	_tilt_panel.offset_left = 18.0
	_tilt_panel.offset_right = 196.0
	_tilt_panel.offset_top = -66.0
	_tilt_panel.offset_bottom = -18.0
	_tilt_panel.add_theme_stylebox_override("panel", _ui_tex_cache["panel"])
	_hud_root.add_child(_tilt_panel)

	var tilt_v := VBoxContainer.new()
	tilt_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tilt_v.add_theme_constant_override("separation", 4)
	_tilt_panel.add_child(tilt_v)
	tilt_v.add_child(_make_sleek_label("TILT STEERING", 10, Color(0.84, 0.70, 0.40), HORIZONTAL_ALIGNMENT_CENTER))
	var tb := _make_sleek_bar(Color(0.55, 0.74, 0.88), 1.0)
	_tilt_bar = tb["bar"]
	_tilt_bar.min_value = -1.0
	_tilt_bar.value = 0.0
	tilt_v.add_child(_tilt_bar)

	# --- 5. BOTTOM-RIGHT: R-N-D GEARBOX + TREADED PEDALS ---
	_pedals_box = Control.new()
	_pedals_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pedals_box.anchor_left = 1.0
	_pedals_box.anchor_right = 1.0
	_pedals_box.anchor_top = 1.0
	_pedals_box.anchor_bottom = 1.0
	_pedals_box.offset_left = -336.0
	_pedals_box.offset_right = -14.0
	_pedals_box.offset_top = -176.0
	_pedals_box.offset_bottom = -14.0
	_hud_root.add_child(_pedals_box)

	_gearbox = InbuiltGearbox.new()
	_gearbox.name = "InbuiltGearbox"
	_gearbox.position = Vector2(8, 12)
	_gearbox.size = Vector2(68, 144)
	_gearbox.gear_changed.connect(_on_gear_changed)
	_pedals_box.add_child(_gearbox)

	_handbrake_btn = _make_port_btn("P-BRAKE\nOFF", Color(0.09, 0.10, 0.12, 0.90), Color(0.58, 0.62, 0.68, 0.45), 11, false)
	_handbrake_btn.position = Vector2(84, 92)
	_handbrake_btn.size = Vector2(74, 64)
	_hb_style_off = _ui_tex_cache["btn_dark"]
	_hb_style_on = _ui_tex_cache["btn_amber"]
	_handbrake_btn.pressed.connect(toggle_handbrake)
	_pedals_box.add_child(_handbrake_btn)
	_refresh_handbrake_button()

	_brk_btn = _make_port_btn("BRAKE", Color(0.26, 0.09, 0.09, 0.90), Color(0.76, 0.30, 0.28, 0.70), 12, true)
	_brk_btn.position = Vector2(166, 66)
	_brk_btn.size = Vector2(72, 90)
	_brk_btn.button_down.connect(_on_brake_button_down)
	_brk_btn.button_up.connect(_on_brake_button_up)
	_brk_btn.focus_exited.connect(_on_brake_button_up)
	_pedals_box.add_child(_brk_btn)

	_gas_btn = _make_port_btn("GAS", Color(0.09, 0.20, 0.13, 0.90), Color(0.35, 0.72, 0.45, 0.70), 14, true)
	_gas_btn.position = Vector2(246, 16)
	_gas_btn.size = Vector2(74, 140)
	_gas_btn.button_down.connect(_on_f_button_down)
	_gas_btn.button_up.connect(_on_f_button_up)
	_gas_btn.focus_exited.connect(_on_f_button_up)
	_pedals_box.add_child(_gas_btn)

	_apply_steer_control_mode_ui()
	_apply_hud_layout_for_camera()


func cycle_steer_control_mode() -> void:
	match steer_control_mode:
		SteerControlMode.BUTTONS:
			steer_control_mode = SteerControlMode.STEERING_WHEEL
		SteerControlMode.STEERING_WHEEL:
			steer_control_mode = SteerControlMode.TILT
			_tilt_accum = 0.0
		SteerControlMode.TILT:
			steer_control_mode = SteerControlMode.BUTTONS
	_btn_l = false
	_btn_r = false
	_apply_steer_control_mode_ui()


func _apply_steer_control_mode_ui() -> void:
	if is_instance_valid(_steer_btns_box):
		_steer_btns_box.visible = (steer_control_mode == SteerControlMode.BUTTONS)
	if is_instance_valid(_virtual_wheel):
		_virtual_wheel.visible = (steer_control_mode == SteerControlMode.STEERING_WHEEL)
	if is_instance_valid(_tilt_panel):
		_tilt_panel.visible = (steer_control_mode == SteerControlMode.TILT)
	if is_instance_valid(_ctrl_switch_btn):
		match steer_control_mode:
			SteerControlMode.BUTTONS: _ctrl_switch_btn.text = "CTRL: BTN"
			SteerControlMode.STEERING_WHEEL: _ctrl_switch_btn.text = "CTRL: WHEEL"
			SteerControlMode.TILT: _ctrl_switch_btn.text = "CTRL: TILT"


func _apply_hud_layout_for_camera() -> void:
	if is_instance_valid(_cam_btn):
		_cam_btn.text = "CAM: TPS" if is_tps else "CAM: FPS"
	if not is_instance_valid(_tl_panel) or not is_instance_valid(_tc_panel):
		return
	_tl_panel.modulate.a = 0.96 if is_tps else 0.88
	_tc_panel.modulate.a = 0.96 if is_tps else 0.88


# ==========================================
# RIGHT-SIDE SCREEN CAMERA DRAG (_input WITH event.position)
# ==========================================

func _input(event: InputEvent) -> void:
	if not is_occupied:
		return

	var half_w := get_viewport().get_visible_rect().size.x * 0.45

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if st.position.x >= half_w and _look_touch_idx == -1:
				if not (is_instance_valid(_gearbox) and _gearbox.get_global_rect().has_point(st.position)):
					_look_touch_idx = st.index
		else:
			if st.index == _look_touch_idx:
				_look_touch_idx = -1
		return

	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if is_instance_valid(_virtual_wheel) and _virtual_wheel.is_dragging:
			return
		if sd.index == _look_touch_idx or (sd.position.x >= half_w and _look_touch_idx == -1):
			_look_yaw -= sd.relative.x * cam_drag_sensitivity
			_look_pitch -= sd.relative.y * cam_drag_sensitivity
			if is_tps:
				_look_pitch = clampf(_look_pitch, deg_to_rad(-45.0), deg_to_rad(25.0))
			else:
				_look_yaw = clampf(_look_yaw, deg_to_rad(-110.0), deg_to_rad(110.0))
				_look_pitch = clampf(_look_pitch, deg_to_rad(-45.0), deg_to_rad(55.0))
			_look_idle_timer = 0.0
		return

	if action_camera != "" and InputMap.has_action(action_camera) and event.is_action_pressed(action_camera):
		toggle_camera()
	elif action_exit != "" and InputMap.has_action(action_exit) and event.is_action_pressed(action_exit):
		exit_vehicle()
	elif event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_C:
			toggle_camera()
		elif kc == KEY_E:
			exit_vehicle()
		elif kc == KEY_H:
			toggle_headlights()
		elif kc == KEY_I:
			toggle_engine()
		elif kc == KEY_P:
			toggle_handbrake()


# ==========================================
# DIGGI (TRUNK CARGO STORAGE)
# ==========================================

func _setup_diggi() -> void:
	var diggi_pos := diggi_marker.position if is_instance_valid(diggi_marker) else diggi_local_offset

	_diggi_holder = Node3D.new()
	_diggi_holder.name = "DiggiHolder"
	_diggi_holder.position = diggi_pos
	add_child(_diggi_holder)
	_diggi_holder.child_exiting_tree.connect(_on_diggi_child_exiting)

	_diggi_area = Area3D.new()
	_diggi_area.name = "AutoDiggiArea"
	_diggi_area.position = diggi_pos
	_diggi_area.collision_layer = 0
	_diggi_area.collision_mask = 1
	_diggi_area.monitorable = false

	var shape := BoxShape3D.new()
	shape.size = diggi_box_size
	var col := CollisionShape3D.new()
	col.shape = shape
	_diggi_area.add_child(col)
	add_child(_diggi_area)
	_diggi_area.body_entered.connect(_on_diggi_body_entered)


func _on_diggi_body_entered(body: Node3D) -> void:
	if not enable_diggi or body == self or not (body is RigidBody3D):
		return
	if _diggi_items.size() >= diggi_max_items or _diggi_items.has(body):
		return

	var is_storable := (body is SimplePart) or body.is_in_group("item") or body.is_in_group("part") or body.has_method("use_item")
	if not is_storable:
		return
	if body is SimplePart and (body as SimplePart).is_mounted:
		return

	var bid := body.get_instance_id()
	if _diggi_ignore_until.has(bid) and Time.get_ticks_msec() < int(_diggi_ignore_until[bid]):
		return

	get_tree().create_timer(0.18).timeout.connect(func():
		if is_instance_valid(self) and is_instance_valid(body) and is_instance_valid(_diggi_area):
			if _diggi_area.overlaps_body(body):
				store_in_diggi(body)
	)


func _on_diggi_child_exiting(node: Node) -> void:
	var idx := _diggi_items.find(node)
	if idx != -1:
		_diggi_items.remove_at(idx)
		_diggi_ignore_until[node.get_instance_id()] = Time.get_ticks_msec() + 1800
		if node is RigidBody3D:
			remove_collision_exception_with(node as PhysicsBody3D)


func store_in_diggi(item: Node3D) -> bool:
	if not enable_diggi or not is_instance_valid(item) or not is_instance_valid(_diggi_holder):
		return false
	if _diggi_items.has(item):
		return true
	if _diggi_items.size() >= diggi_max_items:
		return false
	if item is SimplePart and (item as SimplePart).is_mounted:
		return false

	var slot_idx := _diggi_items.size()
	_diggi_items.append(item)

	if item is RigidBody3D:
		var rb := item as RigidBody3D
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		rb.freeze = true
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.collision_layer = 8
		rb.collision_mask = 0
		add_collision_exception_with(rb)

	item.top_level = false
	item.reparent(_diggi_holder, false)

	var col_i := slot_idx % 2
	var row_i := (slot_idx / 2) % 2
	var stack_i := slot_idx / 4
	item.position = Vector3(
		(col_i - 0.5) * (diggi_box_size.x * 0.48),
		-diggi_box_size.y * 0.32 + (stack_i * 0.42),
		(row_i - 0.5) * (diggi_box_size.z * 0.48)
	)
	item.rotation = Vector3.ZERO
	return true


func remove_from_diggi(item: Node3D, world_root: Node = null) -> void:
	if not is_instance_valid(item):
		return
	_diggi_items.erase(item)
	_diggi_ignore_until[item.get_instance_id()] = Time.get_ticks_msec() + 1800

	var target_root := world_root if world_root != null else (get_parent() if get_parent() else get_tree().current_scene)
	if target_root != null:
		item.reparent(target_root, true)

	if item is RigidBody3D:
		var rb := item as RigidBody3D
		remove_collision_exception_with(rb)
		rb.collision_layer = 1
		rb.collision_mask = 1
		rb.freeze = false
		rb.sleeping = false


# ==========================================
# FLUID REFILL & 100% CLEAN SOFT-BODY REPAIR
# ==========================================

func get_radiator_world_pos() -> Vector3:
	if is_instance_valid(radiator_point):
		return radiator_point.global_position
	var off := radiator_local_offset
	if invert_throttle:
		off.z = -off.z
	return to_global(off)


func is_near_front_radiator(world_pos: Vector3) -> bool:
	if not world_pos.is_finite():
		return true
	return world_pos.distance_to(get_radiator_world_pos()) <= radiator_interact_radius


func add_water(amount: float, from_world_pos: Vector3 = Vector3.INF) -> Dictionary:
	if amount <= 0.0:
		return { "ok": false, "msg": "Bottle khali hai!" }
	if from_world_pos.is_finite() and not is_near_front_radiator(from_world_pos):
		return { "ok": false, "msg": "Radiator aage side hai! Wahan paani daalo." }
	if current_water >= max_water - 0.1 and engine_heat <= ambient_temp + 8.0:
		return { "ok": false, "msg": "Radiator full aur engine cool hai." }

	current_water = clampf(current_water + amount, 0.0, max_water)
	engine_heat = maxf(ambient_temp, engine_heat - (amount * 1.1))
	if engine_heat <= max_engine_heat * 0.75 and not is_engine_blown:
		is_overheated = false
	_hud_timer = 0.0
	return { "ok": true, "msg": "Water: %d%% | Engine %d°C" % [int(round((current_water / maxf(max_water, 1.0)) * 100.0)), int(round(engine_heat))] }


func add_oil(amount: float, _from_world_pos: Vector3 = Vector3.INF) -> Dictionary:
	if amount <= 0.0:
		return { "ok": false, "msg": "Oil bottle khali hai!" }
	if current_oil >= max_oil - 0.05:
		return { "ok": false, "msg": "Engine oil already full hai!" }

	current_oil = clampf(current_oil + amount, 0.0, max_oil)
	_hud_timer = 0.0
	return { "ok": true, "msg": "Engine Oil: %d%%" % int(round((current_oil / maxf(max_oil, 1.0)) * 100.0)) }


func refuel(amount: float, _from_world_pos: Vector3 = Vector3.INF) -> Dictionary:
	if amount <= 0.0:
		return { "ok": false, "msg": "Fuel can khali hai!" }
	if not has_fuel_tank:
		return { "ok": false, "msg": "Fuel Tank missing/broken hai!" }
	if current_fuel >= max_fuel - 0.1:
		return { "ok": false, "msg": "Fuel tank already full hai!" }

	current_fuel = clampf(current_fuel + amount, 0.0, max_fuel)
	_hud_timer = 0.0
	return { "ok": true, "msg": "Fuel: %d%%" % int(round((current_fuel / maxf(max_fuel, 1.0)) * 100.0)) }


func repair_damaged_part(amount: float, from_world_pos: Vector3 = Vector3.INF) -> Dictionary:
	var best_part: SimplePart = null
	var best_score := INF

	for slot in all_slots:
		var p := _get_slot_part(slot)
		if p == null or p.condition >= 99.5:
			continue
		var score := p.condition
		if from_world_pos.is_finite():
			score += p.global_position.distance_to(from_world_pos) * 8.0
		if score < best_score:
			best_score = score
			best_part = p

	if best_part != null:
		var before := best_part.condition
		best_part.condition = clampf(best_part.condition + amount, 0.0, 100.0)
		var is_full := best_part.condition >= 99.0
		var restore_ratio := 1.0 if is_full else ((best_part.condition - before) / maxf(100.0 - before, 0.01))
		_restore_softbody_for_part(best_part, restore_ratio, is_full)

		if best_part.part_type == SimplePart.PartType.ENGINE and best_part.condition > 1.0:
			is_engine_blown = false
			is_overheated = false
			engine_heat = minf(engine_heat, ambient_temp + 20.0)
		_refresh_parts()
		return { "ok": true, "msg": "Repaired %s (%d%%)" % [best_part.part_name, int(round(best_part.condition))] }

	if _body_chassis_condition < 99.5:
		var before_b := _body_chassis_condition
		_body_chassis_condition = clampf(_body_chassis_condition + amount, 0.0, 100.0)
		var is_b_full := _body_chassis_condition >= 99.0
		var b_ratio := 1.0 if is_b_full else ((_body_chassis_condition - before_b) / maxf(100.0 - before_b, 0.01))
		_restore_softbody_for_part(null, b_ratio, is_b_full)
		if is_b_full:
			is_exploded = false
		_refresh_parts()
		return { "ok": true, "msg": "Repaired Chassis Body (%d%%)" % int(round(_body_chassis_condition)) }

	return { "ok": false, "msg": "Sab parts & body 100% theek hain!" }


func use_item(item_kind: String, amount: float, from_world_pos: Vector3 = Vector3.INF) -> Dictionary:
	match item_kind.to_lower().strip_edges():
		"fuel", "petrol", "gas":
			return refuel(amount, from_world_pos)
		"water", "coolant":
			return add_water(amount, from_world_pos)
		"oil", "engine_oil":
			return add_oil(amount, from_world_pos)
		"repair", "wrench", "kit":
			return repair_damaged_part(amount, from_world_pos)
		_:
			return { "ok": false, "msg": "Unknown item" }


# ==========================================
# FUEL, WATER, OIL, HEAT & LIVE HUD UPDATE
# ==========================================

func _blow_engine_from_overheat() -> void:
	is_overheated = true
	engine_started = false
	_refresh_engine_button()
	if not break_engine_at_100_heat:
		return

	is_engine_blown = true
	can_run_engine = false
	active_power_mult = 0.0
	cam_trauma = minf(1.0, cam_trauma + 0.70)

	var eng := _get_slot_part(engine_slot)
	if eng != null:
		eng.condition = 0.0
		_refresh_parts()


func _update_fuel_heat_distance(delta: float, speed_ms: float, speed_kmh: float) -> void:
	if is_occupied and speed_ms > 0.15:
		total_distance_m += speed_ms * delta

	if _stall_warn_timer > 0.0:
		_stall_warn_timer = maxf(0.0, _stall_warn_timer - delta)

	if not has_fuel_tank and current_fuel > 0.0:
		current_fuel = maxf(0.0, current_fuel - 3.5 * delta)

	if engine_started and not _can_engine_hardware_run():
		engine_started = false
		_refresh_engine_button()

	var throttle_load := absf(_raw_throttle_input) if (_is_actually_throttling or _is_revving_neutral) else 0.0
	var engine_running := is_occupied and _is_engine_operational()

	if engine_running:
		var burn := idle_fuel_burn + (throttle_load * fuel_burn_per_sec)
		current_fuel = maxf(0.0, current_fuel - burn * delta)
		if current_fuel <= 0.01:
			engine_started = false
			_refresh_engine_button()

		var oil_burn := oil_use_per_sec * (0.25 + throttle_load * 1.25)
		current_oil = maxf(0.0, current_oil - oil_burn * delta)

		if current_oil <= 0.05:
			var eng := _get_slot_part(engine_slot)
			if eng != null and eng.condition > 0.0:
				eng.take_damage(1.4 * delta)
				if eng.condition <= 0.1:
					_refresh_parts()

	var water_ratio := clampf(current_water / maxf(max_water, 1.0), 0.0, 1.0)
	var oil_ratio := clampf(current_oil / maxf(max_oil, 1.0), 0.0, 1.0)
	var low_water_heat_mult := lerpf(2.2, 1.0, water_ratio)
	var low_oil_heat_mult := lerpf(1.85, 1.0, oil_ratio)
	var water_cool_mult := lerpf(0.28, 1.0, water_ratio)

	if engine_running and throttle_load > 0.05:
		var dmg_mult := lerpf(1.65, 1.0, clampf(active_power_mult, 0.0, 1.0))
		var airflow_cool := clampf(speed_kmh / maxf(max_speed_kmh, 1.0), 0.0, 1.0) * (heat_cool_rate * 0.35 * water_cool_mult)
		var net_heat := (throttle_load * heat_rise_rate * dmg_mult * low_water_heat_mult * low_oil_heat_mult) - airflow_cool
		engine_heat = clampf(engine_heat + net_heat * delta, ambient_temp, max_engine_heat)

		if current_water > 0.0:
			var boil := water_use_rate * throttle_load
			if engine_heat > 58.0:
				boil += ((engine_heat - 58.0) / 42.0) * water_boil_rate
			current_water = maxf(0.0, current_water - boil * delta)

		if engine_heat >= max_engine_heat - 0.1:
			_blow_engine_from_overheat()
	else:
		var cool_bonus := (1.0 + clampf(speed_kmh / 60.0, 0.0, 0.8)) * water_cool_mult
		engine_heat = maxf(ambient_temp, engine_heat - (heat_cool_rate * cool_bonus * delta))
		if is_overheated and not is_engine_blown and engine_heat <= max_engine_heat * 0.65:
			is_overheated = false


func _update_inbuilt_hud(delta: float, speed_kmh: float) -> void:
	if not is_instance_valid(_hud_root) or not is_occupied:
		return

	_hud_timer -= delta
	if _hud_timer > 0.0:
		return
	_hud_timer = 0.03

	if _fps_lbl:
		_fps_lbl.text = "%d FPS" % Engine.get_frames_per_second()

	if _speed_lbl:
		_speed_lbl.text = "%d KM/H" % int(round(speed_kmh))

	if _gear_lbl:
		match active_gear:
			GearMode.REVERSE:
				_gear_lbl.text = "[R]"
				_gear_lbl.add_theme_color_override("font_color", Color(0.95, 0.32, 0.26))
			GearMode.NEUTRAL:
				_gear_lbl.text = "[N]"
				_gear_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
			GearMode.DRIVE:
				_gear_lbl.text = "[D]"
				_gear_lbl.add_theme_color_override("font_color", Color(0.32, 0.90, 0.48))

	if _dist_lbl:
		if total_distance_m < 1000.0:
			_dist_lbl.text = "%d m" % int(total_distance_m)
		else:
			_dist_lbl.text = "%.2f KM" % (total_distance_m / 1000.0)

	if _cond_bar: _cond_bar.value = vehicle_condition
	if _cond_val_lbl: _cond_val_lbl.text = "%d%%" % int(round(vehicle_condition))
	if _cond_fill_style:
		if vehicle_condition <= 25.0: _cond_fill_style.bg_color = Color(0.82, 0.24, 0.22)
		elif vehicle_condition <= 55.0: _cond_fill_style.bg_color = Color(0.82, 0.56, 0.22)
		else: _cond_fill_style.bg_color = Color(0.36, 0.74, 0.48)

	var fuel_pct := (current_fuel / maxf(max_fuel, 1.0)) * 100.0
	if _fuel_bar: _fuel_bar.value = current_fuel
	if _fuel_val_lbl: _fuel_val_lbl.text = "%d%%" % int(round(fuel_pct))
	if _fuel_fill_style:
		if fuel_pct <= 20.0: _fuel_fill_style.bg_color = Color(0.82, 0.24, 0.22)
		else: _fuel_fill_style.bg_color = Color(0.82, 0.62, 0.24)

	var oil_pct := (current_oil / maxf(max_oil, 1.0)) * 100.0
	if _oil_bar: _oil_bar.value = current_oil
	if _oil_val_lbl: _oil_val_lbl.text = "%d%%" % int(round(oil_pct))
	if _oil_fill_style:
		if oil_pct <= 20.0: _oil_fill_style.bg_color = Color(0.84, 0.24, 0.22)
		else: _oil_fill_style.bg_color = Color(0.76, 0.50, 0.22)

	var water_pct := (current_water / maxf(max_water, 1.0)) * 100.0
	if _water_bar: _water_bar.value = current_water
	if _water_val_lbl: _water_val_lbl.text = "%d%%" % int(round(water_pct))
	if _water_fill_style:
		if water_pct <= 20.0: _water_fill_style.bg_color = Color(0.82, 0.24, 0.22)
		else: _water_fill_style.bg_color = Color(0.28, 0.60, 0.82)

	var heat_pct := (engine_heat / maxf(max_engine_heat, 1.0)) * 100.0
	if _heat_bar: _heat_bar.value = engine_heat
	if _heat_val_lbl: _heat_val_lbl.text = "%d°C" % int(round(engine_heat))
	if _heat_fill_style:
		if is_engine_blown or is_overheated or heat_pct >= 85.0:
			_heat_fill_style.bg_color = Color(0.86, 0.24, 0.20)
		elif heat_pct >= 60.0:
			_heat_fill_style.bg_color = Color(0.84, 0.52, 0.20)
		else:
			_heat_fill_style.bg_color = Color(0.36, 0.72, 0.48)

	if _warn_lbl:
		var msg := ""
		if _stall_warn_timer > 0.0 and _stall_warn_msg != "":
			msg = _stall_warn_msg
		elif is_exploded:
			msg = "CAR EXPLODED! REPAIR ALL"
		elif is_engine_blown:
			msg = "ENGINE BLOWN! REPLACE"
		elif not can_run_engine:
			msg = "NO ENGINE"
		elif not has_battery_power:
			msg = "NO BATTERY"
		elif not has_fuel_tank:
			msg = "NO FUEL TANK"
		elif current_fuel <= 0.05:
			msg = "OUT OF FUEL"
		elif is_overheated:
			msg = "OVERHEATED! ADD WATER"
		elif not engine_started:
			msg = "ENGINE OFF (TAP ENG)"
		elif handbrake_engaged and _btn_f:
			msg = "P-BRAKE ON (TAP P-BRAKE)"
		elif active_gear == GearMode.NEUTRAL and _btn_f:
			msg = "NEUTRAL GEAR (SELECT D OR R)"
		elif not has_steering_wheel:
			msg = "NO STEERING"
		elif active_wheels <= 0:
			msg = "NO WHEELS"
		elif oil_pct <= 15.0:
			msg = "LOW ENGINE OIL"
		elif water_pct <= 15.0:
			msg = "LOW RADIATOR WATER"
		elif flat_wheels > 0 or missing_wheels > 0:
			msg = "PUNCTURED / MISSING TYRE"
		elif avg_tyre_condition < 45.0:
			msg = "LOW TYRE GRIP (%d%%)" % int(round(avg_tyre_condition))

		_warn_lbl.text = msg
		_warn_lbl.visible = (msg != "")


# ==========================================
# SAFE PART SPAWN (USING INSPECTOR SLIDERS)
# ==========================================

func _spawn_loose_parts_deferred() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if is_instance_valid(self):
		_spawn_loose_parts()


func _get_safe_ground_y(wx: float, wz: float, ref_y: float, exclude_rids: Array[RID]) -> float:
	var best_y := ref_y
	var has_hit := false

	var space := get_world_3d().direct_space_state
	if space != null:
		var start_p := Vector3(wx, ref_y + 18.0, wz)
		var end_p := Vector3(wx, ref_y - 45.0, wz)
		var q := PhysicsRayQueryParameters3D.create(start_p, end_p)
		q.exclude = exclude_rids
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			best_y = (hit["position"] as Vector3).y
			has_hit = true

	var wrm := get_node_or_null("/root/WorldRoadMath")
	if wrm != null and wrm.has_method("get_terrain_height"):
		var math_y: float = wrm.get_terrain_height(wx, wz)
		best_y = maxf(best_y, math_y) if has_hit else math_y

	return best_y


func _get_part_bounds(part: Node3D) -> Dictionary:
	var combined := AABB()
	var has_aabb := false
	for mi_node in part.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_node as MeshInstance3D
		if mi.mesh == null:
			continue
		var rel_tf := _get_rel_tf(mi, part)
		var local_aabb := mi.mesh.get_aabb()
		var corners: Array[Vector3] = [
			local_aabb.position,
			local_aabb.position + Vector3(local_aabb.size.x, 0.0, 0.0),
			local_aabb.position + Vector3(0.0, local_aabb.size.y, 0.0),
			local_aabb.position + Vector3(0.0, 0.0, local_aabb.size.z),
			local_aabb.position + Vector3(local_aabb.size.x, local_aabb.size.y, 0.0),
			local_aabb.position + Vector3(local_aabb.size.x, 0.0, local_aabb.size.z),
			local_aabb.position + Vector3(0.0, local_aabb.size.y, local_aabb.size.z),
			local_aabb.position + local_aabb.size
		]
		var t_aabb := AABB(rel_tf * corners[0], Vector3.ZERO)
		for idx in range(1, corners.size()):
			t_aabb = t_aabb.expand(rel_tf * corners[idx])
		if not has_aabb:
			combined = t_aabb
			has_aabb = true
		else:
			combined = combined.merge(t_aabb)

	if not has_aabb:
		return { "center": Vector3.ZERO, "half_h": 0.35 }
	return {
		"center": combined.get_center(),
		"half_h": maxf(combined.size.y * 0.5, 0.18)
	}


func _spawn_loose_parts() -> void:
	var world_root := get_parent() if get_parent() else get_tree().current_scene
	if world_root == null:
		_refresh_parts()
		return

	var min_c := minf(min_part_condition, max_part_condition)
	var max_c := maxf(min_part_condition, max_part_condition)

	var eligible_slots: Array[PartSlot] = []
	for slot in all_slots:
		var mp := _get_slot_part(slot)
		if mp == null:
			continue
		mp.condition = randf_range(min_c, max_c)

		if slot.accepted_type == SimplePart.PartType.WHEEL and not allow_missing_wheels:
			continue
		if slot.accepted_type == SimplePart.PartType.ENGINE and not allow_missing_engine:
			continue
		eligible_slots.append(slot)

	eligible_slots.shuffle()

	var spawn_count := 0
	if spawn_all_parts_loose:
		spawn_count = eligible_slots.size()
	else:
		spawn_count = clampi(parts_spawn_count, 0, eligible_slots.size())

	if spawn_count <= 0:
		_refresh_parts()
		return

	var min_d := maxf(3.2, spawn_min_dist)
	var max_d := maxf(min_d + 1.0, spawn_max_dist)
	var base_angle := randf() * TAU
	var angle_step := TAU / float(spawn_count)
	var spawned_rbs: Array[RigidBody3D] = []

	for i in range(spawn_count):
		var slot: PartSlot = eligible_slots[i]
		var part := slot.detach(world_root)
		if not is_instance_valid(part):
			continue

		var angle := base_angle + (angle_step * float(i)) + randf_range(-angle_step * 0.25, angle_step * 0.25)
		var dist := randf_range(min_d, max_d)
		var wx := global_position.x + cos(angle) * dist
		var wz := global_position.z + sin(angle) * dist
		var ground_y := _get_safe_ground_y(wx, wz, global_position.y, [get_rid(), part.get_rid()])

		var bounds := _get_part_bounds(part)
		var mesh_center: Vector3 = bounds["center"]
		var half_h: float = bounds["half_h"]
		var rot_basis := Basis.from_euler(Vector3(0.0, randf() * TAU, 0.0))

		var desired_center := Vector3(wx, ground_y + half_h + spawn_height_offset, wz)
		var target_tf := Transform3D(rot_basis, desired_center - (rot_basis * mesh_center))

		part.continuous_cd = true
		part.freeze = true
		part.global_transform = target_tf
		PhysicsServer3D.body_set_state(part.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target_tf)
		part.linear_velocity = Vector3.ZERO
		part.angular_velocity = Vector3.ZERO
		spawned_rbs.append(part)

	_refresh_parts()
	_unfreeze_spawned_parts(spawned_rbs)


func _unfreeze_spawned_parts(rbs: Array[RigidBody3D]) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	for rb in rbs:
		if is_instance_valid(rb):
			if rb is SimplePart and (rb as SimplePart).is_mounted:
				continue
			rb.freeze = false
			rb.sleeping = false
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO


# ==========================================
# TYRE CONDITION, OVERALL VEHICLE CONDITION & ENGINE STATUS
# ==========================================

func _get_slot_part(slot: PartSlot) -> SimplePart:
	if slot == null:
		return null
	if is_instance_valid(slot.mounted_part) and slot.mounted_part.get_parent() == slot:
		return slot.mounted_part
	for ch in slot.get_children():
		if ch is SimplePart:
			slot.mounted_part = ch as SimplePart
			return slot.mounted_part
	slot.mounted_part = null
	return null


func _refresh_parts() -> void:
	active_wheels = 0
	missing_wheels = 0
	flat_wheels = 0
	_tyre_pull_bias = 0.0
	_tyre_pitch_bias = 0.0

	var cond_sum := 0.0
	var total_wheel_count := 0

	for w: VehicleWheel3D in wheel_defaults.keys():
		var def: Dictionary = wheel_defaults[w]
		var slot: PartSlot = wheel_slots.get(w, null)
		total_wheel_count += 1
		if slot == null:
			active_wheels += 1
			cond_sum += 100.0
			continue

		var side_sign := 1.0 if w.position.x >= 0.0 else -1.0
		var z_sign := 1.0 if w.position.z >= 0.0 else -1.0
		var part := _get_slot_part(slot)

		if part == null:
			missing_wheels += 1
			_tyre_pull_bias += side_sign * 1.0
			_tyre_pitch_bias += z_sign * 0.8
			w.wheel_radius = maxf(float(def["radius"]) * 0.22, 0.08)
			w.wheel_rest_length = float(def["rest"]) * 0.20
			w.suspension_stiffness = float(def["stiffness"]) * 0.30
			w.wheel_friction_slip = 0.16
			w.use_as_traction = false
		elif part.condition <= flat_tyre_threshold:
			flat_wheels += 1
			active_wheels += 1
			cond_sum += part.condition
			_tyre_pull_bias += side_sign * 0.85
			_tyre_pitch_bias += z_sign * 0.55
			w.wheel_radius = float(def["radius"]) * 0.65
			w.wheel_rest_length = float(def["rest"]) * 0.50
			w.suspension_stiffness = float(def["stiffness"]) * 0.52
			w.wheel_friction_slip = float(def["grip"]) * 0.24
			w.use_as_traction = bool(def["traction"])
		else:
			active_wheels += 1
			cond_sum += part.condition
			var c_norm := clampf(part.condition / 100.0, 0.0, 1.0)
			var grip_mult := lerpf(0.45, 1.0, c_norm)
			var stiff_mult := lerpf(0.75, 1.0, c_norm)
			w.wheel_radius = float(def["radius"])
			w.wheel_rest_length = float(def["rest"])
			w.suspension_stiffness = float(def["stiffness"]) * stiff_mult
			w.wheel_friction_slip = float(def["grip"]) * grip_mult
			w.use_as_traction = bool(def["traction"])

	avg_tyre_condition = (cond_sum / float(total_wheel_count)) if total_wheel_count > 0 else 100.0
	tyre_stability = clampf(avg_tyre_condition / 100.0, 0.0, 1.0)
	if flat_wheels > 0 or missing_wheels > 0:
		tyre_stability *= 0.35

	_tyre_pull_bias = clampf(_tyre_pull_bias, -1.0, 1.0)
	_tyre_pitch_bias = clampf(_tyre_pitch_bias, -1.0, 1.0)

	if engine_slot != null:
		var eng := _get_slot_part(engine_slot)
		if eng != _last_engine_part:
			_last_engine_part = eng
			if eng != null and eng.condition > 0.1:
				is_engine_blown = false
				is_overheated = false
				engine_heat = minf(engine_heat, ambient_temp + 15.0)

		if eng == null or eng.condition <= 0.1:
			can_run_engine = false
			active_power_mult = 0.0
			engine_started = false
			if eng != null and eng.condition <= 0.1:
				is_engine_blown = true
		else:
			can_run_engine = true
			is_engine_blown = false
			active_power_mult = lerpf(0.45, 1.0, eng.condition / 100.0)
	else:
		can_run_engine = not is_engine_blown
		active_power_mult = 1.0 if can_run_engine else 0.0

	if battery_slot != null:
		var bat := _get_slot_part(battery_slot)
		has_battery_power = bat != null and bat.condition > 0.1
	else:
		has_battery_power = true

	if fuel_tank_slot != null:
		var ft := _get_slot_part(fuel_tank_slot)
		has_fuel_tank = ft != null and ft.condition > 0.1
	else:
		has_fuel_tank = true

	if steering_slot != null:
		var st := _get_slot_part(steering_slot)
		has_steering_wheel = st != null and st.condition > 0.1
	else:
		has_steering_wheel = true

	if all_slots.is_empty():
		vehicle_condition = 0.0 if (is_engine_blown or is_exploded) else _body_chassis_condition
	else:
		var total_c := _body_chassis_condition
		for sl in all_slots:
			var sp := _get_slot_part(sl)
			if sp != null:
				total_c += sp.condition
		vehicle_condition = clampf(total_c / float(all_slots.size() + 1), 0.0, 100.0)

	_refresh_engine_button()
	if is_occupied:
		_rebuild_doors_box()


# ==========================================
# MAIN PHYSICS, GROUND-HUG, DRIVING & SOFT-BODY CRASH
# ==========================================

func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return

	if is_occupied and is_instance_valid(driver):
		driver.global_position = global_position + Vector3(0.0, 2.2, 0.0)

	if _park_settle_timer > 0.0:
		_park_settle_timer -= delta

	_sync_softbody_with_part_conditions()

	if freeze:
		var water_cool := lerpf(0.28, 1.0, clampf(current_water / maxf(max_water, 1.0), 0.0, 1.0))
		engine_heat = maxf(ambient_temp, engine_heat - (heat_cool_rate * water_cool * delta))
		if is_overheated and not is_engine_blown and engine_heat <= max_engine_heat * 0.65:
			is_overheated = false
		_prev_vel = Vector3.ZERO
		_prev_speed_ms = 0.0
		if is_occupied:
			if is_instance_valid(_virtual_wheel):
				_virtual_wheel.current_speed_kmh = 0.0
			var inp_park := _read_fb_lr_inputs(delta)
			var tgt_s := (inp_park.z * max_steering) if has_steering_wheel else 0.0
			steering = lerpf(steering, tgt_s, clampf(delta * steering_response_speed, 0.0, 1.0))
			_update_steering_visual()
			_update_audio(delta, 0.0)
			_update_inbuilt_hud(delta, 0.0)
		return

	if _grace_timer > 0.0:
		_grace_timer -= delta
		linear_velocity.x *= 0.9
		linear_velocity.z *= 0.9
		angular_velocity *= 0.85
		_prev_vel = linear_velocity
		_prev_speed_ms = linear_velocity.length()
		return

	if _crash_cd > 0.0:
		_crash_cd -= delta

	_guard_against_ground_sink()

	var speed_ms := linear_velocity.length()
	var speed_kmh := speed_ms * 3.6

	if is_instance_valid(_virtual_wheel):
		_virtual_wheel.current_speed_kmh = speed_kmh

	_handle_crash()
	_apply_ground_stick(delta, speed_ms)
	_update_driving(delta, speed_ms, speed_kmh)
	_update_steering_visual()
	_update_fuel_heat_distance(delta, speed_ms, speed_kmh)
	_update_tyre_wear(delta, speed_ms)
	_update_audio(delta, speed_kmh)
	_update_lights()
	_update_camera_gforce(delta, speed_kmh)
	_update_inbuilt_hud(delta, speed_kmh)

	_prev_vel = linear_velocity
	_prev_speed_ms = speed_ms


func _count_wheels_touching() -> int:
	var c := 0
	for w: VehicleWheel3D in wheel_defaults.keys():
		if w.is_in_contact():
			c += 1
	return c


func _apply_ground_stick(delta: float, speed_ms: float) -> void:
	var wheels_touching := _count_wheels_touching()
	var total_w := wheel_defaults.size()

	if speed_ms > 0.8:
		var df := ground_downforce * speed_ms * clampf(float(wheels_touching) / maxf(float(total_w), 1.0), 0.35, 1.0)
		apply_central_force(-global_basis.y * df)

	if linear_velocity.y > max_upward_pop_vel:
		linear_velocity.y = lerpf(linear_velocity.y, max_upward_pop_vel, clampf(delta * 14.0, 0.0, 1.0))

	if total_w > 0 and wheels_touching < total_w:
		var air_ratio := float(total_w - wheels_touching) / float(total_w)
		apply_central_force(Vector3.DOWN * (mass * 9.8 * airborne_pull_mult * air_ratio))


func _update_steering_visual() -> void:
	var target: Node3D = steering_slot if is_instance_valid(steering_slot) else (Steering as Node3D)
	if not is_instance_valid(target):
		return
	var ratio: float = clampf(steering / maxf(max_steering, 0.01), -1.0, 1.0)
	if invert_steering_visual:
		ratio = -ratio
	var axis := steering_spin_axis.normalized()
	if axis.length_squared() < 0.01:
		axis = Vector3.UP
	target.basis = _steering_base_basis * Basis(axis, ratio * deg_to_rad(steering_visual_max_deg))


func _park_van() -> void:
	if not enable_park_freeze or freeze:
		return
	engine_force = 0.0
	brake = 0.0
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true


func _unpark_van() -> void:
	if freeze:
		freeze = false
	sleeping = false



func _read_tilt_steer(delta: float) -> float:
	var acc := Input.get_gravity()
	if acc.length_squared() < 0.05:
		acc = Input.get_accelerometer()

	if acc.length_squared() < 0.05:
		_show_temp_warning("ENABLE ACCELEROMETER IN SETTINGS!", 1.5)
		return 0.0

	# Android Landscape mein Left/Right steering 'acc.x' hota hai
	# (Agar direction ulta lage toh '-acc.x' ki jagah 'acc.x' likh dein)
	var raw_axis := -acc.x
	if DisplayServer.screen_get_orientation() == DisplayServer.SCREEN_REVERSE_LANDSCAPE:
		raw_axis = acc.x

	# Pehli baar TILT mode on hote hi current angle ko center (0) maan lega
	if not _tilt_calibrated:
		_tilt_neutral = raw_axis
		_tilt_calibrated = true

	var diff := raw_axis - _tilt_neutral
	var target_val := clampf((diff / 6.5) * tilt_sensitivity, -1.0, 1.0)
	_tilt_accum = lerpf(_tilt_accum, target_val, clampf(delta * 14.0, 0.0, 1.0))

	var final_steer := _tilt_accum
	# Chota deadzone taaki seedha pakadne par gaadi seedhi chale
	if absf(final_steer) < 0.06:
		final_steer = 0.0
	else:
		final_steer = signf(final_steer) * ((absf(final_steer) - 0.06) / 0.94)

	if is_instance_valid(_tilt_bar):
		_tilt_bar.value = -final_steer

	return final_steer


func _read_fb_lr_inputs(delta: float = 0.016) -> Vector3:
	var touch_gas := 1.0 if _btn_f else 0.0
	_is_revving_neutral = (touch_gas > 0.05 and active_gear == GearMode.NEUTRAL and _is_engine_operational())

	var thr := 0.0
	if touch_gas > 0.05:
		thr = touch_gas * float(active_gear)
	else:
		var f_val := _action_strength_any([action_forward, "F", "f", "forward", "ui_up"])
		if f_val == 0.0 and Input.is_key_pressed(KEY_W): f_val = 1.0
		var b_val := 1.0 if _btn_b else _action_strength_any([action_back, "B", "b", "back", "ui_down"])
		if b_val == 0.0 and Input.is_key_pressed(KEY_S): b_val = 1.0
		thr = f_val - b_val

	if absf(thr) < 0.01:
		thr = _mobile_throttle

	var str_in := 0.0
	if steer_control_mode == SteerControlMode.STEERING_WHEEL and is_instance_valid(_virtual_wheel):
		str_in = _virtual_wheel.steer_value
	elif steer_control_mode == SteerControlMode.TILT:
		str_in = _read_tilt_steer(delta)
	else:
		str_in = (1.0 if _btn_l else 0.0) - (1.0 if _btn_r else 0.0)

	if absf(str_in) < 0.01:
		var kl := _action_strength_any([action_left, "L", "l", "left", "ui_left"])
		if kl == 0.0 and Input.is_key_pressed(KEY_A): kl = 1.0
		var kr := _action_strength_any([action_right, "R", "r", "right", "ui_right"])
		if kr == 0.0 and Input.is_key_pressed(KEY_D): kr = 1.0
		str_in = kl - kr
	if absf(str_in) < 0.01:
		str_in = _mobile_steer

	var brk := 1.0 if _btn_brake else _mobile_brake
	if brk < 0.01:
		brk = _action_strength_any([action_brake, "ui_accept"])
		if brk < 0.01 and Input.is_key_pressed(KEY_SPACE): brk = 1.0

	return Vector3(clampf(thr, -1.0, 1.0), clampf(brk, 0.0, 1.0), clampf(str_in, -1.0, 1.0))


func _action_strength_any(names: Array[String]) -> float:
	for a in names:
		if a != "" and InputMap.has_action(a):
			var s := Input.get_action_strength(a)
			if s > 0.0:
				return s
	return 0.0


func _update_driving(delta: float, speed_ms: float, speed_kmh: float) -> void:
	if not is_occupied:
		_raw_throttle_input = 0.0
		_is_actually_throttling = false
		_is_revving_neutral = false
		_is_braking = false
		_climb_stall_timer = 0.0
		_smooth_throttle = move_toward(_smooth_throttle, 0.0, throttle_ramp_down * delta)
		_smooth_force = 0.0
		engine_force = 0.0
		brake = max_brake_force * (1.2 if handbrake_engaged else 0.25)
		steering = lerpf(steering, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		if speed_ms < 0.45 and _park_settle_timer <= 0.0:
			_park_van()
		return

	var inp := _read_fb_lr_inputs(delta)
	var user_thr := inp.x
	var brk := inp.y
	var str_in := inp.z
	_raw_throttle_input = 1.0 if _is_revving_neutral else user_thr

	var fwd_dir := (-global_basis.z if invert_throttle else global_basis.z).normalized()
	var right_dir := global_basis.x.normalized()
	var signed_speed := linear_velocity.dot(fwd_dir)

	var smart_brake := false
	var effective_thr := user_thr
	if user_thr < -0.05 and signed_speed > 0.45:
		smart_brake = true
		effective_thr = 0.0
	elif user_thr > 0.05 and signed_speed < -0.45:
		smart_brake = true
		effective_thr = 0.0

	if not handbrake_engaged and (absf(effective_thr) > 0.05 or smart_brake or brk > 0.05):
		_unpark_van()

	# Exact 1:1 Direct Steering Ratio — jitna steering wheel ghumega utna hi exact van ka steering ghumega!
	var target_steer := (str_in * max_steering) if has_steering_wheel else 0.0
	var bad_wheels := flat_wheels + missing_wheels

	if speed_ms > 0.6:
		_drift_sway_phase += speed_ms * delta * 2.1

	var wear_factor := clampf(1.0 - (avg_tyre_condition / 85.0), 0.0, 1.0)
	if wear_factor > 0.05 and speed_ms > 2.5 and bad_wheels == 0:
		var spd_f := clampf(speed_kmh / 65.0, 0.15, 1.0)
		var sway := sin(_drift_sway_phase * 1.1) * 0.55 + sin(_drift_sway_phase * 0.43) * 0.45
		target_steer = clampf(target_steer + sway * 0.09 * wear_factor * worn_tyre_sway_strength * spd_f, -max_steering, max_steering)
		apply_torque(global_basis.y * sway * mass * 0.32 * wear_factor * worn_tyre_sway_strength * spd_f)

	if bad_wheels > 0:
		var speed_factor := clampf(speed_kmh / 28.0, 0.15, 1.0)
		if speed_ms > 0.6:
			_tyre_wobble_phase += speed_ms * delta * 4.4
			var wobble := sin(_tyre_wobble_phase) * 0.55 + sin(_tyre_wobble_phase * 0.43) * 0.45
			var fishtail := sin(_drift_sway_phase * 1.35)
			var steer_kick := (_tyre_pull_bias * flat_tyre_pull_strength) + (wobble * flat_tyre_pull_strength * 0.65)
			target_steer = clampf(target_steer + steer_kick * speed_factor, -max_steering * 1.25, max_steering * 1.25)

			var drift_dir := clampf(_tyre_pull_bias * 0.85 + fishtail * 0.95 + (str_in * 0.85), -1.4, 1.4)
			apply_torque(global_basis.y * drift_dir * mass * 0.95 * flat_tyre_drift_strength * speed_factor)
			apply_central_force(right_dir * drift_dir * mass * 2.1 * flat_tyre_drift_strength * speed_factor)

			apply_torque(fwd_dir * (-_tyre_pull_bias * 0.85 + sin(_tyre_wobble_phase) * 0.50) * mass * flat_tyre_tilt_strength * speed_factor)
			apply_torque(right_dir * (_tyre_pitch_bias * 0.38 * sin(_tyre_wobble_phase)) * mass * flat_tyre_tilt_strength * speed_factor)
		else:
			apply_torque(fwd_dir * (-_tyre_pull_bias * 0.35) * mass * flat_tyre_tilt_strength)

	if steer_control_mode == SteerControlMode.STEERING_WHEEL and bad_wheels == 0 and wear_factor <= 0.05:
		steering = target_steer
	else:
		steering = lerpf(steering, target_steer, clampf(delta * steering_response_speed, 0.0, 1.0))

	var engine_ready := _is_engine_operational()
	if engine_ready and _count_wheels_touching() > 0:
		var climb_dir_y := fwd_dir.y
		if effective_thr < -0.05:
			climb_dir_y = -fwd_dir.y
		var uphill_deg := rad_to_deg(asin(clampf(climb_dir_y, -1.0, 1.0)))
		var allowed_climb_deg := lerpf(max_climb_angle_bad_tyres, max_climb_angle_good_tyres, tyre_stability)

		if uphill_deg > allowed_climb_deg and (absf(effective_thr) > 0.05 or signed_speed > 0.4):
			_climb_stall_timer += delta
			if _climb_stall_timer >= climb_stall_delay:
				_stall_engine("STEEP HILL! ENGINE OFF")
				engine_ready = false
		else:
			_climb_stall_timer = maxf(0.0, _climb_stall_timer - delta * 1.6)
	else:
		_climb_stall_timer = 0.0

	var motor_thr := -effective_thr if invert_throttle else effective_thr
	_is_actually_throttling = engine_ready and active_wheels > 0 and absf(effective_thr) > 0.05 and not smart_brake and brk <= 0.05

	if _is_actually_throttling:
		var ramp := throttle_ramp_up if absf(motor_thr) > absf(_smooth_throttle) else throttle_ramp_down
		_smooth_throttle = move_toward(_smooth_throttle, motor_thr, ramp * delta)
	else:
		_smooth_throttle = move_toward(_smooth_throttle, 0.0, throttle_ramp_down * 2.2 * delta)

	var cond_speed_mult := lerpf(0.68, 1.0, clampf(avg_tyre_condition / 100.0, 0.0, 1.0))
	var tyre_speed_mult := cond_speed_mult
	var tyre_power_mult := lerpf(0.72, 1.0, clampf(avg_tyre_condition / 100.0, 0.0, 1.0))
	if missing_wheels > 0:
		tyre_speed_mult = clampf(0.32 - (missing_wheels - 1) * 0.08, 0.12, 0.32)
		tyre_power_mult = 0.52
	elif flat_wheels > 0:
		tyre_speed_mult = clampf(flat_tyre_speed_mult - (flat_wheels - 1) * 0.08, 0.18, flat_tyre_speed_mult)
		tyre_power_mult = 0.65

	var top_speed := max_speed_kmh * tyre_speed_mult
	var target_force := 0.0
	if _is_actually_throttling and absf(_smooth_throttle) > 0.01:
		var power := max_engine_force * active_power_mult * tyre_power_mult
		if speed_kmh >= top_speed:
			power = 0.0
		elif speed_kmh > top_speed * 0.78:
			var fade := 1.0 - ((speed_kmh - top_speed * 0.78) / maxf(top_speed * 0.22, 1.0))
			power *= clampf(fade, 0.0, 1.0)

		var cur_accel := (speed_ms - _prev_speed_ms) / maxf(delta, 0.001)
		if cur_accel > max_accel_ms2:
			power *= 0.45

		target_force = _smooth_throttle * power

	_smooth_force = lerpf(_smooth_force, target_force, clampf(delta * 10.0, 0.0, 1.0))
	engine_force = _smooth_force

	if handbrake_engaged:
		_is_braking = true
		brake = max_brake_force * 1.45
		engine_force *= 0.12
		if speed_ms < 0.35:
			linear_velocity.x = lerpf(linear_velocity.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			linear_velocity.z = lerpf(linear_velocity.z, 0.0, clampf(delta * 10.0, 0.0, 1.0))
	elif brk > 0.05 or smart_brake:
		_is_braking = true
		var brk_amt := maxf(brk, 1.0 if smart_brake else 0.0)
		brake = brk_amt * max_brake_force
		engine_force = 0.0
		_smooth_force = 0.0
	elif absf(effective_thr) < 0.05 or not engine_ready:
		_is_braking = false
		brake = coast_brake_force + (0.65 if bad_wheels > 0 else 0.0)
		if speed_ms > 0.35:
			var drag_mag := (speed_ms * speed_ms * coast_air_drag + speed_ms * 0.14) * mass
			apply_central_force(-linear_velocity.normalized() * drag_mag)
		elif speed_ms < 0.12:
			linear_velocity.x = lerpf(linear_velocity.x, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			linear_velocity.z = lerpf(linear_velocity.z, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			angular_velocity = angular_velocity.lerp(Vector3.ZERO, clampf(delta * 8.0, 0.0, 1.0))
	else:
		_is_braking = false
		brake = 0.0


func _update_tyre_wear(delta: float, speed_ms: float) -> void:
	if speed_ms < 0.8 or wheel_slots.is_empty():
		return
	var wear := (speed_ms * delta / 100.0) * tyre_wear_per_100m
	var need_refresh := false
	for w: VehicleWheel3D in wheel_slots.keys():
		if not w.is_in_contact():
			continue
		var part := _get_slot_part(wheel_slots[w] as PartSlot)
		if part != null and part.condition > 0.0:
			var prev_step := int(part.condition / 5.0)
			var was_ok := part.condition > flat_tyre_threshold
			part.take_damage(wear)
			if was_ok and part.condition <= flat_tyre_threshold:
				need_refresh = true
				cam_trauma = minf(1.0, cam_trauma + 0.50)
			elif int(part.condition / 5.0) != prev_step:
				need_refresh = true
	if need_refresh:
		_refresh_parts()

func _handle_crash() -> void:
	# Sirf horizontal (XZ) sudden deceleration aur actual solid object contact ko check karein—vertical dune bounce ko ignore karein!
	var horiz_vel := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	var prev_horiz_vel := Vector3(_prev_vel.x, 0.0, _prev_vel.z)
	var vel_delta := horiz_vel - prev_horiz_vel
	var impact := vel_delta.length()

	if impact >= 5.0:
		cam_trauma = minf(1.0, cam_trauma + clampf((impact - 5.0) / 14.0, 0.12, 0.85))

	if _crash_cd > 0.0 or impact < maxf(crash_damage_threshold, 7.5):
		return

	# Agar koi real contact hi nahi hua (sirf air/suspension bounce hai), toh damage mat dein
	if not _has_recent_contact:
		return

	_crash_cd = 0.55

	var push_dir := vel_delta.normalized()
	if push_dir.length_squared() < 0.01:
		push_dir = (_last_contact_normal if _has_recent_contact else -global_basis.z).normalized()

	var hit_world := _last_contact_world_pos
	_has_recent_contact = false

	if (impact * damage_factor) >= explode_impact_threshold:
		_trigger_vehicle_explosion(hit_world)
		return

	var deformed_parts := _deform_mesh_at_impact(hit_world, push_dir, impact)
	_spawn_crash_sparks(hit_world, 16)
	if is_instance_valid(_crash_sfx_player) and _crash_wav != null:
		_crash_sfx_player.stream = _crash_wav
		_crash_sfx_player.global_position = hit_world
		_crash_sfx_player.pitch_scale = randf_range(0.88, 1.08)
		_crash_sfx_player.play()

	var dmg_amt := impact * 2.2 * damage_factor
	_body_chassis_condition = clampf(_body_chassis_condition - dmg_amt * 0.50, 0.0, 100.0)

	if not deformed_parts.is_empty():
		for part in deformed_parts:
			if not is_instance_valid(part):
				continue
			part.take_damage(dmg_amt)
			if ((impact * damage_factor) >= part_flyoff_threshold or part.condition <= 0.1) and is_instance_valid(part.current_slot):
				var world_root := get_parent() if get_parent() else get_tree().current_scene
				var eject := (push_dir * -2.5) + Vector3(randf_range(-2.0, 2.0), 2.8, randf_range(-2.0, 2.0))
				part.current_slot.detach(world_root, eject)
		_refresh_parts()
	else:
		var candidates: Array[PartSlot] = []
		for slot in all_slots:
			if _get_slot_part(slot) != null:
				candidates.append(slot)
		if not candidates.is_empty():
			var hit_slot = candidates.pick_random()
			var part := _get_slot_part(hit_slot)
			if part != null:
				part.take_damage(dmg_amt)
				if (impact * damage_factor) >= part_flyoff_threshold or part.condition <= 0.1:
					var world_root := get_parent() if get_parent() else get_tree().current_scene
					hit_slot.detach(world_root, Vector3(randf_range(-3.0, 3.0), 3.0, randf_range(-3.0, 3.0)))
				else:
					_refresh_parts()

	if vehicle_condition <= 0.5 and enable_vehicle_explosion:
		_trigger_vehicle_explosion(hit_world)



# ==========================================
# 3-LAYER ENGINE AUDIO
# ==========================================

func _pick_throttle_loop_pos() -> float:
	if _throttle_len <= 0.2:
		return 0.0
	var low := minf(throttle_loop_back_min, throttle_loop_back_max)
	var high := maxf(throttle_loop_back_min, throttle_loop_back_max)
	return maxf(0.0, _throttle_len - randf_range(low, high))


func _update_audio(delta: float, speed_kmh: float) -> void:
	var engine_ready := is_occupied and _is_engine_operational()
	if not engine_ready:
		if idle_sfx and idle_sfx.playing: idle_sfx.stop()
		if throttle_sfx and throttle_sfx.playing: throttle_sfx.stop()
		if engine_bracking and engine_bracking.playing: engine_bracking.stop()
		_was_throttling = false
		return

	var speed_ratio := clampf(speed_kmh / maxf(max_speed_kmh, 1.0), 0.0, 1.0)

	if _is_actually_throttling or _is_revving_neutral:
		if idle_sfx and idle_sfx.playing:
			idle_sfx.stop()
		if engine_bracking and engine_bracking.playing:
			engine_bracking.stop()

		if throttle_sfx:
			if not _was_throttling:
				var start_pos := _throttle_saved_pos
				if _throttle_len > 0.2 and start_pos >= _throttle_len - 0.15:
					start_pos = _pick_throttle_loop_pos()
				throttle_sfx.play(start_pos)
			elif not throttle_sfx.playing:
				var loop_pos := _pick_throttle_loop_pos()
				throttle_sfx.play(loop_pos)
				_throttle_saved_pos = loop_pos
			else:
				var cur_pos: float = throttle_sfx.get_playback_position()
				_throttle_saved_pos = cur_pos
				if _throttle_len > 1.0 and cur_pos >= _throttle_len - 0.12:
					var loop_pos := _pick_throttle_loop_pos()
					throttle_sfx.play(loop_pos)
					_throttle_saved_pos = loop_pos

			var target_pitch := (1.18 if _is_revving_neutral else (0.92 + speed_ratio * 0.35))
			throttle_sfx.pitch_scale = lerpf(throttle_sfx.pitch_scale, target_pitch, clampf(delta * 6.0, 0.0, 1.0))

		_was_throttling = true
		return

	if _was_throttling:
		if throttle_sfx and throttle_sfx.playing:
			_throttle_saved_pos = throttle_sfx.get_playback_position()
			throttle_sfx.stop()
		_was_throttling = false
	elif throttle_sfx and throttle_sfx.playing:
		throttle_sfx.stop()

	if speed_kmh < 2.5:
		_throttle_saved_pos = 0.0

	if speed_kmh > idle_switch_speed_kmh:
		if idle_sfx and idle_sfx.playing:
			idle_sfx.stop()
		if engine_bracking:
			if not engine_bracking.playing:
				engine_bracking.play()
			engine_bracking.pitch_scale = lerpf(engine_bracking.pitch_scale, 0.85 + speed_ratio * 0.45, clampf(delta * 5.0, 0.0, 1.0))
	else:
		if engine_bracking and engine_bracking.playing:
			engine_bracking.stop()
		if idle_sfx:
			if not idle_sfx.playing:
				idle_sfx.play()
			idle_sfx.pitch_scale = lerpf(idle_sfx.pitch_scale, 0.95 + clampf(speed_kmh / maxf(idle_switch_speed_kmh, 1.0), 0.0, 1.0) * 0.12, clampf(delta * 5.0, 0.0, 1.0))


# ==========================================
# CAMERA G-FORCE + SPEED & TYRE SHAKE
# ==========================================

func _update_camera_gforce(delta: float, speed_kmh: float) -> void:
	if not is_occupied:
		return

	if auto_center_cam:
		_look_idle_timer += delta
		if _look_idle_timer >= auto_center_delay:
			_look_yaw = lerpf(_look_yaw, 0.0, clampf(delta * 4.0, 0.0, 1.0))
			_look_pitch = lerpf(_look_pitch, 0.0, clampf(delta * 4.0, 0.0, 1.0))

	var accel := (linear_velocity - _prev_vel) / maxf(delta, 0.001)
	var fwd_dir := (-global_basis.z if invert_throttle else global_basis.z).normalized()
	var right_dir := global_basis.x.normalized()

	var target_g_fwd := clampf(accel.dot(fwd_dir) * 0.065, -1.0, 1.0)
	var target_g_side := clampf(accel.dot(right_dir) * 0.065, -1.0, 1.0)
	var target_g_up := clampf(accel.dot(global_basis.y) * 0.045, -1.0, 1.0)

	_g_fwd = lerpf(_g_fwd, target_g_fwd, clampf(delta * 6.5, 0.0, 1.0))
	_g_side = lerpf(_g_side, target_g_side, clampf(delta * 6.5, 0.0, 1.0))
	_g_up = lerpf(_g_up, target_g_up, clampf(delta * 6.5, 0.0, 1.0))

	var speed_ratio := clampf(speed_kmh / maxf(max_speed_kmh, 1.0), 0.0, 1.0)
	_shake_time += delta * (24.0 + speed_ratio * 24.0)
	cam_trauma = maxf(0.0, cam_trauma - delta * 1.5)
	var crash_amp := (cam_trauma * cam_trauma) * cam_shake_strength

	var offroad_mult := 1.0
	var wrm := get_node_or_null("/root/WorldRoadMath")
	if wrm != null and wrm.has_method("is_on_road"):
		if not wrm.is_on_road(global_position.x, global_position.z, 2.0):
			offroad_mult = 1.60
	var tyre_vib_mult := lerpf(1.75, 1.0, tyre_stability)
	var speed_vib := 0.0
	if speed_kmh > 8.0:
		speed_vib = clampf((speed_kmh - 8.0) / 70.0, 0.0, 1.0) * speed_shake_strength * offroad_mult * tyre_vib_mult

	var flat_bump := 0.0
	if (flat_wheels + missing_wheels) > 0 and speed_kmh > 3.5:
		flat_bump = clampf(speed_kmh / 28.0, 0.25, 1.0) * 0.50

	var total_pos_amp := crash_amp + (speed_vib * 0.26)
	var shake_vec := Vector3(
		sin(_shake_time * 1.37) * 0.048,
		cos(_shake_time * 1.93) * 0.048 + sin(_tyre_wobble_phase) * 0.060 * flat_bump,
		sin(_shake_time * 2.31) * 0.025
	) * total_pos_amp

	var unstable_roll := (sin(_shake_time * 1.4) * 0.009 * speed_vib) + (sin(_tyre_wobble_phase) * 0.045 * flat_bump)
	var unstable_pitch := cos(_shake_time * 1.8) * 0.008 * speed_vib

	if is_tps and tps_arm:
		var tps_roll := -_g_side * 0.045 * g_force_strength + unstable_roll * 0.85
		tps_arm.rotation = Vector3(
			_tps_base_rot.x + _look_pitch - (_g_fwd * 0.035 * g_force_strength) + unstable_pitch * 0.8,
			_tps_base_rot.y + _look_yaw - (_g_side * 0.05 * g_force_strength),
			_tps_base_rot.z + tps_roll
		)
		if tps_cam:
			var target_tps_fov := _tps_base_fov + (speed_ratio * 10.0) + (_g_fwd * 3.5 * g_force_strength)
			tps_cam.fov = lerpf(tps_cam.fov, target_tps_fov, clampf(delta * 5.0, 0.0, 1.0))
	elif fps_cam:
		var g_offset := Vector3(
			-_g_side * 0.08,
			-_g_up * 0.05,
			_g_fwd * 0.09
		) * g_force_strength
		fps_cam.position = _fps_base_pos + g_offset + shake_vec

		var g_pitch := _g_fwd * 0.035 * g_force_strength + unstable_pitch
		var g_roll := -_g_side * 0.055 * g_force_strength + unstable_roll
		fps_cam.basis = _fps_base_basis * Basis.from_euler(Vector3(_look_pitch + g_pitch, _look_yaw, g_roll))

		var target_fps_fov := _fps_base_fov + (speed_ratio * 8.0) + (_g_fwd * 2.8 * g_force_strength)
		fps_cam.fov = lerpf(fps_cam.fov, target_fps_fov, clampf(delta * 5.0, 0.0, 1.0))


# ==========================================
# ENTER / EXIT SYNCED WITH PLAYER.GD
# ==========================================

func on_driver_entered(player: CharacterBody3D) -> void:
	enter_vehicle(player)


func on_driver_exited(_player: CharacterBody3D) -> void:
	pass


func enter_vehicle(player: CharacterBody3D) -> void:
	if not is_instance_valid(player):
		return

	if "is_driving" in player and not bool(player.get("is_driving")):
		if player.has_method("_enter_vehicle"):
			player.call("_enter_vehicle", self)
			return
			
			
			
	add_collision_exception_with(player)
	player.add_collision_exception_with(self)
			

	_btn_f = false
	_btn_b = false
	_btn_l = false
	_btn_r = false
	_btn_brake = false
	_look_touch_idx = -1
	if is_instance_valid(_virtual_wheel):
		_virtual_wheel.reset_wheel()

	_unpark_van()
	_refresh_parts()
	driver = player
	is_occupied = true
	handbrake_engaged = false
	active_gear = GearMode.DRIVE
	if is_instance_valid(_gearbox):
		_gearbox.set_gear(GearMode.DRIVE, false)

	engine_started = auto_start_on_enter and _can_engine_hardware_run()
	_climb_stall_timer = 0.0
	_stall_warn_timer = 0.0
	_look_yaw = 0.0
	_look_pitch = 0.0
	_g_fwd = 0.0
	_g_side = 0.0
	_g_up = 0.0
	_throttle_saved_pos = 0.0
	_was_throttling = false
	_hud_timer = 0.0

	if player.has_method("enter_vehicle_mode"):
		player.call("enter_vehicle_mode")
	player.hide()

	if ui:
		ui.show()
	if is_instance_valid(_hud_root):
		_hud_root.visible = show_inbuilt_hud
	if is_instance_valid(_doors_box_panel):
		_doors_box_panel.visible = false

	is_tps = false
	_apply_camera()
	_update_lights()
	_refresh_engine_button()
	_refresh_handbrake_button()
	_rebuild_doors_box()


func exit_vehicle() -> void:
	if not is_occupied:
		return
	_btn_f = false
	_btn_b = false
	_btn_l = false
	_btn_r = false
	_btn_brake = false
	_look_touch_idx = -1
	if is_instance_valid(_virtual_wheel):
		_virtual_wheel.reset_wheel()

	is_occupied = false
	engine_started = false
	handbrake_engaged = true
	_climb_stall_timer = 0.0
	engine_force = 0.0
	_raw_throttle_input = 0.0
	_is_actually_throttling = false
	_is_revving_neutral = false
	_is_braking = false
	_smooth_throttle = 0.0
	_smooth_force = 0.0
	_mobile_throttle = 0.0
	_mobile_brake = 0.0
	_mobile_steer = 0.0

	if idle_sfx and idle_sfx.playing: idle_sfx.stop()
	if throttle_sfx and throttle_sfx.playing: throttle_sfx.stop()
	if engine_bracking and engine_bracking.playing: engine_bracking.stop()
	_was_throttling = false
	_update_lights()
	_refresh_engine_button()
	_refresh_handbrake_button()

	if ui: ui.hide()
	if is_instance_valid(_hud_root): _hud_root.visible = false
	if is_instance_valid(_doors_box_panel): _doors_box_panel.visible = false
	if fps_cam: fps_cam.current = false
	if tps_cam: tps_cam.current = false

	if linear_velocity.length() < 1.5:
		_park_van()
	else:
		brake = max_brake_force * 1.2

	var exiting_driver := driver
	driver = null

	if is_instance_valid(exiting_driver):
		add_collision_exception_with(exiting_driver)
		exiting_driver.add_collision_exception_with(self)

		if exiting_driver.has_method("exit_vehicle"):
			exiting_driver.call("exit_vehicle")
		else:
			var raw_exit := exit_point.global_position if exit_point else (global_position + (-global_basis.x * 2.8))
			var ground_y := _get_safe_ground_y(raw_exit.x, raw_exit.z, global_position.y, [get_rid(), exiting_driver.get_rid()])
			exiting_driver.velocity = Vector3.ZERO
			exiting_driver.global_position = Vector3(raw_exit.x, ground_y + exit_ground_clearance, raw_exit.z)
			exiting_driver.rotation = Vector3(0.0, global_rotation.y, 0.0)
			exiting_driver.show()
			if exiting_driver.has_method("exit_vehicle_mode"):
				exiting_driver.call("exit_vehicle_mode")

		get_tree().create_timer(0.6).timeout.connect(func():
			if is_instance_valid(self) and is_instance_valid(exiting_driver):
				remove_collision_exception_with(exiting_driver)
				exiting_driver.remove_collision_exception_with(self)
		)


func toggle_camera() -> void:
	if not is_occupied:
		return
	is_tps = not is_tps
	_look_yaw = 0.0
	_look_pitch = 0.0
	_apply_camera()


func _apply_camera() -> void:
	if is_tps and tps_cam:
		tps_cam.current = true
		if fps_cam: fps_cam.current = false
	elif fps_cam:
		fps_cam.current = true
		if tps_cam: tps_cam.current = false
	_apply_hud_layout_for_camera()


func _on_f_button_down() -> void: _btn_f = true
func _on_f_button_up() -> void: _btn_f = false
func _on_b_button_down() -> void: _btn_b = true
func _on_b_button_up() -> void: _btn_b = false
func _on_l_button_down() -> void: _btn_l = true
func _on_l_button_up() -> void: _btn_l = false
func _on_r_button_down() -> void: _btn_r = true
func _on_r_button_up() -> void: _btn_r = false
func _on_brake_button_down() -> void: _btn_brake = true
func _on_brake_button_up() -> void: _btn_brake = false
func _on_exit_pressed() -> void: exit_vehicle()
func _on_button_pressed() -> void: toggle_camera()
func _on_button_2_pressed() -> void: exit_vehicle()

func set_mobile_throttle(val: float) -> void: _mobile_throttle = val
func set_mobile_brake(val: float) -> void: _mobile_brake = val
func set_mobile_steer(val: float) -> void: _mobile_steer = val


# ==========================================
# AUTO SLOT GENERATOR + WHEEL AUTO-BINDING
# ==========================================

func _find_nearest_free_wheel(world_pos: Vector3, used_wheels: Dictionary) -> VehicleWheel3D:
	var best_w: VehicleWheel3D = null
	var best_d := INF
	for ch in get_children():
		if ch is VehicleWheel3D and not used_wheels.has(ch):
			var d := (ch as VehicleWheel3D).global_position.distance_to(world_pos)
			if d < best_d:
				best_d = d
				best_w = ch as VehicleWheel3D
	return best_w


func _auto_create_slots() -> void:
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.albedo_color = Color(0.15, 1.0, 0.3, 0.4)
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var used_wheels: Dictionary = {}
	var containers: Array[Node] = []
	for ch in get_children():
		if ch is VehicleWheel3D:
			containers.append(ch)
	containers.append(self)

	for container in containers:
		for child in container.get_children():
			if child is SimplePart:
				var part := child as SimplePart
				var target_parent: Node3D = container as Node3D

				if part.part_type == SimplePart.PartType.WHEEL:
					if container is VehicleWheel3D:
						used_wheels[container] = true
					else:
						var part_center := part.to_global(_get_part_bounds(part)["center"])
						var near_w := _find_nearest_free_wheel(part_center, used_wheels)
						if near_w != null:
							target_parent = near_w
							used_wheels[near_w] = true

				var slot := PartSlot.new()
				slot.name = "Slot_" + part.name
				slot.accepted_type = part.part_type
				slot.transform = target_parent.global_transform.affine_inverse() * part.global_transform

				var ghost_root := Node3D.new()
				ghost_root.name = "AutoGhost"
				ghost_root.visible = false
				var center_sum := Vector3.ZERO
				var mesh_count := 0

				for mi_node in part.find_children("*", "MeshInstance3D", true, false):
					var mi := mi_node as MeshInstance3D
					if mi.mesh == null:
						continue
					var g := MeshInstance3D.new()
					g.mesh = mi.mesh
					g.transform = _get_rel_tf(mi, part)
					g.material_override = ghost_mat
					g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					ghost_root.add_child(g)
					center_sum += g.transform * mi.mesh.get_aabb().get_center()
					mesh_count += 1

				if mesh_count > 0:
					slot.snap_offset = center_sum / float(mesh_count)

				slot.add_child(ghost_root)
				slot.ghost_mesh = ghost_root
				target_parent.add_child(slot)
				slot.attach(part)


func _bind_loose_wheel_slots() -> void:
	var used_wheels: Dictionary = {}
	for ch in get_children():
		if ch is VehicleWheel3D:
			for sub in ch.get_children():
				if sub is PartSlot:
					used_wheels[ch] = true

	for ch in get_children():
		if ch is PartSlot and (ch as PartSlot).accepted_type == SimplePart.PartType.WHEEL:
			var slot := ch as PartSlot
			var near_w := _find_nearest_free_wheel(slot.get_snap_position(), used_wheels)
			if near_w != null:
				used_wheels[near_w] = true
				slot.reparent(near_w, true)


func _get_rel_tf(node: Node3D, root: Node) -> Transform3D:
	var tf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			tf = (cur as Node3D).transform * tf
		cur = cur.get_parent()
	return tf
