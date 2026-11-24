@tool
extends Node3D
class_name FPSProceduralHands

enum HandMode {
	EMPTY,      # Khali haath (explore / interact)
	HOLD_ITEM,  # Tyre, bottle, ya car part pakadne ka pose
	HOLD_GUN    # Pistol / weapon aim ready pose
}

@export_group("Appearance (Desert Survivor)")
@export var sleeve_color: Color = Color(0.54, 0.40, 0.25)      # Rolled-up desert jacket sleeve
@export var skin_color: Color = Color(0.76, 0.56, 0.42)
@export var glove_color: Color = Color(0.18, 0.16, 0.14)       # Fingerless tactical gloves
@export var show_builtin_pistol: bool = true                   # Apni gun attach karni ho toh OFF kar dein

@export_group("Current Stance & Movement")
@export var hand_mode: HandMode = HandMode.HOLD_GUN
@export var auto_detect_player_speed: bool = true              # Parent CharacterBody3D ki speed se bobbing karega
@export var sway_amount: float = 0.018

@export_group("Editor Animation Test Buttons")
@export var test_fire: bool = false:
	set(v):
		if v:
			test_fire = false
			play_fire()
@export var test_reload: bool = false:
	set(v):
		if v:
			test_reload = false
			play_reload()
@export var test_pick: bool = false:
	set(v):
		if v:
			test_pick = false
			play_pick()
@export var test_drop: bool = false:
	set(v):
		if v:
			test_drop = false
			play_drop()
@export var test_door_open_close: bool = false:
	set(v):
		if v:
			test_door_open_close = false
			play_door_interact()

# Public Anchors (Yahan external gun ya SimplePart attach kar sakte hain)
var right_hand_anchor: Marker3D = null
var left_hand_anchor: Marker3D = null

# Internal Pivots
var _sway_root: Node3D = null
var _arm_r: Node3D = null
var _forearm_r: Node3D = null
var _hand_r: Node3D = null
var _fingers_r: Node3D = null

var _arm_l: Node3D = null
var _forearm_l: Node3D = null
var _hand_l: Node3D = null
var _fingers_l: Node3D = null

# Built-in Pistol Parts
var _pistol_root: Node3D = null
var _pistol_slide: MeshInstance3D = null
var _pistol_mag: MeshInstance3D = null
var _muzzle_flash: MeshInstance3D = null
var _muzzle_light: OmniLight3D = null

# Animation State Timers
var _bob_time: float = 0.0
var _recoil_t: float = 0.0
var _flash_t: float = 0.0
var _action_name: String = ""
var _action_t: float = 0.0
var _action_dur: float = 0.5
var _look_sway_offset: Vector3 = Vector3.ZERO
var _player_body: CharacterBody3D = null


func _ready() -> void:
	_build_fps_rig()
	_find_player_body()


func _find_player_body() -> void:
	var cur: Node = get_parent()
	var hops := 0
	while cur != null and hops < 5:
		if cur is CharacterBody3D:
			_player_body = cur as CharacterBody3D
			return
		cur = cur.get_parent()
		hops += 1


# ==========================================
# 1. PROCEDURAL 3D FPS ARMS, FINGERS & PISTOL BUILDER
# ==========================================

func _mat(col: Color, rough: float = 0.82, metal: float = 0.0, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_pwr > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_pwr
	return m


func _box(sz: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = sz
	return b


func _cyl(rt: float, rb: float, h: float, segs: int = 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = segs
	return c


func _cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 10
	c.rings = 3
	return c


func _add_part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # FPS viewmodel shadow off for clean camera
	parent.add_child(mi)
	return mi


func _build_fps_rig() -> void:
	for ch in get_children():
		ch.queue_free()

	var m_sleeve := _mat(sleeve_color, 0.90)
	var m_skin := _mat(skin_color, 0.72)
	var m_glove := _mat(glove_color, 0.85)
	var m_gun_dark := _mat(Color(0.14, 0.15, 0.17), 0.42, 0.75)
	var m_gun_slide := _mat(Color(0.24, 0.25, 0.28), 0.35, 0.82)
	var m_wood_grip := _mat(Color(0.36, 0.21, 0.12), 0.78)
	var m_watch := _mat(Color(0.10, 0.10, 0.11), 0.35, 0.6)
	var m_flash := _mat(Color(1.0, 0.82, 0.32), 0.2, 0.0, Color(1.0, 0.72, 0.20), 5.0)

	_sway_root = Node3D.new()
	_sway_root.name = "SwayRoot"
	add_child(_sway_root)

	# --- RIGHT ARM & HAND ---
	var r_rig := _build_single_arm(true, m_sleeve, m_skin, m_glove, null)
	_arm_r = r_rig["arm"]
	_forearm_r = r_rig["forearm"]
	_hand_r = r_rig["hand"]
	_fingers_r = r_rig["fingers"]

	right_hand_anchor = Marker3D.new()
	right_hand_anchor.name = "RightHandAnchor"
	right_hand_anchor.position = Vector3(-0.03, 0.01, -0.05)
	_hand_r.add_child(right_hand_anchor)

	# --- LEFT ARM & HAND (With Survival Wristwatch) ---
	var l_rig := _build_single_arm(false, m_sleeve, m_skin, m_glove, m_watch)
	_arm_l = l_rig["arm"]
	_forearm_l = l_rig["forearm"]
	_hand_l = l_rig["hand"]
	_fingers_l = l_rig["fingers"]

	left_hand_anchor = Marker3D.new()
	left_hand_anchor.name = "LeftHandAnchor"
	left_hand_anchor.position = Vector3(0.03, 0.01, -0.05)
	_hand_l.add_child(left_hand_anchor)

	# --- BUILT-IN PROCEDURAL SURVIVAL PISTOL ---
	_build_pistol(right_hand_anchor, m_gun_dark, m_gun_slide, m_wood_grip, m_flash)


func _build_single_arm(is_right: bool, m_sleeve: Material, m_skin: Material, m_glove: Material, m_watch: Material) -> Dictionary:
	var side := 1.0 if is_right else -1.0

	var arm := Node3D.new()
	arm.name = "RightArm" if is_right else "LeftArm"
	arm.position = Vector3(side * 0.24, -0.24, -0.06)
	_sway_root.add_child(arm)

	# Upper Sleeve (pointing forward -Z)
	_add_part(arm, _cap(0.052, 0.26), m_sleeve, Vector3(0.0, 0.0, -0.11), Vector3(90.0, 0.0, 0.0))
	# Rolled sleeve cuff
	_add_part(arm, _cyl(0.056, 0.054, 0.045), m_sleeve, Vector3(0.0, 0.0, -0.22), Vector3(90.0, 0.0, 0.0))

	var forearm := Node3D.new()
	forearm.name = "Forearm"
	forearm.position = Vector3(0.0, 0.0, -0.23)
	arm.add_child(forearm)

	# Forearm skin
	_add_part(forearm, _cap(0.043, 0.25), m_skin, Vector3(0.0, 0.0, -0.12), Vector3(90.0, 0.0, 0.0))

	# Wristwatch on Left Forearm
	if not is_right and m_watch != null:
		_add_part(forearm, _cyl(0.046, 0.046, 0.025), m_watch, Vector3(0.0, 0.0, -0.20), Vector3(90.0, 0.0, 0.0))
		_add_part(forearm, _box(Vector3(0.032, 0.012, 0.032)), m_watch, Vector3(0.0, 0.042, -0.20))

	var hand := Node3D.new()
	hand.name = "Hand"
	hand.position = Vector3(0.0, 0.0, -0.25)
	forearm.add_child(hand)

	# Palm (Tactical fingerless glove)
	_add_part(hand, _box(Vector3(0.036, 0.078, 0.088)), m_glove, Vector3(0.0, 0.0, -0.042))
	# Thumb
	_add_part(hand, _cap(0.013, 0.055), m_skin, Vector3(-side * 0.022, 0.036, -0.048), Vector3(55.0, side * 25.0, 0.0))

	# Articulated Fingers Pivot (Rotates around Y to open/close grip!)
	var fingers := Node3D.new()
	fingers.name = "FingersPivot"
	fingers.position = Vector3(-side * 0.012, 0.0, -0.084)
	hand.add_child(fingers)

	for i in range(4):
		var fy := 0.026 - float(i) * 0.017
		var flen := 0.058 if (i == 1 or i == 2) else 0.048
		# Glove knuckle + exposed fingertip
		_add_part(fingers, _box(Vector3(0.018, 0.013, flen * 0.55)), m_glove, Vector3(0.0, fy, -flen * 0.25))
		_add_part(fingers, _cap(0.007, flen * 0.5), m_skin, Vector3(0.0, fy, -flen * 0.65), Vector3(90.0, 0.0, 0.0))

	return { "arm": arm, "forearm": forearm, "hand": hand, "fingers": fingers }


func _build_pistol(parent: Node3D, m_dark: Material, m_slide: Material, m_grip: Material, m_flash: Material) -> void:
	_pistol_root = Node3D.new()
	_pistol_root.name = "BuiltinSurvivalPistol"
	_pistol_root.position = Vector3(0.0, 0.02, -0.02)
	parent.add_child(_pistol_root)

	# Grip + Frame + Trigger Guard
	_add_part(_pistol_root, _box(Vector3(0.030, 0.095, 0.042)), m_grip, Vector3(0.0, -0.042, 0.018), Vector3(-14.0, 0.0, 0.0))
	_add_part(_pistol_root, _box(Vector3(0.028, 0.024, 0.165)), m_dark, Vector3(0.0, 0.012, -0.045))
	_add_part(_pistol_root, _box(Vector3(0.012, 0.026, 0.036)), m_dark, Vector3(0.0, -0.012, -0.025))

	# Moving Top Slide + Iron Sights
	_pistol_slide = _add_part(_pistol_root, _box(Vector3(0.030, 0.028, 0.172)), m_slide, Vector3(0.0, 0.034, -0.046))
	_add_part(_pistol_slide, _box(Vector3(0.006, 0.008, 0.010)), m_dark, Vector3(0.0, 0.017, -0.076))
	_add_part(_pistol_slide, _box(Vector3(0.014, 0.008, 0.008)), m_dark, Vector3(0.0, 0.017, 0.075))

	# Removable Magazine (Animates during reload!)
	_pistol_mag = _add_part(_pistol_root, _box(Vector3(0.022, 0.085, 0.032)), m_dark, Vector3(0.0, -0.045, 0.019), Vector3(-14.0, 0.0, 0.0))

	# Muzzle Flash + Light
	_muzzle_flash = _add_part(_pistol_root, _box(Vector3(0.07, 0.07, 0.09)), m_flash, Vector3(0.0, 0.034, -0.17), Vector3(0.0, 0.0, 45.0))
	_muzzle_flash.visible = false

	_muzzle_light = OmniLight3D.new()
	_muzzle_light.position = Vector3(0.0, 0.04, -0.22)
	_muzzle_light.light_color = Color(1.0, 0.78, 0.30)
	_muzzle_light.light_energy = 3.2
	_muzzle_light.omni_range = 7.0
	_muzzle_light.shadow_enabled = false
	_muzzle_light.visible = false
	_pistol_root.add_child(_muzzle_light)


# ==========================================
# 2. PUBLIC ANIMATION TRIGGER FUNCTIONS
# ==========================================

func play_fire() -> void:
	_recoil_t = 1.0
	_flash_t = 0.055
	if is_instance_valid(_muzzle_flash): _muzzle_flash.visible = true
	if is_instance_valid(_muzzle_light): _muzzle_light.visible = true


func play_reload() -> void:
	if _action_name == "reload":
		return
	_action_name = "reload"
	_action_t = 0.0
	_action_dur = 1.35


func play_pick() -> void:
	_action_name = "pick"
	_action_t = 0.0
	_action_dur = 0.44


func play_drop() -> void:
	_action_name = "drop"
	_action_t = 0.0
	_action_dur = 0.36


func play_door_interact() -> void:
	_action_name = "door"
	_action_t = 0.0
	_action_dur = 0.56


# Player camera rotation delta se realistic hand inertia sway ke liye call karein
func add_look_sway(look_delta: Vector2) -> void:
	_look_sway_offset.x = clampf(_look_sway_offset.x - look_delta.x * sway_amount * 0.015, -0.045, 0.045)
	_look_sway_offset.y = clampf(_look_sway_offset.y + look_delta.y * sway_amount * 0.015, -0.045, 0.045)


# ==========================================
# 3. REAL-TIME PROCEDURAL ANIMATION ENGINE
# ==========================================

func _process(delta: float) -> void:
	if not is_instance_valid(_arm_r) or not is_instance_valid(_arm_l):
		return

	if is_instance_valid(_pistol_root):
		_pistol_root.visible = show_builtin_pistol and (hand_mode == HandMode.HOLD_GUN)

	# 1. Muzzle Flash & Recoil Decay
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			if is_instance_valid(_muzzle_flash): _muzzle_flash.visible = false
			if is_instance_valid(_muzzle_light): _muzzle_light.visible = false

	_recoil_t = move_toward(_recoil_t, 0.0, delta * 6.8)
	if is_instance_valid(_pistol_slide):
		_pistol_slide.position.z = lerpf(-0.046, 0.008, _recoil_t)

	# 2. Walk / Run Bobbing + Camera Sway
	var speed := 0.0
	if not Engine.is_editor_hint() and auto_detect_player_speed and is_instance_valid(_player_body):
		speed = Vector2(_player_body.velocity.x, _player_body.velocity.z).length()

	var bob_freq := 1.8 if speed < 0.2 else (9.5 if speed < 4.5 else 13.5)
	var bob_amp := 0.004 if speed < 0.2 else (0.016 if speed < 4.5 else 0.028)
	_bob_time += delta * bob_freq

	_look_sway_offset = _look_sway_offset.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
	var bob_vec := Vector3(cos(_bob_time * 0.5) * bob_amp, absf(sin(_bob_time)) * -bob_amp, 0.0)
	_sway_root.position = _sway_root.position.lerp(bob_vec + _look_sway_offset, clampf(delta * 14.0, 0.0, 1.0))

	# 3. Base Target Poses (Stance)
	var r_pos := Vector3(0.24, -0.25, -0.06)
	var r_rot := Vector3.ZERO
	var r_grip := 0.25 # 0 = open hand, 1.35 = closed fist/grip

	var l_pos := Vector3(-0.24, -0.26, -0.06)
	var l_rot := Vector3.ZERO
	var l_grip := 0.25

	match hand_mode:
		HandMode.EMPTY:
			r_pos = Vector3(0.24, -0.28, -0.02)
			r_rot = Vector3(-0.18, 0.08, -0.08)
			r_grip = 0.30
			l_pos = Vector3(-0.24, -0.28, -0.02)
			l_rot = Vector3(-0.18, -0.08, 0.08)
			l_grip = 0.30

		HandMode.HOLD_ITEM:
			# Right hand holding item neatly in lower-right view
			r_pos = Vector3(0.21, -0.20, -0.14)
			r_rot = Vector3(0.22, 0.16, 0.05)
			r_grip = 1.25
			l_pos = Vector3(-0.25, -0.29, -0.02)
			l_rot = Vector3(-0.22, -0.08, 0.08)
			l_grip = 0.25

		HandMode.HOLD_GUN:
			# Two-handed tactical aim stance
			r_pos = Vector3(0.15, -0.17, -0.16)
			r_rot = Vector3(0.06, 0.14, 0.0)
			r_grip = 1.32
			l_pos = Vector3(-0.11, -0.19, -0.18)
			l_rot = Vector3(0.10, -0.44, -0.18)
			l_grip = 1.25

	# Apply Recoil Kick on Top of Stance
	if _recoil_t > 0.001:
		r_pos += Vector3(0.0, 0.024 * _recoil_t, 0.065 * _recoil_t)
		r_rot += Vector3(0.28 * _recoil_t, 0.0, -0.06 * _recoil_t)
		if hand_mode == HandMode.HOLD_GUN:
			l_pos += Vector3(0.0, 0.018 * _recoil_t, 0.05 * _recoil_t)
			l_rot += Vector3(0.22 * _recoil_t, 0.0, 0.0)

	# 4. Active One-Shot Action Override (Reload / Pick / Drop / Door)
	if _action_name != "":
		_action_t += delta
		var p := clampf(_action_t / _action_dur, 0.0, 1.0)

		match _action_name:
			"reload":
				# Gun tilts up-left; Left hand drops mag & slaps new one in
				var tilt := sin(p * PI)
				r_pos += Vector3(-0.04 * tilt, 0.05 * tilt, 0.03 * tilt)
				r_rot += Vector3(0.32 * tilt, 0.22 * tilt, -0.42 * tilt)

				if p < 0.35:
					# Left hand drops down with old mag
					var t1 := p / 0.35
					l_pos = l_pos.lerp(Vector3(-0.18, -0.38, -0.05), t1)
					l_rot = l_rot.lerp(Vector3(-0.45, -0.15, 0.0), t1)
					l_grip = 0.2
					if is_instance_valid(_pistol_mag):
						_pistol_mag.position.y = lerpf(-0.045, -0.22, t1)
				elif p < 0.72:
					# Left hand brings new mag up into pistol grip
					var t2 := (p - 0.35) / 0.37
					l_pos = Vector3(-0.18, -0.38, -0.05).lerp(Vector3(-0.09, -0.15, -0.16), t2)
					l_rot = Vector3(-0.45, -0.15, 0.0).lerp(Vector3(0.18, -0.46, -0.20), t2)
					l_grip = 1.2
					if is_instance_valid(_pistol_mag):
						_pistol_mag.position.y = lerpf(-0.22, -0.045, t2)
				else:
					# Left hand racks top slide & returns
					var t3 := (p - 0.72) / 0.28
					var rack := sin(t3 * PI)
					l_pos += Vector3(0.02 * rack, 0.05 * rack, 0.05 * rack)
					if is_instance_valid(_pistol_slide):
						_pistol_slide.position.z = lerpf(-0.046, 0.006, rack)

			"pick":
				# Reach forward-down -> grab -> pull back
				var reach := sin(p * PI)
				r_pos = r_pos.lerp(Vector3(0.06, -0.16, -0.34), reach)
				r_rot = r_rot.lerp(Vector3(-0.14, 0.24, 0.12), reach)
				r_grip = 0.15 if p < 0.48 else 1.32

			"drop":
				# Push forward -> open fingers -> return
				var push := sin(p * PI)
				r_pos = r_pos.lerp(Vector3(0.10, -0.18, -0.32), push)
				r_rot = r_rot.lerp(Vector3(-0.08, 0.20, 0.0), push)
				r_grip = 1.25 if p < 0.35 else 0.10

			"door":
				# Reach center crosshair -> twist wrist to turn handle -> pull/push
				var reach := sin(p * PI)
				var twist := sin(clampf((p - 0.25) / 0.5, 0.0, 1.0) * PI)
				r_pos = r_pos.lerp(Vector3(0.02, -0.12, -0.36), reach)
				r_rot = r_rot.lerp(Vector3(0.08, 0.28, -0.65 * twist), reach)
				r_grip = 0.20 if (p < 0.22 or p > 0.78) else 1.35

		if p >= 1.0:
			_action_name = ""
			if is_instance_valid(_pistol_mag):
				_pistol_mag.position.y = -0.045

	# 5. Smoothly Apply Transforms & Finger Grip Angles
	var lerp_w := clampf(delta * 18.0, 0.0, 1.0)
	_arm_r.position = _arm_r.position.lerp(r_pos, lerp_w)
	_arm_r.rotation = _arm_r.rotation.lerp(r_rot, lerp_w)
	_fingers_r.rotation.y = lerpf(_fingers_r.rotation.y, r_grip, lerp_w)

	_arm_l.position = _arm_l.position.lerp(l_pos, lerp_w)
	_arm_l.rotation = _arm_l.rotation.lerp(l_rot, lerp_w)
	_fingers_l.rotation.y = lerpf(_fingers_l.rotation.y, -l_grip, lerp_w)
