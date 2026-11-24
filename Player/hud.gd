extends Control
class_name SurvivorHUD

# ==========================================
# VECTOR ICON DRAWER
# ==========================================
class HUDVectorIcon extends Control:
	var icon_type: String = ""
	var icon_color: Color = Color.WHITE

	func _init(p_type: String, p_col: Color = Color.WHITE, sz: Vector2 = Vector2(20, 20)) -> void:
		icon_type = p_type
		icon_color = p_col
		custom_minimum_size = sz
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		match icon_type:
			"hand":
				draw_rect(Rect2(c + Vector2(-5, -1), Vector2(10, 9)), icon_color, true)
				for fx in [-4.0, -1.5, 1.5, 4.0]:
					draw_line(c + Vector2(fx, -1), c + Vector2(fx, -8), icon_color, 2.0)
				draw_line(c + Vector2(-5, 3), c + Vector2(-9, -1), icon_color, 2.0)
			"door":
				draw_rect(Rect2(c + Vector2(-6, -8), Vector2(12, 16)), icon_color, false, 2.0)
				draw_circle(c + Vector2(3, 0), 1.8, icon_color)
			"jump":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(6, -1), c + Vector2(-6, -1)]), icon_color)
				draw_line(c + Vector2(0, -1), c + Vector2(0, 6), icon_color, 2.4)
				draw_line(c + Vector2(-6, 8), c + Vector2(6, 8), icon_color, 2.0)
			"run":
				draw_polyline(PackedVector2Array([c + Vector2(-6, -6), c + Vector2(0, 0), c + Vector2(-6, 6)]), icon_color, 2.2)
				draw_polyline(PackedVector2Array([c + Vector2(0, -6), c + Vector2(6, 0), c + Vector2(0, 6)]), icon_color, 2.2)
			"fire":
				draw_arc(c, 7.5, 0.0, TAU, 24, icon_color, 2.0)
				draw_line(c + Vector2(-10, 0), c + Vector2(-4, 0), icon_color, 2.0)
				draw_line(c + Vector2(4, 0), c + Vector2(10, 0), icon_color, 2.0)
				draw_line(c + Vector2(0, -10), c + Vector2(0, -4), icon_color, 2.0)
				draw_line(c + Vector2(0, 4), c + Vector2(0, 10), icon_color, 2.0)
				draw_circle(c, 2.2, icon_color)
			"aim":
				draw_arc(c, 8.0, 0.0, TAU, 24, icon_color, 1.8)
				draw_arc(c, 3.5, 0.0, TAU, 16, icon_color, 1.4)
			"reload":
				draw_arc(c, 7.0, deg_to_rad(30), deg_to_rad(310), 20, icon_color, 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(5, -6), c + Vector2(9, -2), c + Vector2(3, -1)]), icon_color)
			"car":
				draw_rect(Rect2(c + Vector2(-8, -1), Vector2(16, 6)), icon_color, true)
				draw_rect(Rect2(c + Vector2(-5, -6), Vector2(10, 5)), icon_color, true)
				draw_circle(c + Vector2(-4.5, 6), 2.4, Color(0.1, 0.12, 0.15))
				draw_circle(c + Vector2(4.5, 6), 2.4, Color(0.1, 0.12, 0.15))
			"diggi":
				draw_rect(Rect2(c + Vector2(-6, -4), Vector2(12, 10)), icon_color, false, 2.0)
				draw_line(c + Vector2(0, -9), c + Vector2(0, 1), icon_color, 2.0)
			"use":
				draw_circle(c + Vector2(0, 2), 5.0, icon_color)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(4.5, 1), c + Vector2(-4.5, 1)]), icon_color)
			"bag":
				draw_rect(Rect2(c + Vector2(-6, -5), Vector2(12, 13)), icon_color, false, 2.0)
				draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), icon_color, 1.8)
				draw_arc(c + Vector2(0, -5), 3.5, PI, TAU, 12, icon_color, 1.8)
			"phone":
				draw_rect(Rect2(c + Vector2(-5, -8), Vector2(10, 16)), icon_color, false, 2.0)
				draw_circle(c + Vector2(0, 5.5), 1.2, icon_color)
			"settings":
				draw_arc(c, 6.0, 0.0, TAU, 18, icon_color, 2.4)
				draw_circle(c, 2.2, icon_color)


# ==========================================
# TACTICAL MINI-MAP RADAR
# ==========================================
class TacticalMiniMap extends Control:
	var player_ref: Node3D = null
	var scan_range: float = 95.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 3.0
		draw_circle(center, radius, Color(0.04, 0.06, 0.08, 0.88))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.35, 0.85, 0.62, 0.72), 2.0)
		draw_arc(center, radius * 0.5, 0.0, TAU, 32, Color(0.35, 0.85, 0.62, 0.16), 1.0)

		if is_instance_valid(player_ref) and get_tree() != null:
			var p_pos := player_ref.global_position
			var p_yaw := player_ref.global_rotation.y
			var scale_f := radius / scan_range

			for grp in ["item", "car_part", "coconut", "fruit", "pickup", "flashlight"]:
				for node in get_tree().get_nodes_in_group(grp):
					if node is Node3D and node.visible:
						var rel := Vector2((node as Node3D).global_position.x - p_pos.x, (node as Node3D).global_position.z - p_pos.z)
						if rel.length() <= scan_range:
							draw_circle(center + rel.rotated(p_yaw) * scale_f, 2.2, Color(0.30, 0.88, 1.0, 0.9))

			for en in get_tree().get_nodes_in_group("enemy"):
				if en is Node3D and en.visible:
					var rel_e := Vector2((en as Node3D).global_position.x - p_pos.x, (en as Node3D).global_position.z - p_pos.z)
					if rel_e.length() <= scan_range:
						draw_circle(center + rel_e.rotated(p_yaw) * scale_f, 2.8, Color(1.0, 0.22, 0.22, 0.95))

			for v in get_tree().get_nodes_in_group("vehicle"):
				if v is Node3D:
					var rel_v := Vector2((v as Node3D).global_position.x - p_pos.x, (v as Node3D).global_position.z - p_pos.z)
					if rel_v.length() > scan_range:
						rel_v = rel_v.normalized() * (scan_range - 4.0)
					var vp := center + rel_v.rotated(p_yaw) * scale_f
					draw_rect(Rect2(vp - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(1.0, 0.62, 0.16), true)

		draw_colored_polygon(PackedVector2Array([center + Vector2(0, -7), center + Vector2(5, 5), center + Vector2(0, 2), center + Vector2(-5, 5)]), Color(0.30, 1.0, 0.52))


# ==========================================
# HUD REFERENCES & MODALS (BAG + SETTINGS + GAMEOVER)
# ==========================================
var player: CharacterBody3D = null

var damage_vignette: ColorRect = null
var venom_vignette: ColorRect = null
var dizzy_vignette: ColorRect = null
var scope_overlay: Control = null

var fps_label: Label = null
var money_label: Label = null
var time_badge_lbl: Label = null
var hp_bar: ProgressBar = null
var hp_val_lbl: Label = null
var hunger_bar: ProgressBar = null
var water_bar: ProgressBar = null
var stamina_bar: ProgressBar = null

var med_btn: Button = null
var food_btn: Button = null
var water_btn: Button = null
var inj_btn: Button = null
var bag_btn: Button = null
var phone_btn: Button = null
var save_btn: Button = null

var venom_warn_lbl: Label = null
var dizzy_warn_lbl: Label = null
var compass_label: Label = null
var dist_label: Label = null
var settings_btn: Button = null
var minimap: TacticalMiniMap = null

var cross_top: Line2D = null
var cross_bottom: Line2D = null
var cross_right: Line2D = null
var cross_left: Line2D = null
var hit_lines: Array[Line2D] = []
var inspect_hud_label: Label = null

var weapon_name_lbl: Label = null
var weapon_ammo_lbl: Label = null
var quick_slot_btns: Dictionary = {}

# Right Context Buttons
var diggi_btn: Button = null
var use_btn: Button = null
var door_btn: Button = null
var door_lbl: Label = null
var hand_btn: Button = null
var hand_lbl: Label = null
var drive_btn: Button = null

# Bottom-Right Action Buttons
var jump_btn: Button = null
var sprint_btn: Button = null
var fire_btn: Button = null
var aim_btn: Button = null
var reload_btn: Button = null

# Modals inside HUD
var bag_panel: PanelContainer = null
var bag_list_vbox: VBoxContainer = null
var settings_backdrop: ColorRect = null
var settings_panel: PanelContainer = null
var gameover_panel: Control = null
var gameover_stats_lbl: Label = null
var respawn_btn: Button = null


func setup_hud(p_player: CharacterBody3D) -> void:
	player = p_player
	name = "SurvivorControlHUD"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_all_ui()


func _style(bg: Color, bd: Color, rad: int = 8, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg; sb.border_color = bd; sb.set_border_width_all(bw); sb.set_corner_radius_all(rad)
	sb.content_margin_left = 8; sb.content_margin_right = 8; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	return sb


func _make_icon_btn(bname: String, icon_id: String, txt: String, bg: Color, bd: Color, icon_col: Color, fsz: int = 11, parent: Node = null) -> Dictionary:
	var b := Button.new()
	b.name = bname; b.focus_mode = Control.FOCUS_NONE; b.mouse_filter = Control.MOUSE_FILTER_STOP
	var st := _style(bg, bd, 9, 2)
	b.add_theme_stylebox_override("normal", st); b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", _style(bg.lightened(0.16), bd, 9, 2))
	if parent != null: parent.add_child(b)
	else: add_child(b)

	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT); hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE; hb.add_theme_constant_override("separation", 5)
	b.add_child(hb)

	var ic := HUDVectorIcon.new(icon_id, icon_col, Vector2(18, 18))
	hb.add_child(ic)

	var lbl := Label.new()
	lbl.text = txt; lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", fsz)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 0.99))
	hb.add_child(lbl)

	return { "btn": b, "label": lbl, "icon": ic }


func _make_simple_btn(txt: String, bg: Color, bd: Color, fsz: int, sz: Vector2, parent: Node) -> Button:
	var b := Button.new(); b.text = txt; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = sz
	b.add_theme_font_size_override("font_size", fsz)
	var st := _style(bg, bd, 7, 1)
	b.add_theme_stylebox_override("normal", st); b.add_theme_stylebox_override("hover", st); b.add_theme_stylebox_override("pressed", st)
	parent.add_child(b)
	return b


func _make_stat_bar(parent: VBoxContainer, tag: String, col: Color, max_v: float) -> Dictionary:
	var r := HBoxContainer.new(); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_theme_constant_override("separation", 6); parent.add_child(r)
	var l := Label.new(); l.text = tag; l.custom_minimum_size = Vector2(34, 0); l.add_theme_font_size_override("font_size", 10); l.add_theme_color_override("font_color", col.lightened(0.35)); r.add_child(l)
	var pb := ProgressBar.new(); pb.max_value = max_v; pb.value = max_v; pb.show_percentage = false; pb.custom_minimum_size = Vector2(138, 10); pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg_s := StyleBoxFlat.new(); bg_s.bg_color = Color(0.06, 0.07, 0.09, 0.92); bg_s.set_corner_radius_all(4)
	var fl_s := StyleBoxFlat.new(); fl_s.bg_color = col; fl_s.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg_s); pb.add_theme_stylebox_override("fill", fl_s); r.add_child(pb)
	var vl := Label.new(); vl.text = str(int(max_v)); vl.custom_minimum_size = Vector2(28, 0); vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; vl.add_theme_font_size_override("font_size", 10); r.add_child(vl)
	return { "bar": pb, "val": vl }


func _build_all_ui() -> void:
	damage_vignette = ColorRect.new(); damage_vignette.set_anchors_preset(Control.PRESET_FULL_RECT); damage_vignette.color = Color(0.75, 0.05, 0.05, 0.0); damage_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(damage_vignette)
	venom_vignette = ColorRect.new(); venom_vignette.set_anchors_preset(Control.PRESET_FULL_RECT); venom_vignette.color = Color(0.32, 0.08, 0.45, 0.0); venom_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(venom_vignette)
	dizzy_vignette = ColorRect.new(); dizzy_vignette.set_anchors_preset(Control.PRESET_FULL_RECT); dizzy_vignette.color = Color(0.14, 0.09, 0.02, 0.0); dizzy_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(dizzy_vignette)

	scope_overlay = Control.new(); scope_overlay.set_anchors_preset(Control.PRESET_FULL_RECT); scope_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; scope_overlay.visible = false; add_child(scope_overlay)
	var hl := ColorRect.new(); hl.color = Color(0.05, 0.05, 0.05, 0.85); hl.anchor_left = 0.0; hl.anchor_right = 1.0; hl.anchor_top = 0.5; hl.anchor_bottom = 0.5; hl.offset_top = -1; hl.offset_bottom = 1; scope_overlay.add_child(hl)
	var vl := ColorRect.new(); vl.color = Color(0.05, 0.05, 0.05, 0.85); vl.anchor_left = 0.5; vl.anchor_right = 0.5; vl.anchor_top = 0.0; vl.anchor_bottom = 1.0; vl.offset_left = -1; vl.offset_right = 1; scope_overlay.add_child(vl)

	# 1. TOP-LEFT STATS, MONEY, CONSUMABLES, BAG, PHONE & SAVE
	var tl := VBoxContainer.new(); tl.offset_left = 14; tl.offset_top = 14; tl.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl.add_theme_constant_override("separation", 5); add_child(tl)
	var sp := PanelContainer.new(); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; sp.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.07, 0.85), Color(0.95, 0.72, 0.28, 0.35), 10, 1)); tl.add_child(sp)
	var sv := VBoxContainer.new(); sv.mouse_filter = Control.MOUSE_FILTER_IGNORE; sv.add_theme_constant_override("separation", 3); sp.add_child(sv)

	var top_r := HBoxContainer.new(); sv.add_child(top_r)
	var title_l := Label.new(); title_l.text = "SURVIVOR"; title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; title_l.add_theme_font_size_override("font_size", 11); title_l.add_theme_color_override("font_color", Color(0.95, 0.78, 0.38)); top_r.add_child(title_l)
	money_label = Label.new(); money_label.text = "$450  "; money_label.add_theme_font_size_override("font_size", 11); money_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.52)); top_r.add_child(money_label)
	time_badge_lbl = Label.new(); time_badge_lbl.text = "DAY "; time_badge_lbl.add_theme_font_size_override("font_size", 10); top_r.add_child(time_badge_lbl)
	fps_label = Label.new(); fps_label.text = "60 FPS"; fps_label.add_theme_font_size_override("font_size", 10); fps_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.50)); top_r.add_child(fps_label)

	var hp_d := _make_stat_bar(sv, "HP", Color(0.90, 0.22, 0.20), 500.0); hp_bar = hp_d["bar"]; hp_val_lbl = hp_d["val"]
	var fd_d := _make_stat_bar(sv, "FOOD", Color(0.94, 0.58, 0.16), 100.0); hunger_bar = fd_d["bar"]
	var wt_d := _make_stat_bar(sv, "H2O", Color(0.20, 0.70, 0.98), 100.0); water_bar = wt_d["bar"]
	var st_d := _make_stat_bar(sv, "STAM", Color(0.30, 0.88, 0.48), 100.0); stamina_bar = st_d["bar"]

	var cons_r := HBoxContainer.new(); cons_r.add_theme_constant_override("separation", 4); tl.add_child(cons_r)
	med_btn = _make_simple_btn("+HP (5)", Color(0.26, 0.08, 0.08, 0.9), Color(0.92, 0.30, 0.28), 10, Vector2(58, 28), cons_r)
	food_btn = _make_simple_btn("+FOOD (8)", Color(0.26, 0.16, 0.06, 0.9), Color(0.92, 0.58, 0.20), 10, Vector2(66, 28), cons_r)
	water_btn = _make_simple_btn("+H2O (8)", Color(0.08, 0.18, 0.28, 0.9), Color(0.25, 0.72, 0.96), 10, Vector2(62, 28), cons_r)
	inj_btn = _make_simple_btn("+INJ (3)", Color(0.18, 0.08, 0.28, 0.9), Color(0.76, 0.35, 1.0), 10, Vector2(60, 28), cons_r)

	var gear_r := HBoxContainer.new(); gear_r.add_theme_constant_override("separation", 5); tl.add_child(gear_r)
	var bag_d := _make_icon_btn("HudBagBtn", "bag", "BAG", Color(0.14, 0.22, 0.10, 0.92), Color(0.55, 0.92, 0.38), Color(0.65, 1.0, 0.45), 11, gear_r)
	bag_btn = bag_d["btn"]; bag_btn.custom_minimum_size = Vector2(78, 32)
	bag_btn.pressed.connect(toggle_bag_panel)

	var ph_d := _make_icon_btn("HudPhoneBtn", "phone", "PHONE", Color(0.08, 0.16, 0.28, 0.92), Color(0.38, 0.82, 1.0), Color(0.45, 0.88, 1.0), 11, gear_r)
	phone_btn = ph_d["btn"]; phone_btn.custom_minimum_size = Vector2(88, 32)

	save_btn = _make_simple_btn("💾 SAVE", Color(0.12, 0.24, 0.18, 0.92), Color(0.45, 0.95, 0.65), 11, Vector2(74, 32), gear_r)

	venom_warn_lbl = Label.new(); venom_warn_lbl.text = "VENOM ACTIVE — TAP +INJ!"; venom_warn_lbl.add_theme_font_size_override("font_size", 11); venom_warn_lbl.add_theme_color_override("font_color", Color(0.90, 0.42, 1.0)); venom_warn_lbl.visible = false; tl.add_child(venom_warn_lbl)
	dizzy_warn_lbl = Label.new(); dizzy_warn_lbl.text = "😵 CHAKKAR AA RAHA HAI! COCONUT / PANI PIYO!"; dizzy_warn_lbl.add_theme_font_size_override("font_size", 11); dizzy_warn_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.25)); dizzy_warn_lbl.visible = false; tl.add_child(dizzy_warn_lbl)

	# 2. TOP-CENTER COMPASS
	var cp := PanelContainer.new(); cp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cp.anchor_left = 0.5; cp.anchor_right = 0.5; cp.offset_left = -70; cp.offset_right = 70; cp.offset_top = 12; cp.offset_bottom = 36
	cp.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.07, 0.78), Color(1, 1, 1, 0.2), 6, 1)); add_child(cp)
	compass_label = Label.new(); compass_label.text = "N | 000°"; compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; compass_label.add_theme_font_size_override("font_size", 12); cp.add_child(compass_label)

	# 3. TOP-RIGHT MINI-MAP & SETTINGS ICON BUTTON
	var map_v := VBoxContainer.new(); map_v.anchor_left = 1.0; map_v.anchor_right = 1.0; map_v.offset_left = -124; map_v.offset_right = -14; map_v.offset_top = 12; add_child(map_v)
	var radar_box := Control.new(); radar_box.custom_minimum_size = Vector2(106, 106); map_v.add_child(radar_box)
	minimap = TacticalMiniMap.new(); minimap.set_anchors_preset(Control.PRESET_FULL_RECT); radar_box.add_child(minimap)
	dist_label = Label.new(); dist_label.text = "0.00 KM"; dist_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; dist_label.add_theme_font_size_override("font_size", 11); dist_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42)); map_v.add_child(dist_label)

	var set_d := _make_icon_btn("HudSetBtn", "settings", "SET", Color(0.08, 0.11, 0.16, 0.94), Color(0.95, 0.76, 0.32), Color(0.95, 0.80, 0.35), 11)
	settings_btn = set_d["btn"]; settings_btn.anchor_left = 1.0; settings_btn.anchor_right = 1.0; settings_btn.offset_left = -208; settings_btn.offset_right = -136; settings_btn.offset_top = 16; settings_btn.offset_bottom = 52
	settings_btn.pressed.connect(toggle_settings_menu)

	# 4. CENTER CROSSHAIR & INSPECT LABEL
	var cr := Control.new(); cr.mouse_filter = Control.MOUSE_FILTER_IGNORE; cr.anchor_left = 0.5; cr.anchor_right = 0.5; cr.anchor_top = 0.5; cr.anchor_bottom = 0.5; add_child(cr)
	cross_top = _cross_line(cr, Vector2(0, -6), Vector2(0, -14))
	cross_bottom = _cross_line(cr, Vector2(0, 6), Vector2(0, 14))
	cross_right = _cross_line(cr, Vector2(6, 0), Vector2(14, 0))
	cross_left = _cross_line(cr, Vector2(-6, 0), Vector2(-14, 0))
	for pair in [[Vector2(-4, -4), Vector2(-11, -11)], [Vector2(4, -4), Vector2(11, -11)], [Vector2(-4, 4), Vector2(-11, 11)], [Vector2(4, 4), Vector2(11, 11)]]:
		var h := Line2D.new(); h.width = 2.4; h.default_color = Color(1.0, 0.25, 0.22); h.add_point(pair[0]); h.add_point(pair[1]); h.visible = false; cr.add_child(h); hit_lines.append(h)

	inspect_hud_label = Label.new(); inspect_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE; inspect_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspect_hud_label.anchor_left = 0.5; inspect_hud_label.anchor_right = 0.5; inspect_hud_label.anchor_top = 0.5; inspect_hud_label.anchor_bottom = 0.5
	inspect_hud_label.offset_left = -220; inspect_hud_label.offset_right = 220; inspect_hud_label.offset_top = 26; inspect_hud_label.offset_bottom = 62
	inspect_hud_label.add_theme_font_size_override("font_size", 17); inspect_hud_label.add_theme_color_override("font_outline_color", Color.BLACK); inspect_hud_label.add_theme_constant_override("outline_size", 4); inspect_hud_label.visible = false; add_child(inspect_hud_label)

	# 5. BOTTOM-CENTER WEAPON CARD
	var wc := PanelContainer.new(); wc.anchor_left = 0.5; wc.anchor_right = 0.5; wc.anchor_top = 1.0; wc.anchor_bottom = 1.0
	wc.offset_left = -150; wc.offset_right = 150; wc.offset_top = -76; wc.offset_bottom = -10
	wc.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.08, 0.85), Color(0.85, 0.88, 0.92, 0.25), 10, 1)); add_child(wc)
	var wv := VBoxContainer.new(); wv.add_theme_constant_override("separation", 4); wc.add_child(wv)
	var wt := HBoxContainer.new(); wv.add_child(wt)
	weapon_name_lbl = Label.new(); weapon_name_lbl.text = "UNARMED"; weapon_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; weapon_name_lbl.add_theme_font_size_override("font_size", 11); wt.add_child(weapon_name_lbl)
	weapon_ammo_lbl = Label.new(); weapon_ammo_lbl.text = "-- / ---"; weapon_ammo_lbl.add_theme_font_size_override("font_size", 11); wt.add_child(weapon_ammo_lbl)
	var qr := HBoxContainer.new(); qr.alignment = BoxContainer.ALIGNMENT_CENTER; qr.add_theme_constant_override("separation", 5); wv.add_child(qr)
	for sd in [{ "k": "USP", "l": "1:USP" }, { "k": "M4A1", "l": "2:M4A1" }, { "k": "L96", "l": "3:L96" }, { "k": "X", "l": "X" }]:
		var qb := _make_simple_btn(sd["l"], Color(0.08, 0.10, 0.14), Color(0.55, 0.62, 0.70, 0.4), 10, Vector2(64 if sd["k"] != "X" else 32, 26), qr)
		quick_slot_btns[sd["k"]] = qb

	# 6. RIGHT CONTEXT BUTTONS WITH VECTOR ICONS
	var r_stack := VBoxContainer.new(); r_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r_stack.anchor_left = 1.0; r_stack.anchor_right = 1.0; r_stack.anchor_top = 0.0; r_stack.anchor_bottom = 1.0
	r_stack.offset_left = -164; r_stack.offset_right = -14; r_stack.offset_top = 140; r_stack.offset_bottom = -164
	r_stack.alignment = BoxContainer.ALIGNMENT_END; r_stack.add_theme_constant_override("separation", 6); add_child(r_stack)

	var dg_d := _make_icon_btn("HudDiggiBtn", "diggi", "PACK DIGGI", Color(0.08, 0.28, 0.14, 0.92), Color(0.30, 0.95, 0.45), Color(0.45, 1.0, 0.6), 11, r_stack)
	diggi_btn = dg_d["btn"]; diggi_btn.custom_minimum_size = Vector2(148, 36); diggi_btn.visible = false

	var us_d := _make_icon_btn("HudUseBtn", "use", "POUR / USE", Color(0.38, 0.20, 0.06, 0.92), Color(1.0, 0.72, 0.24), Color(1.0, 0.82, 0.35), 11, r_stack)
	use_btn = us_d["btn"]; use_btn.custom_minimum_size = Vector2(148, 36); use_btn.visible = false

	var dr_d := _make_icon_btn("HudDoorBtn", "door", "OPEN DOOR", Color(0.08, 0.12, 0.18, 0.90), Color(0.85, 0.88, 0.92, 0.6), Color(0.95, 0.95, 1.0), 11, r_stack)
	door_btn = dr_d["btn"]; door_lbl = dr_d["label"]; door_btn.custom_minimum_size = Vector2(148, 36); door_btn.visible = false

	var hd_d := _make_icon_btn("HudHandBtn", "hand", "GRAB", Color(0.10, 0.18, 0.28, 0.92), Color(0.38, 0.78, 1.0), Color(0.45, 0.88, 1.0), 12, r_stack)
	hand_btn = hd_d["btn"]; hand_lbl = hd_d["label"]; hand_btn.custom_minimum_size = Vector2(148, 40); hand_btn.visible = false

	var drv_d := _make_icon_btn("HudDriveBtn", "car", "DRIVE CAR", Color(0.12, 0.28, 0.42, 0.94), Color(0.35, 0.85, 1.0), Color(0.55, 0.95, 1.0), 12, r_stack)
	drive_btn = drv_d["btn"]; drive_btn.custom_minimum_size = Vector2(148, 42); drive_btn.visible = false

	# 7. BOTTOM-RIGHT ACTION CLUSTER WITH VECTOR ICONS
	var jmp_d := _make_icon_btn("HudJumpBtn", "jump", "JUMP", Color(0.10, 0.12, 0.16, 0.88), Color(0.75, 0.80, 0.88, 0.6), Color.WHITE, 11)
	jump_btn = jmp_d["btn"]; _set_br_rect(jump_btn, -88, -78, 74, 62)

	var run_d := _make_icon_btn("HudRunBtn", "run", "RUN", Color(0.10, 0.18, 0.14, 0.88), Color(0.35, 0.88, 0.55, 0.7), Color(0.45, 1.0, 0.65), 11)
	sprint_btn = run_d["btn"]; _set_br_rect(sprint_btn, -88, -138, 74, 52)

	var fir_d := _make_icon_btn("HudFireBtn", "fire", "FIRE", Color(0.52, 0.10, 0.10, 0.92), Color(1.0, 0.35, 0.30), Color(1.0, 0.85, 0.85), 13)
	fire_btn = fir_d["btn"]; _set_br_rect(fire_btn, -182, -88, 86, 72)

	var aim_d := _make_icon_btn("HudAimBtn", "aim", "AIM", Color(0.12, 0.15, 0.22, 0.88), Color(0.45, 0.82, 1.0, 0.8), Color(0.55, 0.9, 1.0), 11)
	aim_btn = aim_d["btn"]; _set_br_rect(aim_btn, -254, -78, 66, 56); aim_btn.visible = false

	var rel_d := _make_icon_btn("HudReloadBtn", "reload", "RELOAD", Color(0.24, 0.18, 0.08, 0.88), Color(1.0, 0.78, 0.28), Color(1.0, 0.85, 0.4), 10)
	reload_btn = rel_d["btn"]; _set_br_rect(reload_btn, -182, -138, 86, 42); reload_btn.visible = false

	# 8. POPUP MODALS (BACKPACK + SETTINGS + GAME OVER)
	_build_bag_modal()
	_build_settings_modal()
	_build_gameover_modal()


# ==========================================
# BACKPACK MODAL (INSIDE HUD)
# ==========================================
func _build_bag_modal() -> void:
	bag_panel = PanelContainer.new()
	bag_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	bag_panel.z_index = 120
	bag_panel.anchor_left = 0.5; bag_panel.anchor_right = 0.5
	bag_panel.anchor_top = 0.5; bag_panel.anchor_bottom = 0.5
	bag_panel.offset_left = -225; bag_panel.offset_right = 225
	bag_panel.offset_top = -190; bag_panel.offset_bottom = 190
	bag_panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.07, 0.11, 0.97), Color(0.42, 0.92, 0.52, 0.85), 14, 2))
	bag_panel.visible = false
	add_child(bag_panel)

	var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 10); bag_panel.add_child(bv)
	var bh := HBoxContainer.new(); bv.add_child(bh)
	var bl := Label.new(); bl.text = "🎒 SURVIVAL BACKPACK"; bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bl.add_theme_font_size_override("font_size", 15); bl.add_theme_color_override("font_color", Color(0.50, 1.0, 0.62)); bh.add_child(bl)

	var bx := _make_simple_btn(" ✕ ", Color(0.38, 0.10, 0.12), Color(0.95, 0.35, 0.35), 12, Vector2(40, 32), bh)
	bx.pressed.connect(func(): bag_panel.visible = false)

	var bscr := ScrollContainer.new(); bscr.size_flags_vertical = Control.SIZE_EXPAND_FILL; bv.add_child(bscr)
	bag_list_vbox = VBoxContainer.new(); bag_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bag_list_vbox.add_theme_constant_override("separation", 8); bscr.add_child(bag_list_vbox)


func toggle_bag_panel() -> void:
	if not is_instance_valid(bag_panel): return
	bag_panel.visible = not bag_panel.visible
	if bag_panel.visible:
		if is_instance_valid(settings_panel): settings_panel.visible = false
		if is_instance_valid(settings_backdrop): settings_backdrop.visible = false
		refresh_bag_ui()
		bag_panel.move_to_front()


func refresh_bag_ui() -> void:
	if not is_instance_valid(bag_list_vbox) or not is_instance_valid(player): return
	for ch in bag_list_vbox.get_children(): ch.queue_free()
	var inv: Dictionary = player.get("inventory_bag") if ("inventory_bag" in player) else {}
	for k in inv.keys():
		var it: Dictionary = inv[k]
		var cnt := int(it["count"])
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(Color(0.08, 0.11, 0.16, 0.95) if cnt > 0 else Color(0.06, 0.07, 0.09, 0.70), Color(0.35, 0.78, 1.0, 0.45), 10, 1))
		bag_list_vbox.add_child(card)

		var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 10); card.add_child(r)
		var l := Label.new()
		l.text = "%s  %s   [x%d]\n%s" % [it["icon"], it["name"], cnt, it["desc"]]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0) if cnt > 0 else Color(0.50, 0.54, 0.60))
		r.add_child(l)

		var cid: String = k
		var ub := _make_simple_btn("EQUIP" if k == "flashlight" else "USE", Color(0.12, 0.36, 0.20) if cnt > 0 else Color(0.15, 0.16, 0.18), Color(0.38, 0.95, 0.55), 12, Vector2(76, 40), r)
		ub.disabled = cnt <= 0
		ub.pressed.connect(func():
			if player.has_method("use_bag_item"):
				player.call("use_bag_item", cid)
				refresh_bag_ui()
		)


# ==========================================
# SETTINGS MODAL (SLIDERS & TOGGLES INSIDE HUD)
# ==========================================
func _build_settings_modal() -> void:
	settings_backdrop = ColorRect.new(); settings_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT); settings_backdrop.color = Color(0, 0, 0, 0.60); settings_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP; settings_backdrop.z_index = 125; settings_backdrop.visible = false; add_child(settings_backdrop)

	settings_panel = PanelContainer.new(); settings_panel.mouse_filter = Control.MOUSE_FILTER_STOP; settings_panel.z_index = 130
	settings_panel.anchor_left = 0.5; settings_panel.anchor_right = 0.5; settings_panel.anchor_top = 0.5; settings_panel.anchor_bottom = 0.5
	settings_panel.offset_left = -255; settings_panel.offset_right = 255; settings_panel.offset_top = -185; settings_panel.offset_bottom = 185
	settings_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.06, 0.09, 0.98), Color(0.95, 0.76, 0.32, 0.88), 14, 2))
	settings_panel.visible = false
	add_child(settings_panel)

	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); settings_panel.add_child(v)
	var h := HBoxContainer.new(); v.add_child(h)
	var l := Label.new(); l.text = "⚙ GAME SETTINGS"; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 15); l.add_theme_color_override("font_color", Color(0.96, 0.80, 0.36)); h.add_child(l)
	var cb := _make_simple_btn(" CLOSE ", Color(0.35, 0.12, 0.12), Color(0.95, 0.35, 0.35), 11, Vector2(76, 34), h)
	cb.pressed.connect(toggle_settings_menu)

	var scr := ScrollContainer.new(); scr.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(scr)
	var list_v := VBoxContainer.new(); list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; list_v.add_theme_constant_override("separation", 10); scr.add_child(list_v)

	_add_slider(list_v, "Camera Look Sensitivity", 0.001, 0.014, 0.0005, 0.005, func(val: float):
		if is_instance_valid(player): player.set("drag_sensitivity", val)
	)
	_add_slider(list_v, "Master Volume", 0.0, 1.0, 0.05, 0.85, func(val: float):
		AudioServer.set_bus_mute(0, val <= 0.001)
		if val > 0.001: AudioServer.set_bus_volume_db(0, linear_to_db(val))
	)
	_add_cycle(list_v, "Vehicle Steering Mode", ["BUTTONS", "STEERING WHEEL", "TILT PHONE"], 1, func(idx: int):
		for veh in get_tree().get_nodes_in_group("vehicle"):
			if "steer_control_mode" in veh:
				veh.set("steer_control_mode", idx)
				if veh.has_method("_apply_steer_control_mode_ui"): veh.call("_apply_steer_control_mode_ui")
	)
	_add_cycle(list_v, "Render Resolution", ["0.50x (FAST)", "0.75x (BALANCED)", "1.00x (NATIVE)", "1.25x (ULTRA)"], 2, func(idx: int):
		get_viewport().scaling_3d_scale = [0.50, 0.75, 1.00, 1.25][idx]
	)
	_add_cycle(list_v, "Real-Time Shadows", ["OFF (HIGH FPS)", "ON (REALISTIC)"], 1, func(idx: int):
		for sun in get_tree().current_scene.find_children("*", "DirectionalLight3D", true, false):
			(sun as DirectionalLight3D).shadow_enabled = (idx == 1)
	)
	_add_cycle(list_v, "Target Max FPS", ["30 FPS", "60 FPS", "UNLIMITED"], 1, func(idx: int):
		Engine.max_fps = [30, 60, 0][idx]
	)


func _add_slider(parent: VBoxContainer, title: String, min_v: float, max_v: float, step_v: float, init_v: float, cb: Callable) -> void:
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 8); parent.add_child(r)
	var l := Label.new(); l.text = title; l.custom_minimum_size = Vector2(185, 0); l.add_theme_font_size_override("font_size", 12); r.add_child(l)
	var sl := HSlider.new(); sl.min_value = min_v; sl.max_value = max_v; sl.step = step_v; sl.value = init_v; sl.custom_minimum_size = Vector2(0, 28); sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(sl)
	var vl := Label.new(); vl.custom_minimum_size = Vector2(46, 0); vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; vl.text = "%.2f" % init_v; vl.add_theme_font_size_override("font_size", 11); r.add_child(vl)
	sl.value_changed.connect(func(v: float): vl.text = "%.2f" % v; cb.call(v))


func _add_cycle(parent: VBoxContainer, title: String, opts: Array[String], init_i: int, cb: Callable) -> void:
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 8); parent.add_child(r)
	var l := Label.new(); l.text = title; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 12); r.add_child(l)
	var st := { "i": init_i }
	var b := _make_simple_btn(opts[init_i], Color(0.12, 0.16, 0.22), Color(0.5, 0.75, 1.0), 11, Vector2(155, 34), r)
	b.pressed.connect(func():
		st["i"] = (int(st["i"]) + 1) % opts.size()
		b.text = opts[int(st["i"])]
		cb.call(int(st["i"]))
	)


func toggle_settings_menu() -> void:
	if not is_instance_valid(settings_panel): return
	settings_panel.visible = not settings_panel.visible
	settings_backdrop.visible = settings_panel.visible
	if settings_panel.visible:
		if is_instance_valid(bag_panel): bag_panel.visible = false
		settings_backdrop.move_to_front()
		settings_panel.move_to_front()


func is_any_modal_open() -> bool:
	return (is_instance_valid(settings_panel) and settings_panel.visible) or (is_instance_valid(bag_panel) and bag_panel.visible)


# ==========================================
# GAME OVER MODAL (INSIDE HUD)
# ==========================================
func _build_gameover_modal() -> void:
	gameover_panel = Control.new(); gameover_panel.set_anchors_preset(Control.PRESET_FULL_RECT); gameover_panel.z_index = 150; gameover_panel.visible = false; add_child(gameover_panel)
	var bg := ColorRect.new(); bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.color = Color(0.06, 0.01, 0.01, 0.85); gameover_panel.add_child(bg)
	var vb := VBoxContainer.new(); vb.anchor_left = 0.3; vb.anchor_right = 0.7; vb.anchor_top = 0.35; vb.anchor_bottom = 0.65; vb.alignment = BoxContainer.ALIGNMENT_CENTER; vb.add_theme_constant_override("separation", 12); gameover_panel.add_child(vb)
	var tl := Label.new(); tl.text = "YOU DIED"; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tl.add_theme_font_size_override("font_size", 32); tl.add_theme_color_override("font_color", Color(0.96, 0.24, 0.22)); vb.add_child(tl)
	gameover_stats_lbl = Label.new(); gameover_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vb.add_child(gameover_stats_lbl)
	respawn_btn = _make_simple_btn("RESPAWN", Color(0.10, 0.34, 0.18), Color(0.35, 0.95, 0.55), 14, Vector2(150, 44), vb)
	respawn_btn.pressed.connect(func():
		if is_instance_valid(player) and player.has_method("respawn_player"):
			player.call("respawn_player")
	)


func _cross_line(p: Node, a: Vector2, b: Vector2) -> Line2D:
	var l := Line2D.new(); l.width = 2.0; l.default_color = Color(0.95, 1.0, 0.95, 0.9); l.add_point(a); l.add_point(b); p.add_child(l); return l


func _set_br_rect(c: Control, xo: float, yo: float, w: float, h: float) -> void:
	c.anchor_left = 1.0; c.anchor_right = 1.0; c.anchor_top = 1.0; c.anchor_bottom = 1.0
	c.offset_left = xo; c.offset_right = xo + w; c.offset_top = yo; c.offset_bottom = yo + h
