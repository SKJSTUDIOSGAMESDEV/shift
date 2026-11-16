extends VehicleBody3D
class_name SimpleVehicle

@export_group("Driving")
@export var max_engine_force: float = 850.0
@export var max_brake_force: float = 40.0
@export var max_steering: float = 0.42
@export var max_speed_kmh: float = 100.0
@export var invert_throttle: bool = false

@export_group("Camera Drag")
@export var cam_drag_sensitivity: float = 0.005
@export var auto_center_cam: bool = false
@export var auto_center_delay: float = 2.0

@export_group("Controls (FB / LR InputMap Actions)")
@export var action_forward: String = "F"
@export var action_back: String = "B"
@export var action_left: String = "L"
@export var action_right: String = "R"
@export var action_brake: String = "brake"
@export var action_exit: String = "exit"
@export var action_camera: String = "camera"

@export_group("Physics Anti-Dance Fix")
@export var auto_fix_physics: bool = true
@export var vehicle_mass: float = 180.0
@export var center_of_mass_offset: Vector3 = Vector3(0.0, -0.35, 0.0)
@export var suspension_stiffness: float = 28.0
@export var suspension_damping_comp: float = 2.6
@export var suspension_damping_relax: float = 3.2
@export var wheel_roll_influence: float = 0.1

@export_group("Part Spawn & Limits")
@export var enable_part_spawn: bool = true
@export var spawn_all_parts_loose: bool = false
@export var min_missing_parts: int = 2
@export var max_missing_parts: int = 6
@export var allow_missing_wheels: bool = true
@export var spawn_min_dist: float = 4.5
@export var spawn_max_dist: float = 14.0
@export var spawn_height_offset: float = 0.65
@export_range(0.0, 100.0) var min_part_condition: float = 25.0
@export_range(0.0, 100.0) var max_part_condition: float = 100.0

@export_group("Wear & Crash Damage")
@export var tyre_wear_per_100m: float = 1.8
@export var crash_damage_threshold: float = 8.5
@export var part_flyoff_threshold: float = 16.0

@onready var fps_cam: Camera3D = get_node_or_null("FPS")
@onready var tps_arm: SpringArm3D = get_node_or_null("SpringArm3D")
@onready var tps_cam: Camera3D = get_node_or_null("SpringArm3D/TPS")
@onready var exit_point: Marker3D = get_node_or_null("ExitPoint")
@onready var ui: Control = get_node_or_null("UI")
@onready var idle_sfx = get_node_or_null("idle")
@onready var throttle_sfx = get_node_or_null("throttle")

var driver: CharacterBody3D = null
var is_occupied: bool = false
var is_tps: bool = false

var all_slots: Array[PartSlot] = []
var wheel_slots: Dictionary = {}
var wheel_defaults: Dictionary = {}
var engine_slot: PartSlot = null

var active_power_mult: float = 1.0
var can_run_engine: bool = true
var active_wheels: int = 0
var flat_wheels: int = 0

var _prev_vel: Vector3 = Vector3.ZERO
var _grace_timer: float = 1.0
var _crash_cd: float = 0.0

# Camera drag state
var _fps_base_rot: Vector3 = Vector3.ZERO
var _tps_base_rot: Vector3 = Vector3.ZERO
var _look_yaw: float = 0.0
var _look_pitch: float = 0.0
var _look_idle_timer: float = 0.0

# Mobile UI button states (FB / LR / Brake)
var _btn_f: bool = false
var _btn_b: bool = false
var _btn_l: bool = false
var _btn_r: bool = false
var _btn_brake: bool = false
var _mobile_throttle: float = 0.0
var _mobile_brake: float = 0.0
var _mobile_steer: float = 0.0


func _ready() -> void:
	_auto_create_slots()
	add_to_group("vehicle")
	if ui:
		ui.hide()

	if fps_cam:
		_fps_base_rot = fps_cam.rotation
	if tps_arm:
		_tps_base_rot = tps_arm.rotation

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
				w.suspension_max_force = maxf(w.suspension_max_force, vehicle_mass * 30.0)
				if w.wheel_friction_slip < 1.5:
					w.wheel_friction_slip = 2.8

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

	# Agar editor mein kisi bhi wheel par use_as_traction ON nahi tha, toh sab par ON kar do
	if not any_traction:
		for w: VehicleWheel3D in wheel_defaults.keys():
			w.use_as_traction = true
			wheel_defaults[w]["traction"] = true

	for node in find_children("*", "PartSlot", true, false):
		var slot := node as PartSlot
		all_slots.append(slot)
		slot.part_changed.connect(_refresh_parts)
		if slot.accepted_type == SimplePart.PartType.ENGINE:
			engine_slot = slot

	if enable_part_spawn:
		call_deferred("_spawn_loose_parts")
	else:
		_refresh_parts()


func _apply_stable_physics() -> void:
	mass = vehicle_mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = center_of_mass_offset
	linear_damp = 0.05
	angular_damp = 0.65
	can_sleep = false


# ==========================================
# PART SPAWN & LIMITS (INSPECTOR CONTROLLED)
# ==========================================

func _spawn_loose_parts() -> void:
	var world_root := get_parent() if get_parent() else get_tree().current_scene
	if world_root == null:
		_refresh_parts()
		return

	var min_c := minf(min_part_condition, max_part_condition)
	var max_c := maxf(min_part_condition, max_part_condition)

	var eligible_slots: Array[PartSlot] = []
	for slot in all_slots:
		if not is_instance_valid(slot.mounted_part):
			continue
		slot.mounted_part.condition = randf_range(min_c, max_c)

		var is_wheel_slot := slot.accepted_type == SimplePart.PartType.WHEEL
		if is_wheel_slot and not allow_missing_wheels:
			continue
		eligible_slots.append(slot)

	eligible_slots.shuffle()

	var spawn_count := 0
	if spawn_all_parts_loose:
		spawn_count = eligible_slots.size()
		if max_missing_parts > 0:
			spawn_count = mini(spawn_count, max_missing_parts)
	else:
		var low := clampi(min_missing_parts, 0, eligible_slots.size())
		var high := clampi(max_missing_parts, low, eligible_slots.size())
		spawn_count = randi_range(low, high)

	var space := get_world_3d().direct_space_state
	var min_d := maxf(2.5, spawn_min_dist)
	var max_d := maxf(min_d + 1.0, spawn_max_dist)

	for i in range(spawn_count):
		var slot: PartSlot = eligible_slots[i]
		var part := slot.detach(world_root)
		if not is_instance_valid(part):
			continue

		var angle := randf() * TAU
		var dist := randf_range(min_d, max_d)
		var probe := global_position + Vector3(cos(angle) * dist, 15.0, sin(angle) * dist)
		var ground_y := global_position.y

		if space != null:
			var q := PhysicsRayQueryParameters3D.create(probe, probe + Vector3(0.0, -50.0, 0.0))
			q.exclude = [get_rid(), part.get_rid()]
			var hit := space.intersect_ray(q)
			if not hit.is_empty():
				ground_y = (hit["position"] as Vector3).y

		var target_tf := Transform3D(
			Basis.from_euler(Vector3(0.0, randf() * TAU, 0.0)),
			Vector3(probe.x, ground_y + spawn_height_offset, probe.z)
		)
		part.global_transform = target_tf
		PhysicsServer3D.body_set_state(part.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target_tf)
		part.linear_velocity = Vector3.ZERO
		part.angular_velocity = Vector3.ZERO

	_refresh_parts()


func _refresh_parts() -> void:
	active_wheels = 0
	flat_wheels = 0

	for w: VehicleWheel3D in wheel_defaults.keys():
		var def: Dictionary = wheel_defaults[w]
		var slot: PartSlot = wheel_slots.get(w, null)
		if slot == null:
			active_wheels += 1
			continue

		var part := slot.mounted_part
		if not is_instance_valid(part):
			w.wheel_radius = maxf(float(def["radius"]) * 0.25, 0.08)
			w.wheel_rest_length = float(def["rest"]) * 0.25
			w.suspension_stiffness = float(def["stiffness"]) * 0.35
			w.wheel_friction_slip = 0.25
			w.use_as_traction = false
		elif part.condition <= 0.1:
			flat_wheels += 1
			active_wheels += 1
			w.wheel_radius = float(def["radius"]) * 0.72
			w.wheel_rest_length = float(def["rest"]) * 0.65
			w.suspension_stiffness = float(def["stiffness"]) * 0.75
			w.wheel_friction_slip = float(def["grip"]) * 0.45
			w.use_as_traction = bool(def["traction"])
		else:
			active_wheels += 1
			var cond_mult := lerpf(0.65, 1.0, part.condition / 100.0)
			w.wheel_radius = float(def["radius"])
			w.wheel_rest_length = float(def["rest"])
			w.suspension_stiffness = float(def["stiffness"])
			w.wheel_friction_slip = float(def["grip"]) * cond_mult
			w.use_as_traction = bool(def["traction"])

	if engine_slot != null:
		var eng := engine_slot.mounted_part
		if not is_instance_valid(eng) or eng.condition <= 0.1:
			can_run_engine = false
			active_power_mult = 0.0
		else:
			can_run_engine = true
			active_power_mult = lerpf(0.5, 1.0, eng.condition / 100.0)
	else:
		can_run_engine = true
		active_power_mult = 1.0


# ==========================================
# MAIN PHYSICS, ANTI-DANCE & DRIVING (FB / LR)
# ==========================================

func _physics_process(delta: float) -> void:
	if _grace_timer > 0.0:
		_grace_timer -= delta
		linear_velocity *= 0.9
		angular_velocity *= 0.85
		_prev_vel = linear_velocity
		return

	if _crash_cd > 0.0:
		_crash_cd -= delta

	var speed_ms := linear_velocity.length()
	var speed_kmh := speed_ms * 3.6

	_handle_crash()
	_update_driving(delta, speed_ms, speed_kmh)
	_update_tyre_wear(delta, speed_ms)
	_update_audio(speed_kmh)
	_update_camera_auto_center(delta)

	_prev_vel = linear_velocity


func _read_fb_lr_inputs() -> Vector3:
	# 1. Forward / Back (FB)
	var f_val := 1.0 if _btn_f else 0.0
	var b_val := 1.0 if _btn_b else 0.0
	if f_val == 0.0:
		f_val = _action_strength_any([action_forward, "F", "f", "forward", "ui_up"])
		if f_val == 0.0 and Input.is_key_pressed(KEY_W): f_val = 1.0
	if b_val == 0.0:
		b_val = _action_strength_any([action_back, "B", "b", "back", "ui_down"])
		if b_val == 0.0 and Input.is_key_pressed(KEY_S): b_val = 1.0

	var thr := f_val - b_val
	if absf(thr) < 0.01:
		thr = _mobile_throttle

	# 2. Left / Right (LR)
	var l_val := 1.0 if _btn_l else 0.0
	var r_val := 1.0 if _btn_r else 0.0
	if l_val == 0.0:
		l_val = _action_strength_any([action_left, "L", "l", "left", "ui_left"])
		if l_val == 0.0 and Input.is_key_pressed(KEY_A): l_val = 1.0
	if r_val == 0.0:
		r_val = _action_strength_any([action_right, "R", "r", "right", "ui_right"])
		if r_val == 0.0 and Input.is_key_pressed(KEY_D): r_val = 1.0

	var str_in := l_val - r_val
	if absf(str_in) < 0.01:
		str_in = _mobile_steer

	# 3. Brake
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
		engine_force = 0.0
		brake = max_brake_force * 0.6
		steering = lerpf(steering, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		if speed_ms < 0.35:
			linear_velocity = linear_velocity.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
			angular_velocity = angular_velocity.lerp(Vector3.ZERO, clampf(delta * 12.0, 0.0, 1.0))
		return

	var inp := _read_fb_lr_inputs()
	var thr := inp.x
	var brk := inp.y
	var str_in := inp.z

	if invert_throttle:
		thr = -thr

	if absf(thr) > 0.05:
		sleeping = false

	steering = lerpf(steering, str_in * max_steering, clampf(delta * 7.5, 0.0, 1.0))

	var top_speed := max_speed_kmh * (0.55 if flat_wheels > 0 else 1.0)
	if can_run_engine and active_wheels > 0 and speed_kmh < top_speed:
		engine_force = thr * max_engine_force * active_power_mult
	else:
		engine_force = 0.0

	if brk > 0.05:
		brake = brk * max_brake_force
	elif absf(thr) < 0.05:
		brake = 3.0
		if speed_ms < 0.2:
			linear_velocity = linear_velocity.lerp(Vector3.ZERO, clampf(delta * 8.0, 0.0, 1.0))
			angular_velocity = angular_velocity.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
	else:
		brake = 0.0


func _update_tyre_wear(delta: float, speed_ms: float) -> void:
	if speed_ms < 0.8 or wheel_slots.is_empty():
		return
	var wear := (speed_ms * delta / 100.0) * tyre_wear_per_100m
	var need_refresh := false
	for w: VehicleWheel3D in wheel_slots.keys():
		if not w.is_in_contact():
			continue
		var part: SimplePart = (wheel_slots[w] as PartSlot).mounted_part
		if is_instance_valid(part) and part.condition > 0.0:
			part.take_damage(wear)
			if part.condition <= 0.1:
				need_refresh = true
	if need_refresh:
		_refresh_parts()


func _handle_crash() -> void:
	if _crash_cd > 0.0:
		return
	var impact := (linear_velocity - _prev_vel).length()
	if impact < crash_damage_threshold:
		return

	_crash_cd = 0.7
	var mounted_slots: Array[PartSlot] = []
	for slot in all_slots:
		if is_instance_valid(slot.mounted_part):
			mounted_slots.append(slot)

	if mounted_slots.is_empty():
		return

	var hit_slot: PartSlot = mounted_slots.pick_random()
	var part := hit_slot.mounted_part
	part.take_damage(impact * 2.5)

	if impact >= part_flyoff_threshold or part.condition <= 0.1:
		var world_root := get_parent() if get_parent() else get_tree().current_scene
		var eject := Vector3(randf_range(-3.0, 3.0), 3.0, randf_range(-3.0, 3.0))
		hit_slot.detach(world_root, eject)
	else:
		_refresh_parts()


func _update_audio(speed_kmh: float) -> void:
	if not is_occupied or not can_run_engine:
		if idle_sfx and idle_sfx.playing: idle_sfx.stop()
		if throttle_sfx and throttle_sfx.playing: throttle_sfx.stop()
		return

	var ratio := clampf(speed_kmh / maxf(max_speed_kmh, 1.0), 0.0, 1.0)
	if idle_sfx:
		if not idle_sfx.playing: idle_sfx.play()
		idle_sfx.pitch_scale = 0.95 + ratio * 0.4
	if throttle_sfx:
		if absf(engine_force) > 20.0:
			if not throttle_sfx.playing: throttle_sfx.play()
			throttle_sfx.pitch_scale = 0.85 + ratio * 0.6
		elif throttle_sfx.playing:
			throttle_sfx.stop()


# ==========================================
# CAMERA DRAG (InputEventScreenDrag)
# ==========================================

func _unhandled_input(event: InputEvent) -> void:
	if not is_occupied:
		return

	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_look_yaw -= sd.relative.x * cam_drag_sensitivity
		_look_pitch -= sd.relative.y * cam_drag_sensitivity
		if is_tps:
			_look_pitch = clampf(_look_pitch, deg_to_rad(-45.0), deg_to_rad(25.0))
		else:
			_look_yaw = clampf(_look_yaw, deg_to_rad(-110.0), deg_to_rad(110.0))
			_look_pitch = clampf(_look_pitch, deg_to_rad(-45.0), deg_to_rad(55.0))
		_look_idle_timer = 0.0
		_apply_camera_look()
		return

	if action_camera != "" and InputMap.has_action(action_camera) and event.is_action_pressed(action_camera):
		toggle_camera()
	elif action_exit != "" and InputMap.has_action(action_exit) and event.is_action_pressed(action_exit):
		exit_vehicle()
	elif event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_C:
			toggle_camera()
		elif (event as InputEventKey).keycode == KEY_E:
			exit_vehicle()


func _update_camera_auto_center(delta: float) -> void:
	if not is_occupied or not auto_center_cam:
		return
	_look_idle_timer += delta
	if _look_idle_timer >= auto_center_delay:
		_look_yaw = lerpf(_look_yaw, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		_look_pitch = lerpf(_look_pitch, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		_apply_camera_look()


func _apply_camera_look() -> void:
	if is_tps and tps_arm:
		tps_arm.rotation = Vector3(
			_tps_base_rot.x + _look_pitch,
			_tps_base_rot.y + _look_yaw,
			_tps_base_rot.z
		)
	elif fps_cam:
		fps_cam.rotation = Vector3(
			_fps_base_rot.x + _look_pitch,
			_fps_base_rot.y + _look_yaw,
			_fps_base_rot.z
		)


# ==========================================
# ENTER / EXIT (ANTI-FLING FIX) & MOBILE BUTTONS
# ==========================================

func enter_vehicle(player: CharacterBody3D) -> void:
	if is_occupied or not is_instance_valid(player):
		return
	driver = player
	is_occupied = true
	sleeping = false
	_look_yaw = 0.0
	_look_pitch = 0.0
	if player.has_method("enter_vehicle_mode"):
		player.enter_vehicle_mode()
	player.hide()
	if ui:
		ui.show()
	is_tps = false
	_apply_camera()
	_apply_camera_look()


func exit_vehicle() -> void:
	if not is_occupied:
		return
	is_occupied = false
	engine_force = 0.0
	brake = max_brake_force
	_btn_f = false
	_btn_b = false
	_btn_l = false
	_btn_r = false
	_btn_brake = false
	_mobile_throttle = 0.0
	_mobile_brake = 0.0
	_mobile_steer = 0.0

	if ui: ui.hide()
	if fps_cam: fps_cam.current = false
	if tps_cam: tps_cam.current = false

	var exiting_driver := driver
	driver = null

	if is_instance_valid(exiting_driver):
		# Anti-fling fix: 0.6s tak Van aur Player ke beech collision band rakho
		add_collision_exception_with(exiting_driver)
		exiting_driver.add_collision_exception_with(self)

		if exit_point:
			exiting_driver.global_position = exit_point.global_position
		else:
			exiting_driver.global_position = global_position + (-global_basis.x * 2.6) + Vector3.UP * 0.8

		exiting_driver.rotation = Vector3(0.0, global_rotation.y, 0.0)
		exiting_driver.show()
		if exiting_driver.has_method("exit_vehicle_mode"):
			exiting_driver.exit_vehicle_mode()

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
	_apply_camera_look()


func _apply_camera() -> void:
	if is_tps and tps_cam:
		tps_cam.current = true
		if fps_cam: fps_cam.current = false
	elif fps_cam:
		fps_cam.current = true
		if tps_cam: tps_cam.current = false


# Mobile Button signals (FB / LR / Brake / Camera / Exit)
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
# AUTO SLOT GENERATOR
# ==========================================

func _auto_create_slots() -> void:
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.albedo_color = Color(0.15, 1.0, 0.3, 0.4)
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var containers: Array[Node] = [self]
	for ch in get_children():
		if ch is VehicleWheel3D:
			containers.append(ch)

	for container in containers:
		for child in container.get_children():
			if child is SimplePart:
				var part := child as SimplePart
				var slot := PartSlot.new()
				slot.name = "Slot_" + part.name
				slot.accepted_type = part.part_type
				slot.transform = part.transform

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
				container.add_child(slot)
				slot.attach(part)


func _get_rel_tf(node: Node3D, root: Node) -> Transform3D:
	var tf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			tf = (cur as Node3D).transform * tf
		cur = cur.get_parent()
	return tf
