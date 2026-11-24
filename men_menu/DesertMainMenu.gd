extends Control
class_name DesertMainMenu

# ==========================================
# INSPECTOR CONFIG: GAME SCENE & SOCIAL URLS
# ==========================================
@export_file("*.tscn", "*.scn", "*.res") var main_game_scene_path: String = "res://main.scn"
@export var game_title_text: String = "DESERT HIGHWAY SURVIVOR"
@export var game_subtitle_text: String = "Open-World Offroad Survival & Vehicle Simulator"

@export_group("Social Media Links (Click to Open)")
@export var discord_url: String = "https://discord.gg/"
@export var youtube_url: String = "https://www.youtube.com/"
@export var itch_io_url: String = "https://itch.io/"
@export var github_url: String = "https://github.com/"


# ==========================================
# REAL VECTOR LOGOS (DISCORD, YOUTUBE, ITCH.IO, GITHUB & SKJ+GEMINI)
# ==========================================
class BrandVectorLogo extends Control:
	var brand: String = ""
	var anim_t: float = 0.0

	func _init(p_brand: String, sz: Vector2 = Vector2(36, 36)) -> void:
		brand = p_brand
		custom_minimum_size = sz
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if brand == "ai_spark":
			anim_t += delta * 2.2
			queue_redraw()

	func _draw() -> void:
		var s := size
		var r := Rect2(Vector2.ZERO, s)
		var c := s * 0.5

		match brand:
			"discord":
				draw_rect(r, Color(0.345, 0.396, 0.949), true)
				var visor := PackedVector2Array([
					c + Vector2(-10, -6), c + Vector2(10, -6),
					c + Vector2(12, 6), c + Vector2(6, 9),
					c + Vector2(4, 6), c + Vector2(-4, 6),
					c + Vector2(-6, 9), c + Vector2(-12, 6)
				])
				draw_colored_polygon(visor, Color.WHITE)
				draw_circle(c + Vector2(-4.5, 0.5), 2.3, Color(0.345, 0.396, 0.949))
				draw_circle(c + Vector2(4.5, 0.5), 2.3, Color(0.345, 0.396, 0.949))

			"youtube":
				draw_rect(r, Color(0.96, 0.04, 0.04), true)
				var tri := PackedVector2Array([
					c + Vector2(-5.5, -7.5),
					c + Vector2(8.5, 0.0),
					c + Vector2(-5.5, 7.5)
				])
				draw_colored_polygon(tri, Color.WHITE)

			"itch":
				draw_rect(r, Color(0.98, 0.36, 0.36), true)
				draw_rect(Rect2(c + Vector2(-10, -8), Vector2(20, 5)), Color.WHITE, true)
				draw_rect(Rect2(c + Vector2(-9, -2), Vector2(18, 10)), Color.WHITE, true)
				draw_circle(c + Vector2(-4, 3), 2.0, Color(0.98, 0.36, 0.36))
				draw_circle(c + Vector2(4, 3), 2.0, Color(0.98, 0.36, 0.36))

			"github":
				draw_rect(r, Color(0.10, 0.11, 0.13), true)
				draw_circle(c + Vector2(0, 1), 10.5, Color.WHITE)
				var ear_l := PackedVector2Array([c + Vector2(-9, -4), c + Vector2(-7, -11), c + Vector2(-2, -8)])
				var ear_r := PackedVector2Array([c + Vector2(9, -4), c + Vector2(7, -11), c + Vector2(2, -8)])
				draw_colored_polygon(ear_l, Color.WHITE)
				draw_colored_polygon(ear_r, Color.WHITE)
				draw_rect(Rect2(c + Vector2(-4, 7), Vector2(8, 6)), Color.WHITE, true)

			"ai_spark":
				var rgb_col := Color.from_hsv(fmod(anim_t * 0.25, 1.0), 0.85, 1.0)
				draw_rect(r, Color(0.06, 0.09, 0.16), true)
				draw_arc(c, 15.0, 0.0, TAU, 36, rgb_col, 2.2)
				var star := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(3, -3),
					c + Vector2(11, 0), c + Vector2(3, 3),
					c + Vector2(0, 11), c + Vector2(-3, 3),
					c + Vector2(-11, 0), c + Vector2(-3, -3)
				])
				draw_colored_polygon(star, rgb_col.lightened(0.25))


# ==========================================
# UI STATE & PANELS
# ==========================================
var _save_slots_panel: PanelContainer = null
var _slots_vbox: VBoxContainer = null
var _settings_panel: PanelContainer = null
var _loading_overlay: Control = null
var _loading_bar: ProgressBar = null
var _loading_pct_lbl: Label = null
var _loading_tip_lbl: Label = null
var _loading_brand_lbl: Label = null
var _menu_brand_lbl: Label = null

var _is_loading_scene: bool = false
var _resolved_scene_path: String = ""
var _credit_scroll_idx: int = 0
var _credit_timer: float = 0.0
var _rgb_anim_t: float = 0.0

const CO_DEV_CREDITS: Array[String] = [
	"🤝 SKJ STUDIOS (indipendent game developer):",
	"• Procedural 3D Open-World Terrain, Curved Desert Highway & Jolt Physics Engine",
	"• Realistic Vehicle Mechanics: Crash Deformation, Part Slots, Fluid Tanks & Towing",
	"• Inbuilt  HUD, Tactical Radar, 3D Weapons, Venom & Day/Night Survival",
	"• Smartphone OS: Live Camera, Video Recorder, YouTube Studio, Instagram, Bank & Amazon",
	"• Living Desert Ecosystem: Snakes, Scorpions, Lions, Wolves, Birds, Sand Tornadoes & Night Ghosts",
	"• Roadside Petrol Pumps, Mechanic Garages & Highway Truck Cargo Traffic"
]


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_main_menu_ui()


func _style(bg: Color, border: Color, rad: int = 10, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _btn(txt: String, bg: Color, bd: Color, fsz: int = 15, parent: Node = null) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fsz)
	b.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	var st := _style(bg, bd, 10, 2)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", _style(bg.lightened(0.12), bd.lightened(0.15), 10, 2))
	b.add_theme_stylebox_override("pressed", _style(bg.darkened(0.1), bd, 10, 2))
	if parent != null:
		parent.add_child(b)
	return b


# ==========================================
# RESOLVE SCENE FILE (.TSCN / .SCN / .RES) AUTOMATICALLY
# ==========================================
func _find_valid_world_scene_path() -> String:
	var raw := main_game_scene_path.strip_edges()
	if raw != "" and ResourceLoader.exists(raw):
		return raw

	# Agar extension .tscn likha ho par file .scn ya .res ho toh auto-detect karein
	var base := raw.get_basename() if raw != "" else "res://main"
	for ext in [".scn", ".res", ".tscn"]:
		var candidate = base + ext
		if ResourceLoader.exists(candidate):
			return candidate

	# res:// root mein koi bhi world/main scene (.scn, .res, .tscn) scan karein
	var dir := DirAccess.open("res://")
	if dir != null:
		dir.list_dir_begin()
		var fn := dir.get_next()
		while fn != "":
			if not dir.current_is_dir():
				var low := fn.to_lower()
				if (low.ends_with(".scn") or low.ends_with(".res") or low.ends_with(".tscn")) and not low.contains("menu"):
					if low.contains("main") or low.contains("world") or low.contains("game"):
						return "res://" + fn
			fn = dir.get_next()
		dir.list_dir_end()

	return raw


func _build_main_menu_ui() -> void:
	# Desert Sunset Backdrop
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.05, 0.04, 1.0)
	add_child(bg)

	var horizon_glow := ColorRect.new()
	horizon_glow.anchor_left = 0.0; horizon_glow.anchor_right = 1.0
	horizon_glow.anchor_top = 0.45; horizon_glow.anchor_bottom = 1.0
	horizon_glow.color = Color(0.24, 0.14, 0.06, 0.55)
	add_child(horizon_glow)

	# Responsive HBox Container taaki Play button aur text kabhi ek dusre par overlap na karein!
	var main_hbox := HBoxContainer.new()
	main_hbox.anchor_left = 0.05; main_hbox.anchor_right = 0.95
	main_hbox.anchor_top = 0.08; main_hbox.anchor_bottom = 0.92
	main_hbox.add_theme_constant_override("separation", 28)
	add_child(main_hbox)

	# Left Column: Title, Play, Settings, Exit & Social Links
	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_stretch_ratio = 0.95
	main_hbox.add_child(left_scroll)

	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.add_theme_constant_override("separation", 12)
	left_scroll.add_child(left_v)

	var title := Label.new()
	title.text = game_title_text
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.98, 0.78, 0.34))
	left_v.add_child(title)

	var sub := Label.new()
	sub.text = game_subtitle_text
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
	left_v.add_child(sub)

	var play_b := _btn("▶  PLAY (3 SAVE SLOTS)", Color(0.10, 0.36, 0.18), Color(0.35, 0.95, 0.52), 16, left_v)
	play_b.custom_minimum_size = Vector2(0, 50)
	play_b.pressed.connect(func():
		_refresh_save_slots_ui()
		_save_slots_panel.visible = true
		_settings_panel.visible = false
	)

	var set_b := _btn("⚙  SETTINGS", Color(0.10, 0.15, 0.22), Color(0.45, 0.82, 1.0), 15, left_v)
	set_b.custom_minimum_size = Vector2(0, 46)
	set_b.pressed.connect(func():
		_settings_panel.visible = not _settings_panel.visible
		_save_slots_panel.visible = false
	)

	var exit_b := _btn("✕  EXIT GAME", Color(0.34, 0.09, 0.09), Color(0.95, 0.32, 0.30), 15, left_v)
	exit_b.custom_minimum_size = Vector2(0, 46)
	exit_b.pressed.connect(func(): get_tree().quit())

	# Social Media Links (Grid 2x2 taaki chhoti screen par bhi overlap na ho)
	var soc_lbl := Label.new()
	soc_lbl.text = "COMMUNITY & OFFICIAL LINKS:"
	soc_lbl.add_theme_font_size_override("font_size", 11)
	soc_lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.82))
	left_v.add_child(soc_lbl)

	var soc_grid := GridContainer.new()
	soc_grid.columns = 2
	soc_grid.add_theme_constant_override("h_separation", 8)
	soc_grid.add_theme_constant_override("v_separation", 8)
	left_v.add_child(soc_grid)

	var links := [
		{ "id": "discord", "name": "Discord", "url": discord_url, "col": Color(0.345, 0.396, 0.949) },
		{ "id": "youtube", "name": "YouTube", "url": youtube_url, "col": Color(0.95, 0.15, 0.15) },
		{ "id": "itch", "name": "Itch.io", "url": itch_io_url, "col": Color(0.98, 0.36, 0.36) },
		{ "id": "github", "name": "GitHub", "url": github_url, "col": Color(0.75, 0.78, 0.85) }
	]
	for lk in links:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _style(Color(0.08, 0.10, 0.14, 0.92), lk["col"], 10, 1))
		soc_grid.add_child(card)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		card.add_child(hb)

		var logo := BrandVectorLogo.new(lk["id"], Vector2(28, 28))
		hb.add_child(logo)

		var u_str: String = lk["url"]
		var lb := Button.new()
		lb.text = lk["name"]
		lb.flat = true
		lb.focus_mode = Control.FOCUS_NONE
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		lb.add_theme_font_size_override("font_size", 12)
		lb.pressed.connect(func():
			if u_str.strip_edges() != "":
				OS.shell_open(u_str)
		)
		hb.add_child(lb)

	# Right Column: SKJ STUDIOS + GEMINI RGB Animated Showcase Card
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 1.05
	right_card.add_theme_stylebox_override("panel", _style(Color(0.05, 0.07, 0.11, 0.92), Color(0.38, 0.85, 1.0, 0.65), 14, 2))
	main_hbox.add_child(right_card)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	right_card.add_child(rv)

	var ai_hdr := HBoxContainer.new()
	ai_hdr.add_theme_constant_override("separation", 10)
	rv.add_child(ai_hdr)
	ai_hdr.add_child(BrandVectorLogo.new("ai_spark", Vector2(40, 40)))

	var brand_box := VBoxContainer.new()
	brand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ai_hdr.add_child(brand_box)

	_menu_brand_lbl = Label.new()
	_menu_brand_lbl.text = "SKJ STUDIOS"
	_menu_brand_lbl.add_theme_font_size_override("font_size", 18)
	brand_box.add_child(_menu_brand_lbl)

	var bro_sub := Label.new()
	bro_sub.text = "solo devloper  (game full make in mobile )"
	bro_sub.add_theme_font_size_override("font_size", 11)
	bro_sub.add_theme_color_override("font_color", Color(0.82, 0.86, 0.92))
	brand_box.add_child(bro_sub)

	var credit_list := RichTextLabel.new()
	credit_list.bbcode_enabled = true
	credit_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	credit_list.add_theme_font_size_override("normal_font_size", 12)
	var full_c := ""
	for line in CO_DEV_CREDITS:
		full_c += line + "

"
	credit_list.text = full_c
	rv.add_child(credit_list)

	_build_save_slots_popup()
	_build_settings_popup()
	_build_real_loading_screen()


# ==========================================
# 1. 3-SAVE SLOTS POPUP (LOAD / NEW GAME / DELETE)
# ==========================================
func _build_save_slots_popup() -> void:
	_save_slots_panel = PanelContainer.new()
	_save_slots_panel.anchor_left = 0.5; _save_slots_panel.anchor_right = 0.5
	_save_slots_panel.anchor_top = 0.5; _save_slots_panel.anchor_bottom = 0.5
	_save_slots_panel.offset_left = -260; _save_slots_panel.offset_right = 260
	_save_slots_panel.offset_top = -190; _save_slots_panel.offset_bottom = 190
	_save_slots_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.06, 0.09, 0.98), Color(0.35, 0.95, 0.52, 0.85), 14, 2))
	_save_slots_panel.visible = false
	add_child(_save_slots_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_save_slots_panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var tl := Label.new()
	tl.text = "💾 SELECT SAVE SLOT (3 SLOTS)"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_font_size_override("font_size", 16)
	hdr.add_child(tl)

	var xb := _btn(" ✕ ", Color(0.3, 0.1, 0.1), Color(0.9, 0.3, 0.3), 12, hdr)
	xb.pressed.connect(func(): _save_slots_panel.visible = false)

	_slots_vbox = VBoxContainer.new()
	_slots_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_slots_vbox.add_theme_constant_override("separation", 10)
	vb.add_child(_slots_vbox)


func _refresh_save_slots_ui() -> void:
	for ch in _slots_vbox.get_children():
		ch.queue_free()

	for slot_i in range(1, 4):
		var info: Dictionary = GameSaveManager.get_slot_summary(slot_i)
		var exists := bool(info.get("exists", false))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(Color(0.08, 0.11, 0.16, 0.95), Color(0.45, 0.85, 1.0, 0.5), 10, 1))
		_slots_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if exists:
			var p_info: Dictionary = info.get("player", {})
			lbl.text = "SLOT %d  —  SAVED GAME
Dist: %.2f KM  |  Cash: $%d  |  HP: %d  |  %s" % [
				slot_i,
				float(info.get("distance_km", 0.0)),
				int(p_info.get("money", 450)),
				int(p_info.get("hp", 500)),
				str(info.get("timestamp", ""))
			]
		else:
			lbl.text = "SLOT %d  —  [ EMPTY SLOT ]
Start a brand new Desert Survival journey" % slot_i
		lbl.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl)

		var s_cap := slot_i
		var play_slot_b := _btn("CONTINUE" if exists else "NEW GAME", Color(0.10, 0.34, 0.18), Color(0.35, 0.95, 0.55), 12, row)
		play_slot_b.custom_minimum_size = Vector2(105, 42)
		play_slot_b.pressed.connect(func():
			GameSaveManager.prepare_load_slot(s_cap)
			_start_real_async_loading()
		)

		if exists:
			var del_b := _btn("🗑️ DELETE", Color(0.38, 0.10, 0.10), Color(0.95, 0.32, 0.30), 11, row)
			del_b.custom_minimum_size = Vector2(88, 42)
			del_b.pressed.connect(func():
				GameSaveManager.delete_save_slot(s_cap)
				_refresh_save_slots_ui()
			)


# ==========================================
# 2. PERSISTENT SETTINGS POPUP
# ==========================================
func _build_settings_popup() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.anchor_left = 0.5; _settings_panel.anchor_right = 0.5
	_settings_panel.anchor_top = 0.5; _settings_panel.anchor_bottom = 0.5
	_settings_panel.offset_left = -250; _settings_panel.offset_right = 250
	_settings_panel.offset_top = -185; _settings_panel.offset_bottom = 185
	_settings_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.06, 0.09, 0.98), Color(0.95, 0.76, 0.32, 0.85), 14, 2))
	_settings_panel.visible = false
	add_child(_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_settings_panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var tl := Label.new()
	tl.text = "⚙ GAME SETTINGS (AUTO-SAVED)"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_font_size_override("font_size", 15)
	hdr.add_child(tl)
	var xb := _btn(" SAVE & CLOSE ", Color(0.12, 0.32, 0.18), Color(0.35, 0.95, 0.55), 11, hdr)
	xb.pressed.connect(func():
		GameSaveManager.save_settings()
		_settings_panel.visible = false
	)

	_add_setting_slider(vb, "Look Sensitivity", 0.001, 0.014, 0.0005, float(GameSaveManager.settings["look_sensitivity"]), func(v: float):
		GameSaveManager.settings["look_sensitivity"] = v
		GameSaveManager.save_settings()
	)

	_add_setting_slider(vb, "Master Volume", 0.0, 1.0, 0.05, float(GameSaveManager.settings["master_volume"]), func(v: float):
		GameSaveManager.settings["master_volume"] = v
		GameSaveManager.save_settings()
	)

	_add_setting_cycle(vb, "Render Resolution", ["0.50x (Fast)", "0.75x (Balanced)", "1.00x (Native)", "1.25x (Ultra)"], [0.5, 0.75, 1.0, 1.25], "render_scale")
	_add_setting_cycle(vb, "Real-Time Shadows", ["OFF (High FPS)", "ON (Realistic)"], [false, true], "shadows_enabled")
	_add_setting_cycle(vb, "Max Target FPS", ["30 FPS", "60 FPS", "Unlimited"], [30, 60, 0], "target_fps")


func _add_setting_slider(parent: VBoxContainer, title: String, min_v: float, max_v: float, step_v: float, init_v: float, cb: Callable) -> void:
	var r := HBoxContainer.new()
	parent.add_child(r)
	var l := Label.new(); l.text = title; l.custom_minimum_size = Vector2(180, 0); r.add_child(l)
	var sl := HSlider.new(); sl.min_value = min_v; sl.max_value = max_v; sl.step = step_v; sl.value = init_v; sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(sl)
	sl.value_changed.connect(cb)


func _add_setting_cycle(parent: VBoxContainer, title: String, labels: Array[String], vals: Array, key: String) -> void:
	var r := HBoxContainer.new()
	parent.add_child(r)
	var l := Label.new(); l.text = title; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(l)
	var cur_val = GameSaveManager.settings[key]
	var idx := maxi(0, vals.find(cur_val))
	var state := { "i": idx }
	var b := _btn(labels[idx], Color(0.12, 0.16, 0.22), Color(0.5, 0.75, 1.0), 11, r)
	b.custom_minimum_size = Vector2(150, 32)
	b.pressed.connect(func():
		state["i"] = (int(state["i"]) + 1) % labels.size()
		b.text = labels[int(state["i"])]
		GameSaveManager.settings[key] = vals[int(state["i"])]
		GameSaveManager.save_settings()
	)


# ==========================================
# 3. REAL ASYNC LOADING SCREEN + RGB ANIMATED SKJ STUDIOS + GEMINI
# ==========================================
func _build_real_loading_screen() -> void:
	_loading_overlay = Control.new()
	_loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.z_index = 200
	_loading_overlay.visible = false
	add_child(_loading_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.04, 0.06, 1.0)
	_loading_overlay.add_child(bg)

	var center_v := VBoxContainer.new()
	center_v.anchor_left = 0.15; center_v.anchor_right = 0.85
	center_v.anchor_top = 0.20; center_v.anchor_bottom = 0.84
	center_v.alignment = BoxContainer.ALIGNMENT_CENTER
	center_v.add_theme_constant_override("separation", 16)
	_loading_overlay.add_child(center_v)

	var logo_r := HBoxContainer.new()
	logo_r.alignment = BoxContainer.ALIGNMENT_CENTER
	logo_r.add_theme_constant_override("separation", 14)
	center_v.add_child(logo_r)
	logo_r.add_child(BrandVectorLogo.new("ai_spark", Vector2(46, 46)))

	_loading_brand_lbl = Label.new()
	_loading_brand_lbl.text = "SKJ STUDIOS"
	_loading_brand_lbl.add_theme_font_size_override("font_size", 24)
	logo_r.add_child(_loading_brand_lbl)

	var sub_b := Label.new()
	sub_b.text = "DEV LOG: this game full devlopment in mobile phone only "
	sub_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_b.add_theme_font_size_override("font_size", 13)
	sub_b.add_theme_color_override("font_color", Color(0.85, 0.88, 0.94))
	center_v.add_child(sub_b)

	_loading_tip_lbl = Label.new()
	_loading_tip_lbl.text = CO_DEV_CREDITS[0]
	_loading_tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loading_tip_lbl.add_theme_font_size_override("font_size", 14)
	_loading_tip_lbl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.42))
	center_v.add_child(_loading_tip_lbl)

	_loading_bar = ProgressBar.new()
	_loading_bar.min_value = 0.0
	_loading_bar.max_value = 100.0
	_loading_bar.value = 0.0
	_loading_bar.custom_minimum_size = Vector2(0, 22)
	center_v.add_child(_loading_bar)

	_loading_pct_lbl = Label.new()
	_loading_pct_lbl.text = "LOADING WORLD... 0%"
	_loading_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_pct_lbl.add_theme_font_size_override("font_size", 13)
	center_v.add_child(_loading_pct_lbl)


func _start_real_async_loading() -> void:
	_resolved_scene_path = _find_valid_world_scene_path()
	if _resolved_scene_path == "" or not ResourceLoader.exists(_resolved_scene_path):
		push_error("Main world scene (.scn / .res / .tscn) not found at: " + main_game_scene_path)
		return

	_save_slots_panel.visible = false
	_settings_panel.visible = false
	_loading_overlay.visible = true
	_is_loading_scene = true
	_credit_scroll_idx = 0
	_credit_timer = 0.0
	ResourceLoader.load_threaded_request(_resolved_scene_path)


func _process(delta: float) -> void:
	# Smooth Animated RGB Rainbow Glow for "SKJ STUDIOS + GEMINI"
	_rgb_anim_t += delta * 0.45
	var rgb_col := Color.from_hsv(fmod(_rgb_anim_t, 1.0), 0.82, 1.0)
	if is_instance_valid(_menu_brand_lbl):
		_menu_brand_lbl.add_theme_color_override("font_color", rgb_col)
	if is_instance_valid(_loading_brand_lbl):
		_loading_brand_lbl.add_theme_color_override("font_color", rgb_col)

	if not _is_loading_scene:
		return

	_credit_timer += delta
	if _credit_timer >= 1.4:
		_credit_timer = 0.0
		_credit_scroll_idx = (_credit_scroll_idx + 1) % CO_DEV_CREDITS.size()
		_loading_tip_lbl.text = CO_DEV_CREDITS[_credit_scroll_idx]

	var progress := []
	var status := ResourceLoader.load_threaded_get_status(_resolved_scene_path, progress)
	var pct := 0.0
	if progress.size() > 0:
		pct = float(progress[0]) * 100.0

	_loading_bar.value = maxf(_loading_bar.value, pct)
	_loading_pct_lbl.text = "LOADING OPEN-WORLD (%s)... %d%%" % [_resolved_scene_path.get_file(), int(_loading_bar.value)]


	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_loading_bar.value = 100.0
		_loading_pct_lbl.text = "READY! 100%"
		_is_loading_scene = false
		var packed := ResourceLoader.load_threaded_get(_resolved_scene_path) as PackedScene
		var tree := get_tree()
		if packed != null and tree != null:
			tree.process_frame.connect(func(): GameSaveManager.apply_pending_save_to_world(), CONNECT_ONE_SHOT)
			tree.change_scene_to_packed(packed)
