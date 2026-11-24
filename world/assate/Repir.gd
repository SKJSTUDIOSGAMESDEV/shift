extends Node3D
class_name MechanicRepairStation

@export_group("Mechanic Bay Settings")
@export var vehicle_detect_radius: float = 8.5
@export var player_interact_radius: float = 4.5
@export var auto_build_visuals: bool = true

@export_group("Repair Prices & Condition Boost")
@export var price_basic: int = 500
@export var add_cond_basic: float = 25.0

@export var price_pro: int = 1500
@export var add_cond_pro: float = 50.0

@export var price_full: int = 2000
@export var add_cond_full: float = 100.0 # Full 100% Restore

var _bay_marker: Node3D = null
var _mech_npc: Node3D = null
var _mech_arm_r: Node3D = null
var _hud_layer: CanvasLayer = null
var _prompt_btn: Button = null
var _menu_panel: PanelContainer = null
var _status_lbl: Label = null
var _veh_info_lbl: Label = null
var _work_anim_t: float = 0.0


func _ready() -> void:
	if auto_build_visuals:
		_build_inbuilt_mechanic_and_bay()
	_build_mechanic_ui()


# ==========================================
# 1. INBUILT 3D MECHANIC & SERVICE BAY BUILDER
# ==========================================
func _mat(col: Color, rough: float = 0.65, metal: float = 0.15, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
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
	c.radial_segments = 12
	return c


func _build_inbuilt_mechanic_and_bay() -> void:
	var m_asphalt := _mat(Color(0.14, 0.15, 0.17), 0.90)
	var m_yellow := _mat(Color(0.95, 0.74, 0.12), 0.50, 0.1, Color(0.95, 0.74, 0.12), 0.4)
	var m_blue_suit := _mat(Color(0.12, 0.28, 0.56), 0.75)
	var m_skin := _mat(Color(0.76, 0.55, 0.40), 0.70)
	var m_cap := _mat(Color(0.82, 0.16, 0.14), 0.60)
	var m_boots := _mat(Color(0.10, 0.10, 0.12), 0.80)
	var m_wrench := _mat(Color(0.75, 0.78, 0.82), 0.25, 0.90)
	var m_red_box := _mat(Color(0.78, 0.14, 0.12), 0.45, 0.45)

	# Vehicle Parking Service Bay (Aage ki taraf Z = +3.2m par)
	_bay_marker = Node3D.new()
	_bay_marker.name = "VehicleServiceBay"
	_bay_marker.position = Vector3(0.0, 0.0, 3.2)
	add_child(_bay_marker)

	_part(_bay_marker, _box(Vector3(3.6, 0.04, 5.4)), m_asphalt, Vector3(0.0, 0.02, 0.0))
	_part(_bay_marker, _box(Vector3(0.14, 0.05, 5.4)), m_yellow, Vector3(-1.75, 0.025, 0.0))
	_part(_bay_marker, _box(Vector3(0.14, 0.05, 5.4)), m_yellow, Vector3(1.75, 0.025, 0.0))
	_part(_bay_marker, _box(Vector3(3.6, 0.05, 0.14)), m_yellow, Vector3(0.0, 0.025, 2.65))
	_part(_bay_marker, _box(Vector3(3.6, 0.05, 0.14)), m_yellow, Vector3(0.0, 0.025, -2.65))

	# Mechanic Red Tool Cabinet & Signboard
	var kiosk := Node3D.new()
	kiosk.position = Vector3(-1.35, 0.0, 0.0)
	add_child(kiosk)
	_part(kiosk, _box(Vector3(0.85, 1.05, 0.55)), m_red_box, Vector3(0.0, 0.525, 0.0))
	_part(kiosk, _cyl(0.04, 0.04, 2.3), m_wrench, Vector3(-0.35, 1.15, -0.2))
	_part(kiosk, _box(Vector3(1.35, 0.42, 0.08)), m_blue_suit, Vector3(0.25, 2.15, -0.2))

	var lbl3d := Label3D.new()
	lbl3d.text = "🔧 SKJ AUTO MECHANIC\nPARK CAR IN BAY"
	lbl3d.font_size = 28
	lbl3d.modulate = Color(1.0, 0.88, 0.35)
	lbl3d.position = Vector3(0.25, 2.15, -0.14)
	kiosk.add_child(lbl3d)

	# 3D Mechanic NPC Character
	_mech_npc = Node3D.new()
	_mech_npc.name = "MechanicNPC"
	_mech_npc.position = Vector3(0.0, 0.0, 0.0)
	add_child(_mech_npc)

	# Legs & Boots
	_part(_mech_npc, _cyl(0.09, 0.08, 0.82), m_blue_suit, Vector3(-0.12, 0.44, 0.0))
	_part(_mech_npc, _cyl(0.09, 0.08, 0.82), m_blue_suit, Vector3(0.12, 0.44, 0.0))
	_part(_mech_npc, _box(Vector3(0.12, 0.10, 0.22)), m_boots, Vector3(-0.12, 0.05, 0.04))
	_part(_mech_npc, _box(Vector3(0.12, 0.10, 0.22)), m_boots, Vector3(0.12, 0.05, 0.04))

	# Torso & Head + Cap
	_part(_mech_npc, _box(Vector3(0.42, 0.56, 0.24)), m_blue_suit, Vector3(0.0, 1.12, 0.0))
	var head_sph := SphereMesh.new(); head_sph.radius = 0.13; head_sph.height = 0.26
	_part(_mech_npc, head_sph, m_skin, Vector3(0.0, 1.54, 0.0))
	_part(_mech_npc, _cyl(0.135, 0.135, 0.08), m_cap, Vector3(0.0, 1.63, 0.0))
	_part(_mech_npc, _box(Vector3(0.16, 0.02, 0.12)), m_cap, Vector3(0.0, 1.60, 0.12))

	# Left Arm
	_part(_mech_npc, _cyl(0.06, 0.055, 0.52), m_blue_suit, Vector3(-0.27, 1.12, 0.0), Vector3(0.0, 0.0, 8.0))

	# Right Arm with Spanner/Wrench
	_mech_arm_r = Node3D.new()
	_mech_arm_r.position = Vector3(0.27, 1.34, 0.0)
	_mech_npc.add_child(_mech_arm_r)
	_part(_mech_arm_r, _cyl(0.06, 0.055, 0.52), m_blue_suit, Vector3(0.0, -0.22, 0.06), Vector3(-25.0, 0.0, -6.0))
	_part(_mech_arm_r, _box(Vector3(0.03, 0.02, 0.34)), m_wrench, Vector3(0.02, -0.44, 0.24), Vector3(-15.0, 0.0, 0.0))

	# Static Collider taaki Player interact / raycast kar sake
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	var col := CollisionShape3D.new()
	var cap_shape := CapsuleShape3D.new()
	cap_shape.radius = 0.45
	cap_shape.height = 1.8
	col.shape = cap_shape
	col.position = Vector3(0.0, 0.9, 0.0)
	sb.add_child(col)
	_mech_npc.add_child(sb)


# ==========================================
# 2. INBUILT MECHANIC REPAIR MENU UI
# ==========================================
func _style(bg: Color, border: Color, rad: int = 10, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _btn(txt: String, bg: Color, bd: Color, fsz: int, parent: Node) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.add_theme_font_size_override("font_size", fsz)
	b.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	var st := _style(bg, bd, 8, 2)
	var st_p := _style(bg.lightened(0.20), Color(0.45, 1.0, 0.65), 8, 2)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st_p)
	parent.add_child(b)
	return b


func _build_mechanic_ui() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "MechanicRepairHUDLayer"
	_hud_layer.layer = 125
	add_child(_hud_layer)

	# Prompt button jab player mechanic ke paas aaye
	_prompt_btn = _btn("🔧 TALK TO MECHANIC", Color(0.10, 0.28, 0.45, 0.95), Color(0.35, 0.88, 1.0), 13, _hud_layer)
	_prompt_btn.anchor_left = 0.5
	_prompt_btn.anchor_right = 0.5
	_prompt_btn.anchor_top = 0.68
	_prompt_btn.anchor_bottom = 0.68
	_prompt_btn.offset_left = -115.0
	_prompt_btn.offset_right = 115.0
	_prompt_btn.offset_top = -22.0
	_prompt_btn.offset_bottom = 22.0
	_prompt_btn.visible = false
	_prompt_btn.pressed.connect(_open_mechanic_menu)

	# Center Mechanic Repair Card
	_menu_panel = PanelContainer.new()
	_menu_panel.anchor_left = 0.5
	_menu_panel.anchor_right = 0.5
	_menu_panel.anchor_top = 0.5
	_menu_panel.anchor_bottom = 0.5
	_menu_panel.offset_left = -215.0
	_menu_panel.offset_right = 215.0
	_menu_panel.offset_top = -175.0
	_menu_panel.offset_bottom = 175.0
	_menu_panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.07, 0.11, 0.97), Color(1.0, 0.74, 0.24, 0.85), 14, 2))
	_menu_panel.visible = false
	_hud_layer.add_child(_menu_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_menu_panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "🔧 SKJ AUTO GARAGE & MECHANIC"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
	hdr.add_child(title)

	var close_b := _btn("✕", Color(0.32, 0.10, 0.10), Color(0.95, 0.35, 0.35), 11, hdr)
	close_b.custom_minimum_size = Vector2(36, 28)
	close_b.pressed.connect(func(): _menu_panel.visible = false)

	_veh_info_lbl = Label.new()
	_veh_info_lbl.text = "Checking vehicle..."
	_veh_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_veh_info_lbl.add_theme_font_size_override("font_size", 11)
	_veh_info_lbl.add_theme_color_override("font_color", Color(0.65, 0.92, 1.0))
	vb.add_child(_veh_info_lbl)

	_status_lbl = Label.new()
	_status_lbl.text = "Har part ki condition mein +25%, +50%, ya 100% Full Restore chunein:"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 10)
	vb.add_child(_status_lbl)

	# Package 1: ₹500 -> +25% Condition Add
	var b1 := _btn("🛠️ ₹500 — BASIC TUNE (+25% Har Cheez Mein Add)", Color(0.12, 0.24, 0.36), Color(0.45, 0.85, 1.0), 11, vb)
	b1.custom_minimum_size = Vector2(0, 42)
	b1.pressed.connect(func(): _apply_mechanic_repair(price_basic, add_cond_basic, false))

	# Package 2: ₹1500 -> +50% Condition Add
	var b2 := _btn("⚙️ ₹1500 — HEAVY SERVICE (+50% Har Cheez Mein Add)", Color(0.28, 0.20, 0.08), Color(1.0, 0.76, 0.26), 11, vb)
	b2.custom_minimum_size = Vector2(0, 42)
	b2.pressed.connect(func(): _apply_mechanic_repair(price_pro, add_cond_pro, false))

	# Package 3: ₹2000 -> 1000% (100% Full Showroom Restore + Fluids)
	var b3 := _btn("✨ ₹2000 — FULL OVERHAUL (100% Sab Parts + Full Fluids)", Color(0.08, 0.34, 0.18), Color(0.35, 1.0, 0.55), 11, vb)
	b3.custom_minimum_size = Vector2(0, 44)
	b3.pressed.connect(func(): _apply_mechanic_repair(price_full, add_cond_full, true))


# ==========================================
# 3. PROXIMITY & VEHICLE DETECTION
# ==========================================
func _get_player() -> Node3D:
	if get_tree() == null:
		return null
	return get_tree().get_first_node_in_group("P") as Node3D


func _get_nearest_vehicle() -> Node3D:
	if get_tree() == null:
		return null
	var check_pos := _bay_marker.global_position if is_instance_valid(_bay_marker) else global_position
	var best_v: Node3D = null
	var best_d := vehicle_detect_radius
	for v in get_tree().get_nodes_in_group("vehicle"):
		if v is Node3D:
			var d := (v as Node3D).global_position.distance_to(check_pos)
			if d <= best_d:
				best_d = d
				best_v = v as Node3D
	return best_v


func _process(delta: float) -> void:
	# Mechanic wrench animation jab kaam kare
	if _work_anim_t > 0.0 and is_instance_valid(_mech_arm_r):
		_work_anim_t -= delta
		_mech_arm_r.rotation.x = sin(_work_anim_t * 24.0) * 0.65
		if _work_anim_t <= 0.0:
			_mech_arm_r.rotation.x = 0.0

	var p := _get_player()
	if not is_instance_valid(p) or not p.visible:
		if is_instance_valid(_prompt_btn): _prompt_btn.visible = false
		if is_instance_valid(_menu_panel): _menu_panel.visible = false
		return

	var dist_to_mech := p.global_position.distance_to(global_position)
	if dist_to_mech <= player_interact_radius:
		if is_instance_valid(_prompt_btn) and not _menu_panel.visible:
			_prompt_btn.visible = true
	else:
		if is_instance_valid(_prompt_btn): _prompt_btn.visible = false
		if is_instance_valid(_menu_panel): _menu_panel.visible = false


func _open_mechanic_menu() -> void:
	_menu_panel.visible = true
	_prompt_btn.visible = false
	_refresh_vehicle_status_in_menu()


func _refresh_vehicle_status_in_menu() -> void:
	var p := _get_player()
	var money_now := int(p.get("player_money")) if (is_instance_valid(p) and "player_money" in p) else 0
	var veh := _get_nearest_vehicle()

	if not is_instance_valid(veh):
		_veh_info_lbl.text = "⚠️ Koi Vehicle bay mein nahi hai! Van/Car ko peeli line ke paas layein.\nWallet Balance: ₹%d" % money_now
		return

	var avg_cond := float(veh.get("vehicle_condition")) if ("vehicle_condition" in veh) else 100.0
	var parts_count := veh.find_children("*", "SimplePart", true, false).size()
	_veh_info_lbl.text = "🚐 Vehicle Detected (%d Mounted Parts) | Avg Condition: %d%%\nWallet Balance: ₹%d" % [parts_count, int(round(avg_cond)), money_now]


# ==========================================
# 4. APPLY REPAIR (+25%, +50%, OR 100% FULL OVERHAUL)
# ==========================================
func _apply_mechanic_repair(cost: int, add_percent: float, is_full_overhaul: bool) -> void:
	var p := _get_player()
	if not is_instance_valid(p):
		return

	var veh := _get_nearest_vehicle()
	if not is_instance_valid(veh):
		_status_lbl.text = "❌ Pehle Vehicle ko mechanic ke saamne (Bay mein) layein!"
		if p.has_method("show_toast"):
			p.call("show_toast", "❌ Vehicle ko Mechanic ke saamne layein!", Color(1.0, 0.35, 0.35))
		return

	var cur_money := int(p.get("player_money")) if ("player_money" in p) else 0
	if cur_money < cost:
		_status_lbl.text = "❌ Balance kam hai! Is repair ke liye ₹%d chahiye." % cost
		if p.has_method("show_toast"):
			p.call("show_toast", "❌ ₹%d chahiye!" % cost, Color(1.0, 0.35, 0.35))
		return

	# Paise kaatein aur Bank mein log karein
	if p.has_method("add_money"):
		p.call("add_money", -cost)
	if "_phone_system" in p and is_instance_valid(p.get("_phone_system")):
		p.get("_phone_system").call("log_bank_expense", "Mechanic Repair (+%d%%)" % int(add_percent), cost)

	# 1. Vehicle ke har SimplePart ki condition mein +25% / +50% / 100% add karein
	var repaired_parts := 0
	for sp_node in veh.find_children("*", "SimplePart", true, false):
		var sp := sp_node as SimplePart
		if not is_instance_valid(sp):
			continue
		if is_full_overhaul:
			sp.condition = 100.0
		else:
			# Example: Agar pehle 30% hai toh 30 + 25 = 55% ho jayegi!
			sp.repair(add_percent)
		repaired_parts += 1

	# 2. Vehicle Chassis Body condition & Soft-Body Mesh ko bhi boost karein
	if "_body_chassis_condition" in veh:
		var old_b := float(veh.get("_body_chassis_condition"))
		var new_b := 100.0 if is_full_overhaul else clampf(old_b + add_percent, 0.0, 100.0)
		veh.set("_body_chassis_condition", new_b)

	if is_full_overhaul:
		if "is_exploded" in veh: veh.set("is_exploded", false)
		if "is_engine_blown" in veh: veh.set("is_engine_blown", false)
		if "is_overheated" in veh: veh.set("is_overheated", false)
		if "engine_heat" in veh and "ambient_temp" in veh:
			veh.set("engine_heat", float(veh.get("ambient_temp")))
		if "current_fuel" in veh and "max_fuel" in veh:
			veh.set("current_fuel", float(veh.get("max_fuel")))
		if "current_oil" in veh and "max_oil" in veh:
			veh.set("current_oil", float(veh.get("max_oil")))
		if "current_water" in veh and "max_water" in veh:
			veh.set("current_water", float(veh.get("max_water")))

	# Soft-body dents ko wapas seedha karein aur vehicle stats refresh karein
	if veh.has_method("_sync_softbody_with_part_conditions"):
		veh.call("_sync_softbody_with_part_conditions")
	if veh.has_method("_refresh_parts"):
		veh.call("_refresh_parts")

	# Mechanic Animation & Feedback
	_work_anim_t = 1.6
	if p.has_method("_play_sfx"):
		p.call("_play_sfx", "door", 1.1, 1.3, 1.0)

	var done_msg := "✅ Full Overhaul Done! Sab Parts 100% + Full Fluids (-₹%d)" % cost if is_full_overhaul else "✅ Har Cheez Mein +%d%% Condition Add Hui! (%d Parts) (-₹%d)" % [int(add_percent), repaired_parts, cost]
	_status_lbl.text = done_msg
	if p.has_method("show_toast"):
		p.call("show_toast", done_msg, Color(0.35, 1.0, 0.55))

	_refresh_vehicle_status_in_menu()
