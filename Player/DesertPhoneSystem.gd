extends Control
class_name DesertPhoneSystem

signal phone_toggled(is_open: bool)

# ==========================================
# VECTOR APP ICON RENDERER (REALISTIC LOGOS)
# ==========================================
class RealisticAppIcon extends Control:
	var app_id: String = ""

	func _init(p_id: String) -> void:
		app_id = p_id
		custom_minimum_size = Vector2(44, 44)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: Vector2 = size
		if s.x < 10.0 or s.y < 10.0:
			s = Vector2(44, 44)
		var r := Rect2(Vector2.ZERO, s)
		var c: Vector2 = s * 0.5

		match app_id:
			"youtube":
				draw_rect(r, Color(0.96, 0.04, 0.04), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-6.0, -8.5), c + Vector2(10.0, 0.0), c + Vector2(-6.0, 8.5)]), Color.WHITE)
			"yt_studio":
				draw_rect(r, Color(0.14, 0.14, 0.16), true)
				draw_circle(c, 15.0, Color(0.95, 0.08, 0.12))
				draw_arc(c, 15.0, 0.0, TAU, 32, Color.WHITE, 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-4.5, -6.5), c + Vector2(7.5, 0.0), c + Vector2(-4.5, 6.5)]), Color.WHITE)
			"instagram":
				draw_rect(r, Color(0.84, 0.16, 0.48), true)
				draw_rect(Rect2(Vector2(0, s.y * 0.55), Vector2(s.x, s.y * 0.45)), Color(0.96, 0.52, 0.16, 0.85), true)
				draw_rect(Rect2(Vector2.ZERO, Vector2(s.x * 0.5, s.y * 0.45)), Color(0.45, 0.18, 0.78, 0.75), true)
				draw_rect(Rect2(Vector2(9, 9), s - Vector2(18, 18)), Color.WHITE, false, 2.2)
				draw_arc(c, 6.8, 0.0, TAU, 28, Color.WHITE, 2.2)
				draw_circle(c + Vector2(8.0, -8.0), 1.8, Color.WHITE)
			"creator_hub":
				draw_rect(r, Color(0.18, 0.08, 0.34), true)
				draw_rect(Rect2(c + Vector2(-10, 0), Vector2(4, 9)), Color(0.98, 0.42, 0.72), true)
				draw_rect(Rect2(c + Vector2(-2, -6), Vector2(4, 15)), Color(0.35, 0.85, 1.0), true)
				draw_rect(Rect2(c + Vector2(6, -11), Vector2(4, 20)), Color(0.45, 1.0, 0.62), true)
			"livestream":
				draw_rect(r, Color(0.55, 0.06, 0.22), true)
				draw_arc(c, 13.0, deg_to_rad(-45), deg_to_rad(45), 16, Color.WHITE, 2.2)
				draw_arc(c, 13.0, deg_to_rad(135), deg_to_rad(225), 16, Color.WHITE, 2.2)
				draw_circle(c, 4.5, Color(1.0, 0.2, 0.2))
			"recharge":
				draw_rect(r, Color(0.06, 0.32, 0.74), true)
				draw_arc(c + Vector2(0, 4), 13.0, deg_to_rad(210), deg_to_rad(330), 18, Color.WHITE, 2.4)
				draw_arc(c + Vector2(0, 4), 8.0, deg_to_rad(210), deg_to_rad(330), 14, Color(0.45, 0.95, 1.0), 2.2)
				draw_line(c + Vector2(0, 2), c + Vector2(0, 12), Color.WHITE, 2.6)
				draw_circle(c + Vector2(0, 2), 2.5, Color(1.0, 0.85, 0.25))
			"twitter":
				draw_rect(r, Color(0.06, 0.08, 0.11), true)
				draw_line(c + Vector2(-9, -9), c + Vector2(9, 9), Color.WHITE, 3.0)
				draw_line(c + Vector2(9, -9), c + Vector2(-9, 9), Color(0.28, 0.72, 1.0), 2.4)
			"game_engine":
				draw_rect(r, Color(0.14, 0.28, 0.48), true)
				draw_arc(c, 11.0, 0.0, TAU, 24, Color(0.45, 0.90, 1.0), 2.6)
				draw_circle(c + Vector2(-4, -2), 2.2, Color.WHITE)
				draw_circle(c + Vector2(4, -2), 2.2, Color.WHITE)
				draw_line(c + Vector2(-6, 4), c + Vector2(6, 4), Color.WHITE, 2.2)
			"discord":
				draw_rect(r, Color(0.345, 0.396, 0.949), true)
				var visor := PackedVector2Array([
					c + Vector2(-11, -6), c + Vector2(11, -6),
					c + Vector2(13, 6), c + Vector2(6, 9),
					c + Vector2(4, 6), c + Vector2(-4, 6),
					c + Vector2(-6, 9), c + Vector2(-13, 6)
				])
				draw_colored_polygon(visor, Color.WHITE)
				draw_circle(c + Vector2(-4.5, 0.5), 2.3, Color(0.345, 0.396, 0.949))
				draw_circle(c + Vector2(4.5, 0.5), 2.3, Color(0.345, 0.396, 0.949))
			"call":
				draw_rect(r, Color(0.08, 0.58, 0.24), true)
				draw_arc(c + Vector2(4, 4), 13.0, deg_to_rad(190), deg_to_rad(260), 18, Color.WHITE, 4.5)
				draw_circle(c + Vector2(-6, -3), 3.2, Color.WHITE)
				draw_circle(c + Vector2(3, -9), 3.2, Color.WHITE)
			"scanner":
				draw_rect(r, Color(0.06, 0.24, 0.32), true)
				draw_arc(c, 13.0, 0.0, TAU, 28, Color(0.25, 0.95, 0.85), 2.0)
				draw_line(c, c + Vector2(9, -9), Color(0.45, 1.0, 0.92), 2.2)
			"flashlight":
				draw_rect(r, Color(0.24, 0.20, 0.06), true)
				draw_rect(Rect2(c + Vector2(-4, -2), Vector2(8, 12)), Color(0.85, 0.88, 0.92), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -8), c + Vector2(7, -8), c + Vector2(4, -2), c + Vector2(-4, -2)]), Color(1.0, 0.84, 0.22))
			"bank":
				draw_rect(r, Color(0.06, 0.36, 0.22), true)
				draw_arc(c, 13.0, 0.0, TAU, 28, Color(0.45, 1.0, 0.68), 2.2)
				draw_line(c + Vector2(0, -8), c + Vector2(0, 8), Color.WHITE, 2.2)
			"amazon":
				draw_rect(r, Color(0.11, 0.15, 0.21), true)
				draw_arc(c + Vector2(0, -3), 7.5, 0.0, TAU, 24, Color.WHITE, 2.6)
				draw_arc(c + Vector2(0, 4), 12.0, deg_to_rad(20.0), deg_to_rad(160.0), 20, Color(1.0, 0.62, 0.06), 2.5)
			"google":
				draw_rect(r, Color(0.96, 0.97, 0.99), true)
				draw_arc(c, 11.5, deg_to_rad(-40), deg_to_rad(45), 16, Color(0.26, 0.52, 0.96), 3.8)
				draw_arc(c, 11.5, deg_to_rad(45), deg_to_rad(145), 16, Color(0.20, 0.66, 0.33), 3.8)
				draw_arc(c, 11.5, deg_to_rad(145), deg_to_rad(225), 16, Color(0.98, 0.74, 0.02), 3.8)
				draw_arc(c, 11.5, deg_to_rad(225), deg_to_rad(315), 16, Color(0.92, 0.26, 0.21), 3.8)
			"camera":
				draw_rect(r, Color(0.18, 0.21, 0.26), true)
				draw_circle(c, 12.0, Color(0.08, 0.10, 0.14))
				draw_circle(c, 6.0, Color(0.22, 0.65, 0.95))
			"video":
				draw_rect(r, Color(0.22, 0.09, 0.14), true)
				draw_rect(Rect2(c + Vector2(-12, -7), Vector2(16, 14)), Color.WHITE, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(4, -4), c + Vector2(12, -8), c + Vector2(12, 8), c + Vector2(4, 4)]), Color.WHITE)
				draw_circle(c + Vector2(-6, -2), 2.3, Color(1.0, 0.2, 0.2))
			"gallery":
				draw_rect(r, Color(0.16, 0.44, 0.86), true)
				draw_colored_polygon(PackedVector2Array([Vector2(6, s.y - 8), Vector2(18, 18), Vector2(30, s.y - 8)]), Color(0.92, 0.96, 1.0))
				draw_circle(Vector2(32, 13), 3.3, Color(1.0, 0.84, 0.24))
			"mp3":
				draw_rect(r, Color(0.08, 0.26, 0.18), true)
				draw_circle(c + Vector2(-4, 7), 4.2, Color(0.32, 0.96, 0.58))
				draw_line(c + Vector2(0, 7), c + Vector2(0, -10), Color(0.32, 0.96, 0.58), 2.8)
			"tow":
				draw_rect(r, Color(0.85, 0.44, 0.08), true)
				draw_line(c + Vector2(-10, 8), c + Vector2(6, -8), Color.WHITE, 3.0)
				draw_arc(c + Vector2(6, 6), 4.0, 0.0, PI * 1.5, 14, Color.WHITE, 2.2)


# ==========================================
# FINGERPRINT SCANNER ICON (LOCK SCREEN)
# ==========================================
class FingerprintVectorWidget extends Control:
	var pulse_t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if is_visible_in_tree():
			pulse_t += delta * 3.0
			queue_redraw()

	func _draw() -> void:
		var s: Vector2 = size
		if s.x < 20.0: s = Vector2(64, 64)
		var c: Vector2 = s * 0.5
		var col: Color = Color(0.28, 0.88, 1.0, 0.65 + 0.35 * sin(pulse_t))
		draw_circle(c, 28.0, Color(0.08, 0.16, 0.26, 0.95))
		draw_arc(c, 28.0, 0.0, TAU, 36, col, 2.4)
		for r in [20.0, 15.0, 10.0, 5.0]:
			draw_arc(c, r, deg_to_rad(-140), deg_to_rad(140), 22, col, 1.8)


# ==========================================
# TOUCH-DRAG SMOOTH SCROLL CONTAINER HELPER
# ==========================================
class SmoothTouchScroll extends ScrollContainer:
	var _dragging: bool = false
	var _last_y: float = 0.0

	func _init() -> void:
		horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		mouse_filter = Control.MOUSE_FILTER_PASS
		follow_focus = false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			var st: InputEventScreenTouch = event as InputEventScreenTouch
			_dragging = st.pressed
			_last_y = st.position.y
		elif event is InputEventScreenDrag and _dragging:
			var sd: InputEventScreenDrag = event as InputEventScreenDrag
			var dy: float = sd.position.y - _last_y
			_last_y = sd.position.y
			scroll_vertical -= int(dy)
			accept_event()


# ==========================================
# MAIN SMARTPHONE OS CONTROLLER
# ==========================================
const ROOT_FOLDER_NAME := "DriveBeyondHorizon"
const MEDIA_FOLDER_NAME := "DriveBeyondHorizon/Media"
const MUSIC_FOLDER_NAME := "DriveBeyondHorizon/Music"
const MEDIA_ENC_KEY := "DBH_SKJ_Studio_2026_SecureKey!"

var player: CharacterBody3D = null
var phone_panel: PanelContainer = null
var header_lbl: Label = null
var screen_box: Control = null

# Lock Screen + Audio Notifications
var lock_screen_panel: PanelContainer = null
var _lock_time_lbl: Label = null
var _lock_notif_vbox: VBoxContainer = null
var is_locked: bool = true
var notifications: Array[Dictionary] = []
var _notif_sfx_player: AudioStreamPlayer = null
var _notif_chime_wav: AudioStreamWAV = null
var _top_banner_panel: PanelContainer = null
var _top_banner_lbl: Label = null

# Home & Apps
var home_scroll: SmoothTouchScroll = null
var home_grid: GridContainer = null
var app_pages: Dictionary = {}
var current_app: String = "home"

# Torch & Camera Flash
var _flash_overlay: ColorRect = null
var _phone_torch_light: SpotLight3D = null
var _torch_on: bool = false

# Media Storage (Saved to Storage/SKJ desert survival Media)
var saved_photos: Array[Dictionary] = []
var saved_videos: Array[Dictionary] = []
var _black_fallback_tex: ImageTexture = null

# Real Front Camera Support
var _use_real_front_cam: bool = false
var _front_cam_btn: Button = null
var _cam_feed: CameraFeed = null
var _cam_feed_tex: CameraTexture = null

# Multi-Selection Arrays & Cross-Platform Link Toggle
var _yt_selected_media: Array[Dictionary] = []
var _yt_attach_links: bool = false
var _insta_selected_media: Array[Dictionary] = []
var _ig_attach_links: bool = false
var _tw_attach_links: bool = false

# Mobile SIM Data & Recharge System
var data_balance_mb: float = 1500.0
var network_speed_kbs: float = 950.0
var network_bars_txt: String = "📶 4G"
var _net_fluctuate_t: float = 0.0
var upload_queue: Array[Dictionary] = []
var _yt_upload_status_lbl: Label = null
var _ig_upload_status_lbl: Label = null

# SEPARATE PLATFORM METRICS (₹ RUPEES)
var yt_subscribers: int = 0
var yt_total_views: int = 0
var yt_monetized: bool = false

var ig_followers: int = 0
var ig_total_views: int = 0
var ig_monetized: bool = false

var tw_followers: int = 1
var pending_creator_balance: int = 0
var pending_usd_balance: float = 0.0
var yt_paid_views: int = 0
var ig_paid_views: int = 0
const USD_PER_1K_VIEWS: float = 5.0
const USD_TO_INR_RATE: float = 96.0
const PAYTM_FEE_RATE: float = 0.05
var bank_transactions: Array[String] = ["+ ₹40,000 Initial Account Balance"]

var yt_posts: Array[Dictionary] = []
var insta_posts: Array[Dictionary] = []
var tweets: Array[Dictionary] = []
var published_games: Array[Dictionary] = []

# Fixed Deposit (FD) & Share Market State
var fd_deposits: Array[Dictionary] = []
var stocks: Array[Dictionary] = [
	{ "sym": "SKJ", "name": "SKJ Studios Tech", "price": 1200.0, "owned": 0, "prev": 1200.0 },
	{ "sym": "DSRT", "name": "Desert Oil & Fuel", "price": 850.0, "owned": 0, "prev": 850.0 },
	{ "sym": "AUTO", "name": "Offroad Motors", "price": 1500.0, "owned": 0, "prev": 1500.0 },
	{ "sym": "SOLR", "name": "Sahara Solar Grid", "price": 600.0, "owned": 0, "prev": 600.0 }
]
var _market_timer: float = 0.0

# Live Stream State
var _is_live_streaming: bool = false
var _live_platform: String = "YouTube"
var _live_viewers: int = 0
var _live_earned: int = 0
var _live_accum: float = 0.0
var _live_status_lbl: Label = null
var _live_chat_vbox: VBoxContainer = null
var _live_start_btn: Button = null
var _floating_live_pill: Button = null

# Video Recording & Playback State
var _rec_overlay_layer: CanvasLayer = null
var _floating_rec_pill: Button = null
var _is_recording: bool = false
var _rec_accum: float = 0.0
var _rec_frames: Array[ImageTexture] = []
var _vid_status_lbl: Label = null
var _vid_rec_btn: Button = null
var _vid_player_rect: TextureRect = null
var _vid_list_vbox: VBoxContainer = null
var _playing_clip_idx: int = -1
var _playing_frame_idx: int = 0
var _playing_accum: float = 0.0

var _cam_preview: TextureRect = null
var _cam_timer: float = 0.0
var _gallery_vbox: VBoxContainer = null

# App UI Refs
var _yt_sub_lbl: Label = null
var _yt_sel_lbl: Label = null
var _yt_picker_vbox: VBoxContainer = null
var _yt_title_edit: LineEdit = null
var _yt_boost_amt_btn: Button = null
var _yt_boost_idx: int = 0
var _yt_feed_vbox: VBoxContainer = null
var _yt_watch_box: VBoxContainer = null
var _yt_watch_rect: TextureRect = null
var _yt_watch_meta: Label = null
var _yt_watch_comments: RichTextLabel = null
var _watching_yt_idx: int = -1

var _yt_studio_lbl: RichTextLabel = null
var _other_studio_lbl: RichTextLabel = null

var _ig_sub_lbl: Label = null
var _ig_sel_lbl: Label = null
var _ig_picker_vbox: VBoxContainer = null
var _ig_cap_edit: LineEdit = null
var _ig_boost_amt_btn: Button = null
var _ig_boost_idx: int = 0
var _ig_feed_vbox: VBoxContainer = null
var _ig_watch_box: VBoxContainer = null
var _ig_watch_rect: TextureRect = null
var _ig_watch_comments: RichTextLabel = null
var _watching_ig_idx: int = -1

const BOOST_PACKAGES: Array[int] = [300, 500, 1000, 2500, 5000]

var _tw_sub_lbl: Label = null
var _tw_edit: LineEdit = null
var _tw_feed_vbox: VBoxContainer = null

var _ge_title_edit: LineEdit = null
var _ge_genre_btn: Button = null
var _ge_genres: Array[String] = ["3D Car Survival", "Desert Racing", "Zombie Shooter", "Tycoon Sim"]
var _ge_genre_idx: int = 0
var _ge_prog_bar: ProgressBar = null
var _ge_status_lbl: Label = null
var _ge_games_vbox: VBoxContainer = null
var _ge_building: bool = false
var _ge_build_t: float = 0.0

var _rech_bal_lbl: Label = null
var _rech_data_lbl: Label = null

var _amz_tab: String = "buy"
var _amz_bal_lbl: Label = null
var _amz_status_lbl: Label = null
var _amz_list_vbox: VBoxContainer = null

var _discord_server_lbl: Label = null
var _discord_chat_vbox: VBoxContainer = null
var _discord_msg_edit: LineEdit = null
var _discord_servers: Array[String] = ["SKJ Studios Official", "Desert Survival India", "Offroad Van Builders", "Godot Mobile Devs"]
var _discord_cur_srv: String = "SKJ Studios Official"
var _call_status_lbl: Label = null
var _help_call_active: bool = false
var _scan_res_vbox: VBoxContainer = null
var _bank_bal_lbl: Label = null
var _bank_usd_lbl: Label = null
var _bank_pend_lbl: Label = null
var _bank_fd_lbl: Label = null
var _bank_stock_vbox: VBoxContainer = null
var _bank_tx_vbox: VBoxContainer = null
var _google_search_edit: LineEdit = null
var _google_res_vbox: VBoxContainer = null
var _mp3_lbl: Label = null
var _mp3_folder_dialog: FileDialog = null
var _tow_lbl: Label = null


func setup(p_player: CharacterBody3D, hud_parent: Control) -> void:
	player = p_player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_parent.add_child(self)

	_create_black_fallback_texture()
	_ensure_media_storage_dir()
	_load_existing_media_from_storage()
	_build_notification_audio()

	_flash_overlay = ColorRect.new()
	_flash_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_overlay.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_overlay.z_index = 200
	hud_parent.add_child(_flash_overlay)

	_rec_overlay_layer = CanvasLayer.new()
	_rec_overlay_layer.name = "CleanRecordingControlsLayer"
	_rec_overlay_layer.layer = 135
	player.add_child(_rec_overlay_layer)

	_floating_rec_pill = _btn("⏹ STOP REC (0.0s)", Color(0.82, 0.06, 0.08, 0.96), Color(1.0, 0.45, 0.45), 12, _rec_overlay_layer)
	_floating_rec_pill.anchor_left = 0.5; _floating_rec_pill.anchor_right = 0.5
	_floating_rec_pill.offset_left = -92; _floating_rec_pill.offset_right = 92
	_floating_rec_pill.offset_top = 14; _floating_rec_pill.offset_bottom = 48
	_floating_rec_pill.visible = false
	_bind_tap(_floating_rec_pill, _stop_recording_and_reopen_phone)

	_floating_live_pill = _btn("🔴 LIVE: 0 | ₹0", Color(0.68, 0.06, 0.24, 0.94), Color(1.0, 0.45, 0.65), 11, _rec_overlay_layer)
	_floating_live_pill.anchor_left = 0.5; _floating_live_pill.anchor_right = 0.5
	_floating_live_pill.offset_left = -95; _floating_live_pill.offset_right = 95
	_floating_live_pill.offset_top = 54; _floating_live_pill.offset_bottom = 84
	_floating_live_pill.visible = false
	_bind_tap(_floating_live_pill, func():
		if not is_open(): toggle_phone()
		_unlock_phone()
		open_app("livestream")
	)

	_top_banner_panel = PanelContainer.new()
	_top_banner_panel.anchor_left = 0.5; _top_banner_panel.anchor_right = 0.5
	_top_banner_panel.offset_left = -165; _top_banner_panel.offset_right = 165
	_top_banner_panel.offset_top = 90; _top_banner_panel.offset_bottom = 128
	_top_banner_panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.12, 0.20, 0.95), Color(0.35, 0.90, 1.0), 10, 2))
	_top_banner_panel.visible = false
	_rec_overlay_layer.add_child(_top_banner_panel)

	_top_banner_lbl = Label.new()
	_top_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top_banner_lbl.add_theme_font_size_override("font_size", 11)
	_top_banner_panel.add_child(_top_banner_lbl)

	if is_instance_valid(player):
		var cam: Node3D = player.get_node_or_null("head/Camera3D") as Node3D
		if cam != null:
			_phone_torch_light = SpotLight3D.new()
			_phone_torch_light.light_color = Color(1.0, 0.96, 0.88)
			_phone_torch_light.light_energy = 4.2
			_phone_torch_light.spot_range = 24.0
			_phone_torch_light.spot_angle = 36.0
			_phone_torch_light.visible = false
			cam.add_child(_phone_torch_light)

	tweets = [
		{ "user": "@SKJ_Studios", "text": "Naya Desert Highway update live hai! Live stream & Game Engine try karo 🚀" },
		{ "user": "@DesertTrader", "text": "Aaj DSRT Oil shares upar ja rahe hain, FD aur Stocks mein invest karne ka sahi time hai 📈" }
	]

	add_notification("Welcome to SurvivorOS 4G! Media Folder: %s" % MEDIA_FOLDER_NAME, false)
	_build_phone_shell()


# ==========================================
# STORAGE MEDIA FOLDER ("SKJ desert survival Media") + BLACK FALLBACK
# ==========================================
func _create_black_fallback_texture() -> void:
	var img := Image.create(128, 72, false, Image.FORMAT_RGBA8)
	img.fill(Color.BLACK)
	_black_fallback_tex = ImageTexture.create_from_image(img)


func _get_external_root() -> String:
	if OS.has_feature("android"):
		var ext_root := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).get_base_dir()
		if ext_root == "" or not DirAccess.dir_exists_absolute(ext_root):
			ext_root = "/storage/emulated/0"
		return ext_root.path_join(ROOT_FOLDER_NAME)
	return "user://%s" % ROOT_FOLDER_NAME


func _get_media_storage_dir() -> String:
	return _get_external_root().path_join("Media")


func get_external_music_dir() -> String:
	return _get_external_root().path_join("Music")


func _ensure_media_storage_dir() -> String:
	if OS.has_feature("android"):
		OS.request_permissions()
	var root_p := _get_external_root()
	var dir_path := _get_media_storage_dir()
	var mus_path := get_external_music_dir()
	for d in [root_p, dir_path, mus_path]:
		if not DirAccess.dir_exists_absolute(d):
			DirAccess.make_dir_recursive_absolute(d)
	return dir_path


func _save_encrypted_png(file_path: String, img: Image) -> bool:
	if img == null or img.is_empty():
		return false
	var buf := img.save_png_to_buffer()
	var f := FileAccess.open_encrypted_with_pass(file_path, FileAccess.WRITE, MEDIA_ENC_KEY)
	if f != null:
		f.store_buffer(buf)
		f.close()
		return true
	return false


func _load_encrypted_png(file_path: String) -> ImageTexture:
	if file_path == "" or not FileAccess.file_exists(file_path):
		return null
	var f := FileAccess.open_encrypted_with_pass(file_path, FileAccess.READ, MEDIA_ENC_KEY)
	if f != null:
		var buf := f.get_buffer(f.get_length())
		f.close()
		var img := Image.new()
		if img.load_png_from_buffer(buf) == OK and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


func _resolve_media_tex(file_path: String, fallback_tex: Texture2D) -> Texture2D:
	if file_path != "" and FileAccess.file_exists(file_path):
		if file_path.ends_with(".enc"):
			var enc_tex := _load_encrypted_png(file_path)
			return enc_tex if enc_tex != null else _black_fallback_tex
		var img := Image.load_from_file(file_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
		return _black_fallback_tex
	elif file_path != "":
		return _black_fallback_tex
	return fallback_tex if fallback_tex != null else _black_fallback_tex


func _load_existing_media_from_storage() -> void:
	saved_photos.clear()
	saved_videos.clear()
	var dir_path := _ensure_media_storage_dir()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var fn := dir.get_next()
	while fn != "":
		if not dir.current_is_dir():
			var full_p := dir_path.path_join(fn)
			if fn.begins_with("PHOTO_") and (fn.ends_with(".enc") or fn.ends_with(".png")):
				var tex := _load_encrypted_png(full_p) if fn.ends_with(".enc") else null
				if tex != null:
					saved_photos.append({
						"tex": tex,
						"file_path": full_p,
						"size_mb": 2.8
					})
			elif fn.begins_with("VIDEO_") and (fn.ends_with(".enc") or fn.ends_with(".png")):
				var vtex := _load_encrypted_png(full_p) if fn.ends_with(".enc") else null
				if vtex != null:
					saved_videos.append({
						"title": fn.get_basename(),
						"frames": [vtex],
						"file_path": full_p,
						"duration": 3.0,
						"size_mb": 6.4
					})
		fn = dir.get_next()
	dir.list_dir_end()


func clear_all_media_and_state() -> void:
	saved_photos.clear()
	saved_videos.clear()
	yt_posts.clear()
	insta_posts.clear()
	tweets.clear()
	published_games.clear()
	fd_deposits.clear()
	yt_subscribers = 0
	yt_total_views = 0
	yt_paid_views = 0
	yt_monetized = false
	ig_followers = 0
	ig_total_views = 0
	ig_paid_views = 0
	ig_monetized = false
	tw_followers = 1
	pending_creator_balance = 0
	pending_usd_balance = 0.0
	upload_queue.clear()
	_yt_selected_media.clear()
	_insta_selected_media.clear()
	_watching_yt_idx = -1
	_watching_ig_idx = -1
	_playing_clip_idx = -1
	var dir_path := _get_media_storage_dir()
	var dir := DirAccess.open(dir_path)
	if dir != null:
		dir.list_dir_begin()
		var fn := dir.get_next()
		while fn != "":
			if not dir.current_is_dir():
				dir.remove(fn)
			fn = dir.get_next()
		dir.list_dir_end()
	refresh_all_ui_after_load()


func _build_notification_audio() -> void:
	_notif_sfx_player = AudioStreamPlayer.new()
	add_child(_notif_sfx_player)
	var rate: int = 22050
	var s := PackedFloat32Array(); s.resize(int(0.32 * rate))
	for i in range(s.size()):
		var t: float = float(i) / float(rate)
		var f: float = 659.25 if t < 0.14 else 987.77
		s[i] = sin(TAU * f * t) * exp(-fmod(t, 0.14) * 16.0) * 0.45
	var buf := PackedByteArray(); buf.resize(s.size() * 2)
	for i in range(s.size()): buf.encode_s16(i * 2, int(clampf(s[i], -1.0, 1.0) * 32767.0))
	_notif_chime_wav = AudioStreamWAV.new()
	_notif_chime_wav.format = AudioStreamWAV.FORMAT_16_BITS; _notif_chime_wav.mix_rate = rate; _notif_chime_wav.data = buf


func add_notification(msg: String, play_sound: bool = true) -> void:
	var t_s: String = Time.get_time_string_from_system().substr(0, 5)
	notifications.insert(0, { "time": t_s, "text": msg })
	if notifications.size() > 8:
		notifications.resize(8)
	_refresh_lock_notifications()

	if play_sound:
		if is_instance_valid(_notif_sfx_player) and _notif_chime_wav != null:
			_notif_sfx_player.stream = _notif_chime_wav
			_notif_sfx_player.play()
		if is_instance_valid(_top_banner_panel) and is_instance_valid(_top_banner_lbl):
			_top_banner_lbl.text = "🔔 %s" % msg
			_top_banner_panel.visible = true
			get_tree().create_timer(3.0).timeout.connect(func():
				if is_instance_valid(_top_banner_panel): _top_banner_panel.visible = false
			)


func _bind_tap(btn: BaseButton, cb: Callable) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	var st: Dictionary = { "ms": 0 }
	var run := func():
		var now: int = Time.get_ticks_msec()
		if now - int(st["ms"]) < 180: return
		st["ms"] = now; cb.call()
	btn.pressed.connect(run)
	btn.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed:
			run.call(); btn.accept_event()
	)


func toggle_phone() -> void:
	if not is_instance_valid(phone_panel): return
	phone_panel.visible = not phone_panel.visible
	emit_signal("phone_toggled", phone_panel.visible)
	if phone_panel.visible:
		if is_locked: _show_lock_screen()
		else: open_app("home")
		phone_panel.move_to_front()
	else:
		_playing_clip_idx = -1; _watching_yt_idx = -1; _watching_ig_idx = -1


func is_open() -> bool:
	return is_instance_valid(phone_panel) and phone_panel.visible


func _style(bg: Color, border: Color, rad: int = 10, bw: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg; sb.border_color = border; sb.set_border_width_all(bw); sb.set_corner_radius_all(rad)
	sb.content_margin_left = 8; sb.content_margin_right = 8; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	return sb


func _btn(txt: String, bg: Color, bd: Color, fsz: int = 10, parent: Node = null, toggle: bool = false) -> Button:
	var b := Button.new()
	b.text = txt; b.toggle_mode = toggle; b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fsz)
	b.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	var st: StyleBoxFlat = _style(bg, bd, 8, 1)
	var st_p: StyleBoxFlat = _style(bg.lightened(0.22), Color(0.35, 1.0, 0.65), 8, 2)
	b.add_theme_stylebox_override("normal", st); b.add_theme_stylebox_override("hover", st); b.add_theme_stylebox_override("pressed", st_p)
	if parent != null: parent.add_child(b)
	return b


func _make_scroll(parent: Node) -> SmoothTouchScroll:
	var scr := SmoothTouchScroll.new()
	scr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(scr)
	return scr


# ==========================================
# PHONE SHELL & LOCK SCREEN
# ==========================================
func _build_phone_shell() -> void:
	phone_panel = PanelContainer.new()
	phone_panel.name = "RealisticSmartphone"
	phone_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	phone_panel.z_index = 115
	phone_panel.anchor_left = 0.0; phone_panel.anchor_right = 0.0
	phone_panel.anchor_top = 0.02; phone_panel.anchor_bottom = 0.98
	phone_panel.offset_left = 14.0; phone_panel.offset_right = 336.0
	phone_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.08, 0.98), Color(0.32, 0.78, 1.0, 0.88), 20, 3))
	phone_panel.visible = false
	add_child(phone_panel)

	var root_v := VBoxContainer.new()
	root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; root_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 4); phone_panel.add_child(root_v)

	var top_bar := HBoxContainer.new(); root_v.add_child(top_bar)
	header_lbl = Label.new(); header_lbl.text = "📶 4G • %.1fGB | ₹%d" % [data_balance_mb / 1024.0, player.player_money]
	header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; header_lbl.add_theme_font_size_override("font_size", 9)
	header_lbl.add_theme_color_override("font_color", Color(0.55, 0.92, 1.0)); top_bar.add_child(header_lbl)

	var lock_b: Button = _btn("🔒", Color(0.14, 0.18, 0.26), Color(0.45, 0.8, 1.0), 9, top_bar); lock_b.custom_minimum_size = Vector2(26, 22); _bind_tap(lock_b, _show_lock_screen)
	var x_btn: Button = _btn("✕", Color(0.35, 0.10, 0.12), Color(0.9, 0.3, 0.3), 10, top_bar); x_btn.custom_minimum_size = Vector2(26, 22); _bind_tap(x_btn, toggle_phone)

	screen_box = Control.new()
	screen_box.size_flags_vertical = Control.SIZE_EXPAND_FILL; screen_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; screen_box.clip_contents = true
	root_v.add_child(screen_box)

	_build_lock_screen()

	home_scroll = _make_scroll(screen_box)
	home_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	home_grid = GridContainer.new(); home_grid.columns = 3; home_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_grid.add_theme_constant_override("h_separation", 6); home_grid.add_theme_constant_override("v_separation", 8)
	home_scroll.add_child(home_grid)

	var app_list: Array[Dictionary] = [
		{ "id": "youtube", "name": "YouTube" },
		{ "id": "yt_studio", "name": "YT Studio" },
		{ "id": "instagram", "name": "Instagram" },
		{ "id": "creator_hub", "name": "Social Studio" },
		{ "id": "livestream", "name": "Live Stream" },
		{ "id": "recharge", "name": "Recharge" },
		{ "id": "twitter", "name": "Twitter X" },
		{ "id": "game_engine", "name": "Game Dev" },
		{ "id": "bank", "name": "Bank & FD" },
		{ "id": "amazon", "name": "Amazon" },
		{ "id": "discord", "name": "Discord" },
		{ "id": "call", "name": "Help Call" },
		{ "id": "scanner", "name": "Scanner" },
		{ "id": "google", "name": "Google" },
		{ "id": "camera", "name": "Camera" },
		{ "id": "video", "name": "Video Rec" },
		{ "id": "gallery", "name": "Gallery" },
		{ "id": "flashlight", "name": "Torch" },
		{ "id": "mp3", "name": "MP3 Music" },
		{ "id": "tow", "name": "Tow Truck" }
	]
	for item in app_list:
		var aid: String = str(item["id"])
		var cell := VBoxContainer.new(); cell.alignment = BoxContainer.ALIGNMENT_CENTER; cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cell.custom_minimum_size = Vector2(84, 62); cell.add_theme_constant_override("separation", 2); home_grid.add_child(cell)
		var icon_btn := Button.new(); icon_btn.flat = true; icon_btn.custom_minimum_size = Vector2(44, 44); icon_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var vec_icon := RealisticAppIcon.new(aid); vec_icon.set_anchors_preset(Control.PRESET_FULL_RECT); icon_btn.add_child(vec_icon)
		_bind_tap(icon_btn, func():
			if aid == "flashlight": _toggle_phone_torch()
			else: open_app(aid)
		)
		cell.add_child(icon_btn)
		var lbl := Label.new(); lbl.text = str(item["name"]); lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lbl.add_theme_font_size_override("font_size", 9); cell.add_child(lbl)

	_build_youtube_page()
	_build_yt_studio_page()
	_build_instagram_page()
	_build_creator_hub_page()
	_build_livestream_page()
	_build_recharge_page()
	_build_twitter_page()
	_build_game_engine_page()
	_build_bank_page()
	_build_amazon_page()
	_build_discord_page()
	_build_call_page()
	_build_scanner_page()
	_build_google_page()
	_build_camera_page()
	_build_video_page()
	_build_gallery_page()
	_build_mp3_page()
	_build_tow_page()

	var home_bar: Button = _btn("⌂ UNLOCK / HOME", Color(0.10, 0.16, 0.24), Color(0.45, 0.85, 1.0, 0.75), 10, root_v)
	home_bar.custom_minimum_size = Vector2(0, 26)
	_bind_tap(home_bar, func():
		if is_locked: _unlock_phone()
		else: open_app("home")
	)


func _build_lock_screen() -> void:
	lock_screen_panel = PanelContainer.new(); lock_screen_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	lock_screen_panel.add_theme_stylebox_override("panel", _style(Color(0.03, 0.05, 0.09, 0.98), Color(0.28, 0.72, 1.0, 0.55), 14, 1)); screen_box.add_child(lock_screen_panel)
	var lv := VBoxContainer.new(); lv.size_flags_vertical = Control.SIZE_EXPAND_FILL; lv.alignment = BoxContainer.ALIGNMENT_CENTER; lv.add_theme_constant_override("separation", 5); lock_screen_panel.add_child(lv)
	_lock_time_lbl = Label.new(); _lock_time_lbl.text = Time.get_time_string_from_system().substr(0, 5); _lock_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _lock_time_lbl.add_theme_font_size_override("font_size", 24); _lock_time_lbl.add_theme_color_override("font_color", Color(0.65, 0.94, 1.0)); lv.add_child(_lock_time_lbl)
	var scr: SmoothTouchScroll = _make_scroll(lv); _lock_notif_vbox = VBoxContainer.new(); _lock_notif_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _lock_notif_vbox.add_theme_constant_override("separation", 4); scr.add_child(_lock_notif_vbox)
	var fp_btn := Button.new(); fp_btn.flat = true; fp_btn.custom_minimum_size = Vector2(64, 64); fp_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var fp_w := FingerprintVectorWidget.new(); fp_w.set_anchors_preset(Control.PRESET_FULL_RECT); fp_btn.add_child(fp_w); _bind_tap(fp_btn, _unlock_phone); lv.add_child(fp_btn)
	var hint_btn: Button = _btn("👆 TAP FINGERPRINT TO UNLOCK", Color(0.08, 0.22, 0.34), Color(0.35, 0.90, 1.0), 9, lv); hint_btn.custom_minimum_size = Vector2(0, 26); _bind_tap(hint_btn, _unlock_phone)


func _refresh_lock_notifications() -> void:
	if not is_instance_valid(_lock_notif_vbox): return
	for ch in _lock_notif_vbox.get_children(): ch.queue_free()
	for n in notifications:
		var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", _style(Color(0.08, 0.12, 0.18, 0.9), Color(0.35, 0.78, 1.0, 0.4), 7, 1)); _lock_notif_vbox.add_child(c)
		var l := Label.new(); l.text = "[%s] %s" % [n["time"], n["text"]]; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", 9); c.add_child(l)


func _show_lock_screen() -> void:
	is_locked = true; _refresh_lock_notifications(); lock_screen_panel.visible = true; lock_screen_panel.move_to_front(); home_scroll.visible = false
	for k in app_pages.keys(): (app_pages[k] as Control).visible = false


func _unlock_phone() -> void:
	is_locked = false; lock_screen_panel.visible = false; open_app("home")


func refresh_all_ui_after_load() -> void:
	if is_instance_valid(header_lbl) and is_instance_valid(player):
		header_lbl.text = "%s %.1fGB | ₹%d" % [network_bars_txt, data_balance_mb / 1024.0, player.player_money]
	_refresh_youtube_feed()
	_refresh_yt_studio()
	_refresh_instagram_feed()
	_refresh_creator_hub()
	_refresh_recharge_ui()
	_refresh_twitter_feed()
	_refresh_published_games()
	_refresh_bank_ui()
	_refresh_amazon_ui()


func open_app(app_id: String) -> void:
	if is_locked: _show_lock_screen(); return
	current_app = app_id; _playing_clip_idx = -1; _watching_yt_idx = -1; _watching_ig_idx = -1
	lock_screen_panel.visible = false
	home_scroll.visible = (app_id == "home")
	if app_id == "home": home_scroll.move_to_front()
	for k in app_pages.keys():
		var pg: Control = app_pages[k] as Control
		pg.visible = (str(k) == app_id)
		if pg.visible: pg.move_to_front()

	match app_id:
		"youtube": _yt_watch_box.visible = false; _yt_picker_vbox.visible = false; _refresh_youtube_feed()
		"yt_studio": _refresh_yt_studio()
		"instagram": _ig_watch_box.visible = false; _ig_picker_vbox.visible = false; _refresh_instagram_feed()
		"creator_hub": _refresh_creator_hub()
		"recharge": _refresh_recharge_ui()
		"twitter": _refresh_twitter_feed()
		"game_engine": _refresh_published_games()
		"discord": _refresh_discord_chat()
		"scanner": _do_scan()
		"bank": _refresh_bank_ui()
		"amazon": _refresh_amazon_ui()
		"google": _refresh_google_ui("")
		"gallery": _refresh_gallery_ui()
		"video": _refresh_video_list()
		"mp3": _refresh_mp3_ui()
		"tow": _tow_lbl.text = "Bank Balance: ₹%d\nTow Crane Charge: ₹%d" % [player.player_money, player.tow_service_cost]


# ==========================================
# 1. RECHARGE APP
# ==========================================
func _build_recharge_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 6); pg.visible = false; screen_box.add_child(pg); app_pages["recharge"] = pg
	var hdr := Label.new(); hdr.text = "📶 4G SIM & DATA RECHARGE (INDIA)"; hdr.add_theme_font_size_override("font_size", 11); hdr.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0)); pg.add_child(hdr)

	_rech_bal_lbl = Label.new(); _rech_bal_lbl.text = "Wallet Balance: ₹%d" % player.player_money; _rech_bal_lbl.add_theme_font_size_override("font_size", 10); pg.add_child(_rech_bal_lbl)
	_rech_data_lbl = Label.new(); _rech_data_lbl.text = "Remaining 4G Data: %.0f MB" % data_balance_mb; _rech_data_lbl.add_theme_font_size_override("font_size", 11); _rech_data_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62)); pg.add_child(_rech_data_lbl)

	var packs: Array[Dictionary] = [
		{ "name": "1.5 GB High-Speed 4G Pack", "mb": 1536.0, "price": 199 },
		{ "name": "3 GB Daily Booster Pack", "mb": 3072.0, "price": 299 },
		{ "name": "6 GB Creator Upload Pack", "mb": 6144.0, "price": 499 },
		{ "name": "15 GB Ultra Live-Stream Pack", "mb": 15360.0, "price": 999 }
	]
	for pk in packs:
		var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", _style(Color(0.08, 0.12, 0.20), Color(0.35, 0.78, 1.0, 0.5), 8, 1)); pg.add_child(c)
		var r := HBoxContainer.new(); c.add_child(r)
		var l := Label.new(); l.text = "%s\nPrice: ₹%d" % [pk["name"], int(pk["price"])]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 10); r.add_child(l)
		var pk_cap: Dictionary = pk
		var rb: Button = _btn("RECHARGE ₹%d" % int(pk["price"]), Color(0.08, 0.36, 0.72), Color(0.45, 0.88, 1.0), 9, r)
		_bind_tap(rb, func():
			var cost: int = int(pk_cap["price"])
			if player.player_money < cost:
				player.show_toast("❌ Recharge ke liye ₹%d chahiye!" % cost, Color(1.0, 0.35, 0.35))
				return
			player.add_money(-cost)
			data_balance_mb += float(pk_cap["mb"])
			log_bank_expense("4G Recharge: %s" % pk_cap["name"], cost)
			add_notification("📶 Recharge Successful! +%.0f MB 4G Data added" % float(pk_cap["mb"]), true)
			_refresh_recharge_ui()
		)


func _refresh_recharge_ui() -> void:
	if is_instance_valid(_rech_bal_lbl): _rech_bal_lbl.text = "Wallet Balance: ₹%d" % player.player_money
	if is_instance_valid(_rech_data_lbl): _rech_data_lbl.text = "Remaining 4G Data: %.0f MB (%.2f GB)" % [data_balance_mb, data_balance_mb / 1024.0]


# ==========================================
# 2. YOUTUBE APP (REAL-TIME AI COMMENTS + SUBSCRIBER SPEED MULTIPLIER)
# ==========================================
func _build_youtube_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 4); pg.visible = false; screen_box.add_child(pg); app_pages["youtube"] = pg
	var hdr_p := PanelContainer.new(); hdr_p.add_theme_stylebox_override("panel", _style(Color(0.68, 0.05, 0.05), Color(1.0, 0.25, 0.25), 8, 1)); pg.add_child(hdr_p)
	var hdr_r := HBoxContainer.new(); hdr_p.add_child(hdr_r)
	_yt_sub_lbl = Label.new(); _yt_sub_lbl.text = "▶ YouTube | %d Subs" % yt_subscribers; _yt_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _yt_sub_lbl.add_theme_font_size_override("font_size", 10); hdr_r.add_child(_yt_sub_lbl)
	var sel_btn: Button = _btn("+ SELECT", Color(0.14, 0.16, 0.22), Color(1.0, 0.4, 0.4), 9, hdr_r); _bind_tap(sel_btn, _open_yt_media_picker)

	_yt_picker_vbox = VBoxContainer.new(); _yt_picker_vbox.visible = false; pg.add_child(_yt_picker_vbox)

	var up_r := HBoxContainer.new(); pg.add_child(up_r)
	_yt_title_edit = LineEdit.new(); _yt_title_edit.placeholder_text = "YouTube Video title..."; _yt_title_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _yt_title_edit.add_theme_font_size_override("font_size", 10); up_r.add_child(_yt_title_edit)
	var up_btn: Button = _btn("UPLOAD", Color(0.82, 0.08, 0.08), Color(1.0, 0.45, 0.45), 10, up_r); _bind_tap(up_btn, _confirm_yt_upload)

	var opt_r := HBoxContainer.new(); pg.add_child(opt_r)
	var link_b: Button = _btn("🔗 Links: OFF", Color(0.14, 0.18, 0.28), Color(0.45, 0.82, 1.0), 9, opt_r, true)
	link_b.toggled.connect(func(on: bool): _yt_attach_links = on; link_b.text = "🔗 Links: %s" % ("ON" if on else "OFF"))

	_yt_boost_amt_btn = _btn("Boost Plan: ₹300 (1m)", Color(0.12, 0.28, 0.18), Color(0.35, 0.95, 0.55), 9, opt_r)
	_yt_boost_amt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bind_tap(_yt_boost_amt_btn, func():
		_yt_boost_idx = (_yt_boost_idx + 1) % BOOST_PACKAGES.size()
		_yt_boost_amt_btn.text = "Boost Plan: ₹%d (1m)" % BOOST_PACKAGES[_yt_boost_idx]
	)

	_yt_sel_lbl = Label.new(); _yt_sel_lbl.text = "Selected: 0 items"; _yt_sel_lbl.add_theme_font_size_override("font_size", 9); _yt_sel_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35)); pg.add_child(_yt_sel_lbl)
	_yt_upload_status_lbl = Label.new(); _yt_upload_status_lbl.add_theme_font_size_override("font_size", 9); _yt_upload_status_lbl.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0)); _yt_upload_status_lbl.visible = false; pg.add_child(_yt_upload_status_lbl)

	_yt_watch_box = VBoxContainer.new(); _yt_watch_box.visible = false; pg.add_child(_yt_watch_box)
	_yt_watch_rect = TextureRect.new(); _yt_watch_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _yt_watch_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _yt_watch_rect.custom_minimum_size = Vector2(0, 84); _yt_watch_box.add_child(_yt_watch_rect)
	_yt_watch_meta = Label.new(); _yt_watch_meta.add_theme_font_size_override("font_size", 9); _yt_watch_box.add_child(_yt_watch_meta)
	_yt_watch_comments = RichTextLabel.new(); _yt_watch_comments.bbcode_enabled = true; _yt_watch_comments.custom_minimum_size = Vector2(0, 62); _yt_watch_comments.add_theme_font_size_override("normal_font_size", 9); _yt_watch_box.add_child(_yt_watch_comments)

	var scr: SmoothTouchScroll = _make_scroll(pg); _yt_feed_vbox = VBoxContainer.new(); _yt_feed_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _yt_feed_vbox.add_theme_constant_override("separation", 5); scr.add_child(_yt_feed_vbox)


func _open_yt_media_picker() -> void:
	_yt_picker_vbox.visible = not _yt_picker_vbox.visible
	for ch in _yt_picker_vbox.get_children(): ch.queue_free()
	for i in range(saved_videos.size()):
		var v: Dictionary = saved_videos[i]
		var entry: Dictionary = { "is_video": true, "title": v["title"], "frames": v["frames"].duplicate(), "file_path": str(v.get("file_path", "")), "duration": v["duration"], "tex": v["frames"][0] if v["frames"].size() > 0 else _black_fallback_tex, "size_mb": float(v.get("size_mb", 18.5)) }
		var b: Button = _btn("🎥 %s (%.1f MB)" % [v["title"], entry["size_mb"]], Color(0.16, 0.12, 0.20), Color(0.7, 0.4, 1.0), 9, _yt_picker_vbox, true)
		b.toggled.connect(func(on: bool):
			if on: _yt_selected_media.append(entry)
			else: _yt_selected_media.erase(entry)
			_yt_sel_lbl.text = "Selected: %d media file(s)" % _yt_selected_media.size()
		)
	for j in range(saved_photos.size()):
		var p: Dictionary = saved_photos[j]
		var entry2: Dictionary = { "is_video": false, "title": "Photo #%d" % (j + 1), "tex": p["tex"], "file_path": str(p.get("file_path", "")), "frames": [], "duration": 0.0, "size_mb": float(p.get("size_mb", 3.4)) }
		var b2: Button = _btn("📷 Photo #%d (%.1f MB)" % [j + 1, entry2["size_mb"]], Color(0.10, 0.18, 0.24), Color(0.35, 0.8, 1.0), 9, _yt_picker_vbox, true)
		b2.toggled.connect(func(on: bool):
			if on: _yt_selected_media.append(entry2)
			else: _yt_selected_media.erase(entry2)
			_yt_sel_lbl.text = "Selected: %d media file(s)" % _yt_selected_media.size()
		)


func _confirm_yt_upload() -> void:
	if _yt_selected_media.is_empty():
		player.show_toast("❌ Pehle + SELECT se media chunein!", Color(1.0, 0.35, 0.35))
		return
	if data_balance_mb <= 5.0:
		player.show_toast("❌ Mobile Data khatam! Recharge App se pack dalwayein!", Color(1.0, 0.35, 0.35))
		return
	var base_title: String = _yt_title_edit.text.strip_edges()
	for idx in range(_yt_selected_media.size()):
		var m: Dictionary = _yt_selected_media[idx]
		var t_final: String = ("%s #%d" % [base_title, idx + 1]) if (base_title != "" and _yt_selected_media.size() > 1) else (base_title if base_title != "" else str(m["title"]))
		upload_queue.append({ "platform": "youtube", "title": t_final, "caption": "", "media": m, "has_links": _yt_attach_links, "total_kb": float(m.get("size_mb", 6.0)) * 1024.0, "uploaded_kb": 0.0 })
	_yt_selected_media.clear(); _yt_title_edit.text = ""; _yt_picker_vbox.visible = false
	_yt_sel_lbl.text = "Uploading in queue..."


func _boost_yt_post(idx: int) -> void:
	if idx < 0 or idx >= yt_posts.size(): return
	var cost: int = BOOST_PACKAGES[_yt_boost_idx]
	if player.player_money < cost:
		player.show_toast("❌ Boost ke liye ₹%d chahiye!" % cost, Color(1.0, 0.35, 0.35))
		return
	player.add_money(-cost)
	log_bank_expense("YouTube 1-Min Boost", cost)
	var p: Dictionary = yt_posts[idx]
	p["boost_timer"] = 60.0
	p["boost_power"] = float(cost) / 300.0
	add_notification("🚀 YT 1-Min Boost Active (₹%d)!" % cost, true)
	_refresh_youtube_feed()


func _refresh_youtube_feed() -> void:
	if is_instance_valid(_yt_sub_lbl): _yt_sub_lbl.text = "▶ YouTube | %d Subs %s" % [yt_subscribers, "(MONETIZED)" if yt_monetized else ""]
	if not is_instance_valid(_yt_feed_vbox): return
	for ch in _yt_feed_vbox.get_children(): ch.queue_free()
	for i in range(yt_posts.size()):
		var p: Dictionary = yt_posts[i]
		var exp_b: bool = bool(p["expired"])
		var b_rem: float = float(p.get("boost_timer", 0.0))
		var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", _style(Color(0.10, 0.08, 0.09), Color(0.35, 1.0, 0.55) if b_rem > 0.0 else Color(0.95, 0.25, 0.25, 0.65), 8, 1)); _yt_feed_vbox.add_child(card)
		var vb := VBoxContainer.new(); card.add_child(vb)
		var r1 := HBoxContainer.new(); vb.add_child(r1)
		var tl := Label.new(); tl.text = "%s %s" % ["🎥" if p["is_video"] else "🖼️", p["title"]]; tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tl.add_theme_font_size_override("font_size", 10); r1.add_child(tl)
		var idx_c: int = i
		var cost_now: int = BOOST_PACKAGES[_yt_boost_idx]
		var boost_b: Button = _btn("🚀₹%d" % cost_now, Color(0.10, 0.32, 0.18), Color(0.35, 0.95, 0.55), 8, r1); _bind_tap(boost_b, func(): _boost_yt_post(idx_c))
		var wb: Button = _btn("WATCH", Color(0.32, 0.10, 0.12), Color(1.0, 0.35, 0.35), 8, r1); _bind_tap(wb, func(): _open_yt_watch(idx_c))
		var db: Button = _btn("🗑️", Color(0.22, 0.10, 0.10), Color(0.8, 0.3, 0.3), 8, r1); _bind_tap(db, func(): yt_posts.remove_at(idx_c); _watching_yt_idx = -1; _yt_watch_box.visible = false; _refresh_youtube_feed())
		var st := Label.new()
		var b_tag: String = " | BOOST %ds" % int(b_rem) if b_rem > 0.0 else ""
		var c_cnt: int = (p["comments"] as Array).size() if p.has("comments") else 0
		st.text = "👁 %d • 👍 %d • 💬 %d • ₹%d [%s%s]" % [int(p["views"]), int(p["likes"]), c_cnt, int(p["earned"]), "EXPIRED" if exp_b else "LIVE", b_tag]
		st.add_theme_font_size_override("font_size", 9); vb.add_child(st)


func _open_yt_watch(idx: int) -> void:
	if idx < 0 or idx >= yt_posts.size(): return
	_watching_yt_idx = idx; _playing_frame_idx = 0; _playing_accum = 0.0
	var p: Dictionary = yt_posts[idx]
	_yt_watch_box.visible = true
	# Agar storage folder delete ho gaya hai toh black texture dikhegi par title, views, comments safe rahenge
	_yt_watch_rect.texture = _resolve_media_tex(str(p.get("file_path", "")), p.get("tex"))
	_yt_watch_meta.text = "%s | %d Views | %d Likes | Earned: ₹%d" % [p["title"], int(p["views"]), int(p["likes"]), int(p["earned"])]
	var txt: String = "[b]Comments (%d):[/b]\n" % (p["comments"] as Array).size()
	for c in p["comments"]: txt += "• %s\n" % str(c)
	_yt_watch_comments.text = txt


# ==========================================
# 3. INSTAGRAM APP (REAL-TIME AI COMMENTS + FOLLOWER SPEED MULTIPLIER)
# ==========================================
func _build_instagram_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 4); pg.visible = false; screen_box.add_child(pg); app_pages["instagram"] = pg
	var hdr_p := PanelContainer.new(); hdr_p.add_theme_stylebox_override("panel", _style(Color(0.48, 0.10, 0.34), Color(1.0, 0.42, 0.72), 8, 1)); pg.add_child(hdr_p)
	var hdr_r := HBoxContainer.new(); hdr_p.add_child(hdr_r)
	_ig_sub_lbl = Label.new(); _ig_sub_lbl.text = "📸 Instagram | %d Followers" % ig_followers; _ig_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _ig_sub_lbl.add_theme_font_size_override("font_size", 10); hdr_r.add_child(_ig_sub_lbl)
	var sel_b: Button = _btn("+ SELECT", Color(0.16, 0.14, 0.24), Color(1.0, 0.5, 0.8), 9, hdr_r); _bind_tap(sel_b, _open_ig_media_picker)

	_ig_picker_vbox = VBoxContainer.new(); _ig_picker_vbox.visible = false; pg.add_child(_ig_picker_vbox)
	var post_r := HBoxContainer.new(); pg.add_child(post_r)
	_ig_cap_edit = LineEdit.new(); _ig_cap_edit.placeholder_text = "Write Instagram caption..."; _ig_cap_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _ig_cap_edit.add_theme_font_size_override("font_size", 10); post_r.add_child(_ig_cap_edit)
	var pub_b: Button = _btn("POST", Color(0.75, 0.16, 0.46), Color(1.0, 0.5, 0.8), 10, post_r); _bind_tap(pub_b, _confirm_ig_post)

	var opt_r := HBoxContainer.new(); pg.add_child(opt_r)
	var link_b: Button = _btn("🔗 Links: OFF", Color(0.18, 0.12, 0.28), Color(1.0, 0.5, 0.8), 9, opt_r, true)
	link_b.toggled.connect(func(on: bool): _ig_attach_links = on; link_b.text = "🔗 Links: %s" % ("ON" if on else "OFF"))

	_ig_boost_amt_btn = _btn("Boost Plan: ₹300 (1m)", Color(0.12, 0.28, 0.18), Color(0.35, 0.95, 0.55), 9, opt_r)
	_ig_boost_amt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bind_tap(_ig_boost_amt_btn, func():
		_ig_boost_idx = (_ig_boost_idx + 1) % BOOST_PACKAGES.size()
		_ig_boost_amt_btn.text = "Boost Plan: ₹%d (1m)" % BOOST_PACKAGES[_ig_boost_idx]
	)

	_ig_sel_lbl = Label.new(); _ig_sel_lbl.text = "Selected: 0 items"; _ig_sel_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_ig_sel_lbl)
	_ig_upload_status_lbl = Label.new(); _ig_upload_status_lbl.add_theme_font_size_override("font_size", 9); _ig_upload_status_lbl.visible = false; pg.add_child(_ig_upload_status_lbl)

	_ig_watch_box = VBoxContainer.new(); _ig_watch_box.visible = false; pg.add_child(_ig_watch_box)
	_ig_watch_rect = TextureRect.new(); _ig_watch_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _ig_watch_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _ig_watch_rect.custom_minimum_size = Vector2(0, 84); _ig_watch_box.add_child(_ig_watch_rect)
	_ig_watch_comments = RichTextLabel.new(); _ig_watch_comments.bbcode_enabled = true; _ig_watch_comments.custom_minimum_size = Vector2(0, 62); _ig_watch_comments.add_theme_font_size_override("normal_font_size", 9); _ig_watch_box.add_child(_ig_watch_comments)

	var scr: SmoothTouchScroll = _make_scroll(pg); _ig_feed_vbox = VBoxContainer.new(); _ig_feed_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _ig_feed_vbox.add_theme_constant_override("separation", 5); scr.add_child(_ig_feed_vbox)


func _open_ig_media_picker() -> void:
	_ig_picker_vbox.visible = not _ig_picker_vbox.visible
	for ch in _ig_picker_vbox.get_children(): ch.queue_free()
	for i in range(saved_videos.size()):
		var v: Dictionary = saved_videos[i]
		var entry_v: Dictionary = { "is_video": true, "title": v["title"], "frames": v["frames"].duplicate(), "file_path": str(v.get("file_path", "")), "duration": v["duration"], "tex": v["frames"][0] if v["frames"].size() > 0 else _black_fallback_tex, "size_mb": float(v.get("size_mb", 18.5)) }
		var bv: Button = _btn("🎥 Reel: %s (%.1f MB)" % [v["title"], entry_v["size_mb"]], Color(0.18, 0.12, 0.26), Color(0.75, 0.45, 1.0), 9, _ig_picker_vbox, true)
		bv.toggled.connect(func(on: bool):
			if on: _insta_selected_media.append(entry_v)
			else: _insta_selected_media.erase(entry_v)
			_ig_sel_lbl.text = "Selected: %d media file(s)" % _insta_selected_media.size()
		)
	for j in range(saved_photos.size()):
		var p: Dictionary = saved_photos[j]
		var entry: Dictionary = { "is_video": false, "title": "Photo #%d" % (j + 1), "tex": p["tex"], "file_path": str(p.get("file_path", "")), "frames": [], "duration": 0.0, "size_mb": float(p.get("size_mb", 3.4)) }
		var b: Button = _btn("📷 Photo #%d (%.1f MB)" % [j + 1, entry["size_mb"]], Color(0.24, 0.12, 0.22), Color(1.0, 0.45, 0.75), 9, _ig_picker_vbox, true)
		b.toggled.connect(func(on: bool):
			if on: _insta_selected_media.append(entry)
			else: _insta_selected_media.erase(entry)
			_ig_sel_lbl.text = "Selected: %d media file(s)" % _insta_selected_media.size()
		)


func _confirm_ig_post() -> void:
	if _insta_selected_media.is_empty(): player.show_toast("❌ Pehle + SELECT se media chunein!", Color(1.0, 0.35, 0.35)); return
	if data_balance_mb <= 5.0: player.show_toast("❌ Mobile Data khatam! Recharge App se pack dalwayein!", Color(1.0, 0.35, 0.35)); return
	var cap: String = _ig_cap_edit.text.strip_edges()
	if cap == "": cap = "Desert Vibes 🌵✨"
	for idx in range(_insta_selected_media.size()):
		var m: Dictionary = _insta_selected_media[idx]
		upload_queue.append({ "platform": "instagram", "title": str(m["title"]), "caption": cap, "media": m, "has_links": _ig_attach_links, "total_kb": float(m.get("size_mb", 4.5)) * 1024.0, "uploaded_kb": 0.0 })
	_insta_selected_media.clear(); _ig_cap_edit.text = ""; _ig_picker_vbox.visible = false
	_ig_sel_lbl.text = "Uploading in queue..."


func _boost_ig_post(idx: int) -> void:
	if idx < 0 or idx >= insta_posts.size(): return
	var cost: int = BOOST_PACKAGES[_ig_boost_idx]
	if player.player_money < cost:
		player.show_toast("❌ Boost ke liye ₹%d chahiye!" % cost, Color(1.0, 0.35, 0.35))
		return
	player.add_money(-cost)
	log_bank_expense("Instagram 1-Min Boost", cost)
	var ig: Dictionary = insta_posts[idx]
	ig["boost_timer"] = 60.0
	ig["boost_power"] = float(cost) / 300.0
	add_notification("🚀 Insta 1-Min Boost Active (₹%d)!" % cost, true)
	_refresh_instagram_feed()


func _refresh_instagram_feed() -> void:
	if is_instance_valid(_ig_sub_lbl): _ig_sub_lbl.text = "📸 Instagram | %d Followers" % ig_followers
	if not is_instance_valid(_ig_feed_vbox): return
	for ch in _ig_feed_vbox.get_children(): ch.queue_free()
	for i in range(insta_posts.size()):
		var p: Dictionary = insta_posts[i]
		var b_rem: float = float(p.get("boost_timer", 0.0))
		var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", _style(Color(0.11, 0.08, 0.13), Color(0.35, 1.0, 0.55) if b_rem > 0.0 else Color(0.95, 0.38, 0.70, 0.65), 8, 1)); _ig_feed_vbox.add_child(card)
		var vb := VBoxContainer.new(); card.add_child(vb)
		var r1 := HBoxContainer.new(); vb.add_child(r1)
		var cl := Label.new(); cl.text = "@survivor_official: %s" % p["caption"]; cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cl.add_theme_font_size_override("font_size", 10); r1.add_child(cl)
		var idx_c: int = i
		var cost_now: int = BOOST_PACKAGES[_ig_boost_idx]
		var boost_b: Button = _btn("🚀₹%d" % cost_now, Color(0.10, 0.32, 0.18), Color(0.35, 0.95, 0.55), 8, r1); _bind_tap(boost_b, func(): _boost_ig_post(idx_c))
		var vb_btn: Button = _btn("VIEW", Color(0.32, 0.12, 0.24), Color(1.0, 0.45, 0.75), 8, r1); _bind_tap(vb_btn, func(): _open_ig_watch(idx_c))
		var db: Button = _btn("🗑️", Color(0.22, 0.10, 0.10), Color(0.8, 0.3, 0.3), 8, r1); _bind_tap(db, func(): insta_posts.remove_at(idx_c); _watching_ig_idx = -1; _ig_watch_box.visible = false; _refresh_instagram_feed())
		var st := Label.new()
		var b_tag: String = " | BOOST %ds" % int(b_rem) if b_rem > 0.0 else ""
		var c_cnt: int = (p["comments"] as Array).size() if p.has("comments") else 0
		st.text = "👁 %d • ❤️ %d • 💬 %d • ₹%d%s" % [int(p["views"]), int(p["likes"]), c_cnt, int(p["earned"]), b_tag]
		st.add_theme_font_size_override("font_size", 9); vb.add_child(st)


func _open_ig_watch(idx: int) -> void:
	if idx < 0 or idx >= insta_posts.size(): return
	_watching_ig_idx = idx; _playing_frame_idx = 0; _playing_accum = 0.0
	var p: Dictionary = insta_posts[idx]
	_ig_watch_box.visible = true
	_ig_watch_rect.texture = _resolve_media_tex(str(p.get("file_path", "")), p.get("tex"))
	var txt: String = "[b]Comments (%d):[/b]\n" % (p["comments"] as Array).size()
	for c in p["comments"]: txt += "• %s\n" % str(c)
	_ig_watch_comments.text = txt


# ==========================================
# 4. GOOGLE SEARCH APP
# ==========================================
func _build_google_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 5); pg.visible = false; screen_box.add_child(pg); app_pages["google"] = pg
	var sr := HBoxContainer.new(); pg.add_child(sr)
	_google_search_edit = LineEdit.new(); _google_search_edit.placeholder_text = "Search guides or world locations..."; _google_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _google_search_edit.add_theme_font_size_override("font_size", 10); sr.add_child(_google_search_edit)
	var sb: Button = _btn("SEARCH", Color(0.16, 0.38, 0.85), Color(0.45, 0.75, 1.0), 10, sr); _bind_tap(sb, func(): _refresh_google_ui(_google_search_edit.text))
	var scr: SmoothTouchScroll = _make_scroll(pg); _google_res_vbox = VBoxContainer.new(); _google_res_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _google_res_vbox.add_theme_constant_override("separation", 6); scr.add_child(_google_res_vbox)


func _refresh_google_ui(query: String) -> void:
	if not is_instance_valid(_google_res_vbox): return
	for ch in _google_res_vbox.get_children(): ch.queue_free()
	var q: String = query.strip_edges().to_lower()

	var scene_info: Array[Dictionary] = [
		{ "title": "📍 Current Desert Coordinates & Nearby Zones", "body": "Position: X=%.0f, Z=%.0f | Distance: %.2f KM. Highway ke kinare har 5-10 KM par Petrol Pump aur Garage milte hain." % [player.global_position.x, player.global_position.z, Vector2(player.global_position.x, player.global_position.z).length() / 1000.0] }
	]
	for art in scene_info:
		_add_google_card(str(art["title"]), str(art["body"]))

	for art in DesertSocialDB.GOOGLE_ARTICLES:
		var t_str: String = str(art.get("title", ""))
		var b_str: String = str(art.get("body", ""))
		if q != "" and not t_str.to_lower().contains(q) and not b_str.to_lower().contains(q):
			continue
		_add_google_card(t_str, b_str)


func _add_google_card(title_txt: String, body_txt: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _style(Color(0.08, 0.11, 0.18, 0.96), Color(0.35, 0.65, 1.0, 0.65), 8, 1))
	_google_res_vbox.add_child(card)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 3)
	card.add_child(vb)

	var tl := Label.new()
	tl.text = title_txt
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.add_theme_font_size_override("font_size", 11)
	tl.add_theme_color_override("font_color", Color(0.45, 0.82, 1.0))
	vb.add_child(tl)

	var bl := Label.new()
	bl.text = body_txt
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.add_theme_font_size_override("font_size", 10)
	bl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	vb.add_child(bl)


# ==========================================
# 5. OTHER APPS (STUDIOS, LIVE STREAM, CAMERA WITH FRONT CAM, GALLERY, MP3 FOLDER PICKER)
# ==========================================
func _build_yt_studio_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 8); pg.visible = false; screen_box.add_child(pg); app_pages["yt_studio"] = pg
	var title := Label.new(); title.text = "▶ YOUTUBE STUDIO (YT ONLY)"; title.add_theme_font_size_override("font_size", 12); title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35)); pg.add_child(title)
	_yt_studio_lbl = RichTextLabel.new(); _yt_studio_lbl.bbcode_enabled = true; _yt_studio_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL; _yt_studio_lbl.add_theme_font_size_override("normal_font_size", 11); pg.add_child(_yt_studio_lbl)
	var bank_btn: Button = _btn("🏦 WITHDRAW IN BANK", Color(0.08, 0.34, 0.18), Color(0.35, 1.0, 0.55), 11, pg); _bind_tap(bank_btn, func(): open_app("bank"))

func _refresh_yt_studio() -> void:
	if not is_instance_valid(_yt_studio_lbl): return
	var mon_str: String = "[color=#55ff88]MONETIZED (Active)[/color]" if yt_monetized else "[color=#ffcc44]LOCKED (Need 1,000 YT Subs & 1,000 YT Views)[/color]"
	var speed_x: float = 1.0 + (float(yt_subscribers) / 250.0)
	_yt_studio_lbl.text = "[b]YouTube Channel Analytics:[/b]\n\n• YouTube Subscribers: [b]%d / 1,000[/b]\n• Channel Growth Speed: [color=#55ddff]%.1fx[/color]\n• YouTube Total Views: [b]%d / 1,000[/b]\n• YouTube Videos: [b]%d[/b]\n• Status: %s\n• Pending Creator Balance: [color=#55ff88]₹%d[/color]" % [yt_subscribers, speed_x, yt_total_views, yt_posts.size(), mon_str, pending_creator_balance]

func _build_creator_hub_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 8); pg.visible = false; screen_box.add_child(pg); app_pages["creator_hub"] = pg
	var title := Label.new(); title.text = "📊 INSTAGRAM & TWITTER STUDIO"; title.add_theme_font_size_override("font_size", 12); title.add_theme_color_override("font_color", Color(0.98, 0.52, 0.82)); pg.add_child(title)
	_other_studio_lbl = RichTextLabel.new(); _other_studio_lbl.bbcode_enabled = true; _other_studio_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL; _other_studio_lbl.add_theme_font_size_override("normal_font_size", 11); pg.add_child(_other_studio_lbl)
	var bank_btn: Button = _btn("🏦 WITHDRAW IN BANK", Color(0.08, 0.34, 0.18), Color(0.35, 1.0, 0.55), 11, pg); _bind_tap(bank_btn, func(): open_app("bank"))

func _refresh_creator_hub() -> void:
	if not is_instance_valid(_other_studio_lbl): return
	var ig_mon: String = "[color=#55ff88]ACTIVE[/color]" if ig_monetized else "[color=#ffcc44]LOCKED (Need 1,000 IG Followers)[/color]"
	var ig_speed_x: float = 1.0 + (float(ig_followers) / 250.0)
	_other_studio_lbl.text = "[b]Instagram Insights:[/b]\n• Instagram Followers: [b]%d / 1,000[/b]\n• Account Reach Speed: [color=#55ddff]%.1fx[/color]\n• Instagram Reach: [b]%d[/b]\n• IG Monetization: %s\n\n[b]Twitter / X Insights:[/b]\n• Twitter Followers: [b]%d[/b]\n• Total Tweets: [b]%d[/b]" % [ig_followers, ig_speed_x, ig_total_views, ig_mon, tw_followers, tweets.size()]

func _build_livestream_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 5); pg.visible = false; screen_box.add_child(pg); app_pages["livestream"] = pg
	var hdr := PanelContainer.new(); hdr.add_theme_stylebox_override("panel", _style(Color(0.55, 0.06, 0.22), Color(1.0, 0.35, 0.55), 8, 1)); pg.add_child(hdr)
	var hr := HBoxContainer.new(); hdr.add_child(hr)
	var tl := Label.new(); tl.text = "🔴 LIVE STREAM STUDIO"; tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tl.add_theme_font_size_override("font_size", 10); hr.add_child(tl)
	var plat_b: Button = _btn("Platform: YouTube", Color(0.16, 0.14, 0.24), Color(1.0, 0.5, 0.7), 9, hr)
	_bind_tap(plat_b, func(): _live_platform = "Instagram" if _live_platform == "YouTube" else "YouTube"; plat_b.text = "Platform: %s" % _live_platform)
	_live_status_lbl = Label.new(); _live_status_lbl.text = "Status: OFFLINE\nLive comments, Subscriber alerts & Donations (₹)!"; _live_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _live_status_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_live_status_lbl)
	_live_start_btn = _btn("🔴 GO LIVE NOW", Color(0.75, 0.08, 0.16), Color(1.0, 0.45, 0.55), 11, pg); _bind_tap(_live_start_btn, _toggle_live_stream)
	var scr: SmoothTouchScroll = _make_scroll(pg); _live_chat_vbox = VBoxContainer.new(); _live_chat_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _live_chat_vbox.add_theme_constant_override("separation", 4); scr.add_child(_live_chat_vbox)

func _toggle_live_stream() -> void:
	if not _is_live_streaming and data_balance_mb <= 5.0:
		player.show_toast("❌ Live jaane ke liye kam se kam 5 MB Data chahiye! Recharge karein.", Color(1.0, 0.35, 0.35))
		return
	_is_live_streaming = not _is_live_streaming
	if _is_live_streaming:
		var base_aud: int = yt_subscribers if _live_platform == "YouTube" else ig_followers
		_live_viewers = maxi(5, int(base_aud * 0.12)); _live_earned = 0; _live_accum = 0.0
		_live_start_btn.text = "⏹ END LIVE STREAM"; _floating_live_pill.visible = true
		for ch in _live_chat_vbox.get_children(): ch.queue_free()
		_add_live_chat_line("System: 🔴 You are LIVE on %s!" % _live_platform, Color(0.45, 1.0, 0.65))
		add_notification("🔴 Live on %s started!" % _live_platform, true)
	else:
		_live_start_btn.text = "🔴 GO LIVE NOW"; _floating_live_pill.visible = false
		if _live_earned > 0:
			pending_creator_balance += _live_earned
			add_notification("💰 Live Ended! +₹%d added to Bank Pending" % _live_earned, true)
		_live_status_lbl.text = "Stream Ended! Earned: ₹%d" % _live_earned

func _add_live_chat_line(txt: String, col: Color = Color(0.92, 0.94, 0.98)) -> void:
	if not is_instance_valid(_live_chat_vbox): return
	var l := Label.new(); l.text = txt; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", 9); l.add_theme_color_override("font_color", col); _live_chat_vbox.add_child(l)
	if _live_chat_vbox.get_child_count() > 14: _live_chat_vbox.get_child(0).queue_free()

func _build_twitter_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 5); pg.visible = false; screen_box.add_child(pg); app_pages["twitter"] = pg
	_tw_sub_lbl = Label.new(); _tw_sub_lbl.text = "𝕏 Twitter | %d Followers" % tw_followers; _tw_sub_lbl.add_theme_font_size_override("font_size", 11); _tw_sub_lbl.add_theme_color_override("font_color", Color(0.35, 0.78, 1.0)); pg.add_child(_tw_sub_lbl)
	var tr := HBoxContainer.new(); pg.add_child(tr)
	_tw_edit = LineEdit.new(); _tw_edit.placeholder_text = "Tweet desert update..."; _tw_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _tw_edit.add_theme_font_size_override("font_size", 10); tr.add_child(_tw_edit)
	var tb: Button = _btn("POST", Color(0.10, 0.45, 0.85), Color(0.45, 0.85, 1.0), 10, tr)
	_bind_tap(tb, func():
		var t: String = _tw_edit.text.strip_edges()
		if t == "": return
		_tw_edit.text = ""
		var suffix: String = " [🔗 YT & IG Links]" if _tw_attach_links else ""
		tweets.insert(0, { "user": "@SurvivorOfficial", "text": t + suffix })
		tw_followers += randi_range(2, 6)
		if _tw_attach_links:
			yt_subscribers += randi_range(1, 3); ig_followers += randi_range(1, 3)
		_refresh_twitter_feed()
	)
	var link_b: Button = _btn("🔗 Attach YT & Insta Links: OFF", Color(0.10, 0.16, 0.26), Color(0.35, 0.78, 1.0), 9, pg, true)
	link_b.toggled.connect(func(on: bool): _tw_attach_links = on; link_b.text = "🔗 Attach YT & Insta Links: %s" % ("ON" if on else "OFF"))
	var scr: SmoothTouchScroll = _make_scroll(pg); _tw_feed_vbox = VBoxContainer.new(); _tw_feed_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _tw_feed_vbox.add_theme_constant_override("separation", 5); scr.add_child(_tw_feed_vbox)

func _refresh_twitter_feed() -> void:
	if is_instance_valid(_tw_sub_lbl): _tw_sub_lbl.text = "𝕏 Twitter | %d Followers" % tw_followers
	if not is_instance_valid(_tw_feed_vbox): return
	for ch in _tw_feed_vbox.get_children(): ch.queue_free()
	for tw in tweets:
		var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", _style(Color(0.07, 0.09, 0.13), Color(0.28, 0.65, 0.95, 0.45), 8, 1)); _tw_feed_vbox.add_child(c)
		var l := Label.new(); l.text = "%s\n%s" % [tw["user"], tw["text"]]; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", 10); c.add_child(l)

func _build_amazon_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 4); pg.visible = false; screen_box.add_child(pg); app_pages["amazon"] = pg
	_amz_bal_lbl = Label.new(); _amz_bal_lbl.text = "Amazon Pay: ₹%d" % player.player_money; _amz_bal_lbl.add_theme_font_size_override("font_size", 11); _amz_bal_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.25)); pg.add_child(_amz_bal_lbl)
	var tab_r := HBoxContainer.new(); pg.add_child(tab_r)
	var buy_tab_b: Button = _btn("🛒 BUY ITEMS", Color(0.38, 0.22, 0.04), Color(1.0, 0.72, 0.2), 10, tab_r); buy_tab_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _bind_tap(buy_tab_b, func(): _amz_tab = "buy"; _refresh_amazon_ui())
	var sell_tab_b: Button = _btn("💰 SELL BAG ITEMS", Color(0.10, 0.34, 0.18), Color(0.35, 0.95, 0.55), 10, tab_r); sell_tab_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _bind_tap(sell_tab_b, func(): _amz_tab = "sell"; _refresh_amazon_ui())
	_amz_status_lbl = Label.new(); _amz_status_lbl.text = "Select Buy or Sell section"; _amz_status_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_amz_status_lbl)
	var scr: SmoothTouchScroll = _make_scroll(pg); _amz_list_vbox = VBoxContainer.new(); _amz_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _amz_list_vbox.add_theme_constant_override("separation", 4); scr.add_child(_amz_list_vbox)

func _refresh_amazon_ui() -> void:
	if is_instance_valid(_amz_bal_lbl): _amz_bal_lbl.text = "Amazon Pay: ₹%d" % player.player_money
	if not is_instance_valid(_amz_list_vbox): return
	for ch in _amz_list_vbox.get_children(): ch.queue_free()
	if _amz_tab == "buy":
		_amz_status_lbl.text = "🛒 BUY SECTION (Drops in front of you)"
		var catalog: Array[Dictionary] = [
			{ "name": "🧰 Heavy Repair Kit", "price": 550, "kind": "item", "item_type": SimpleItem.ItemType.REPAIR_KIT },
			{ "name": "⛽ Fuel Can (20L)", "price": 450, "kind": "item", "item_type": SimpleItem.ItemType.FUEL_CAN },
			{ "name": "🛢️ Large Fuel Drum (60L)", "price": 11500, "kind": "item", "item_type": SimpleItem.ItemType.LARGE_FUEL_CAN },
			{ "name": "💧 Water Bottle (5L)", "price": 1600, "kind": "item", "item_type": SimpleItem.ItemType.WATER_BOTTLE },
			{ "name": "🚰 Large Radiator Water (30L)", "price": 5000, "kind": "item", "item_type": SimpleItem.ItemType.LARGE_WATER_CAN },
			{ "name": "🛢️ Engine Oil (4L)", "price": 3800, "kind": "item", "item_type": SimpleItem.ItemType.ENGINE_OIL },
			{ "name": "🏺 Large Engine Oil (15L)", "price": 9500, "kind": "item", "item_type": SimpleItem.ItemType.LARGE_ENGINE_OIL_CAN },
			{ "name": "🥫 Survival Ration Food", "price": 2000, "kind": "item", "item_type": SimpleItem.ItemType.FOOD_CAN },
			{ "name": "🥥 Fresh Coconut", "price": 180, "kind": "item", "item_type": SimpleItem.ItemType.COCONUT },
			{ "name": "🍎 Wild Desert Fruit", "price": 150, "kind": "item", "item_type": SimpleItem.ItemType.WILD_FRUIT },
			{ "name": "💉 Antivenom Injection", "price": 4200, "kind": "item", "item_type": SimpleItem.ItemType.INJECTION },
			{ "name": "🔦 Tactical Flashlight", "price": 6000, "kind": "item", "item_type": SimpleItem.ItemType.FLASHLIGHT },
			{ "name": "🔫 M4A1 Ammo Box (60)", "price": 6500, "kind": "item", "item_type": SimpleItem.ItemType.AMMO_M4A1 },
			{ "name": "🎯 L96 Sniper Ammo (15)", "price": 7800, "kind": "item", "item_type": SimpleItem.ItemType.AMMO_L96 },
			{ "name": "🛞 Standard Car Wheel", "price": 9500, "kind": "part", "part_name": "Car Wheel", "part_type": "wheel" },
			{ "name": "🚪 Front-Left Door (FL)", "price": 12000, "kind": "part", "part_name": "Door FL", "part_type": "door_fl" },
			{ "name": "🚗 Hood / Car Bonnet", "price": 10500, "kind": "part", "part_name": "Car Bonnet", "part_type": "hood" },
			{ "name": "⚙️ V8 Engine Block", "price": 22000, "kind": "part", "part_name": "Car Engine", "part_type": "engine" },
			{ "name": "🔋 12V Heavy Battery", "price": 8800, "kind": "part", "part_name": "Car Battery", "part_type": "battery" },
			{ "name": "⛽ Vehicle Fuel Tank", "price": 12500, "kind": "part", "part_name": "Fuel Tank", "part_type": "fuel_tank" }
		]

		for prod in catalog:
			var r := HBoxContainer.new(); _amz_list_vbox.add_child(r)
			var l := Label.new(); l.text = "%s (₹%d)" % [prod["name"], int(prod["price"])]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 10); r.add_child(l)
			var p_cap: Dictionary = prod
			var b: Button = _btn("BUY", Color(0.38, 0.22, 0.04), Color(1.0, 0.72, 0.2), 10, r); _bind_tap(b, func():
				if player.player_money >= int(p_cap["price"]):
					player.add_money(-int(p_cap["price"])); log_bank_expense("Amazon Buy: %s" % p_cap["name"], int(p_cap["price"]))
					_amz_bal_lbl.text = "Amazon Pay: ₹%d" % player.player_money; _amz_status_lbl.text = "📦 Dropping in front..."
					player.spawn_amazon_delivery_in_front(p_cap)
			)
	else:
		_amz_status_lbl.text = "💰 SELL SECTION (Sell Backpack or Held Items for ₹)"
		if is_instance_valid(player.carried_item):
			var held: Node3D = player.carried_item
			var r_h := HBoxContainer.new(); _amz_list_vbox.add_child(r_h)
			var l_h := Label.new(); l_h.text = "✋ Held: %s (₹3500)" % held.name; l_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l_h.add_theme_font_size_override("font_size", 10); r_h.add_child(l_h)
			var b_h: Button = _btn("SELL ₹3500", Color(0.10, 0.36, 0.20), Color(0.35, 1.0, 0.55), 9, r_h)
			_bind_tap(b_h, func():
				if is_instance_valid(player.carried_item):
					var nm: String = player.carried_item.name
					player.carried_item.queue_free(); player.carried_item = null
					player.add_money(3500)
					bank_transactions.insert(0, "+ ₹3500 Amazon Sold: %s" % nm)
					_refresh_amazon_ui()
			)
		var inv: Dictionary = player.get("inventory_bag") if ("inventory_bag" in player) else {}
		var sell_prices: Dictionary = { "coconut": 30, "desert_fruit": 35, "flashlight": 100, "water_bottle": 20, "ration_food": 95, "medkit": 250, "injection": 200 }
		for k in inv.keys():
			var it: Dictionary = inv[k]
			var cnt: int = int(it["count"])
			if cnt <= 0: continue
			var sp: int = int(sell_prices.get(k, 1200))
			var r := HBoxContainer.new(); _amz_list_vbox.add_child(r)
			var l := Label.new(); l.text = "%s %s [x%d] (+₹%d)" % [it["icon"], it["name"], cnt, sp]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 10); r.add_child(l)
			var cid: String = str(k)
			var sb: Button = _btn("SELL 1", Color(0.10, 0.36, 0.20), Color(0.35, 1.0, 0.55), 9, r)
			_bind_tap(sb, func():
				if int(inv[cid]["count"]) > 0:
					inv[cid]["count"] = int(inv[cid]["count"]) - 1
					if player.has_method("_sync_bag_and_quick_counts"): player.call("_sync_bag_and_quick_counts", true)
					player.add_money(sp)
					bank_transactions.insert(0, "+ ₹%d Amazon Sold: %s" % [sp, inv[cid]["name"]])
					_refresh_amazon_ui()
			)

func _build_game_engine_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 5); pg.visible = false; screen_box.add_child(pg); app_pages["game_engine"] = pg
	var hdr := Label.new(); hdr.text = "🎮 POCKET GAME ENGINE -> PLAY STORE"; hdr.add_theme_font_size_override("font_size", 10); pg.add_child(hdr)
	_ge_title_edit = LineEdit.new(); _ge_title_edit.placeholder_text = "Enter Game App Name..."; _ge_title_edit.add_theme_font_size_override("font_size", 10); pg.add_child(_ge_title_edit)
	var gr := HBoxContainer.new(); pg.add_child(gr)
	_ge_genre_btn = _btn("Genre: %s" % _ge_genres[0], Color(0.12, 0.18, 0.28), Color(0.45, 0.85, 1.0), 9, gr); _ge_genre_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bind_tap(_ge_genre_btn, func(): _ge_genre_idx = (_ge_genre_idx + 1) % _ge_genres.size(); _ge_genre_btn.text = "Genre: %s" % _ge_genres[_ge_genre_idx])
	var pub_b: Button = _btn("🚀 PUBLISH (₹2500)", Color(0.10, 0.38, 0.20), Color(0.35, 1.0, 0.55), 9, gr); _bind_tap(pub_b, func():
		if not _ge_building and player.player_money >= 2500:
			player.add_money(-2500); log_bank_expense("Play Store Dev Fee", 2500); _ge_building = true; _ge_build_t = 0.0; _ge_prog_bar.visible = true
	)
	_ge_prog_bar = ProgressBar.new(); _ge_prog_bar.max_value = 100.0; _ge_prog_bar.custom_minimum_size = Vector2(0, 14); _ge_prog_bar.visible = false; pg.add_child(_ge_prog_bar)
	_ge_status_lbl = Label.new(); _ge_status_lbl.text = "Build & publish game apps to earn ₹ from Google Play!"; _ge_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _ge_status_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_ge_status_lbl)
	var scr: SmoothTouchScroll = _make_scroll(pg); _ge_games_vbox = VBoxContainer.new(); _ge_games_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scr.add_child(_ge_games_vbox)

func _refresh_published_games() -> void:
	if not is_instance_valid(_ge_games_vbox): return
	for ch in _ge_games_vbox.get_children(): ch.queue_free()
	for g in published_games:
		var l := Label.new(); l.text = "📱 %s (%s) — ⬇ %d | 💰 ₹%d" % [g["title"], g["genre"], int(g["downloads"]), int(g["earned"])]; l.add_theme_font_size_override("font_size", 9); _ge_games_vbox.add_child(l)

func _build_bank_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 4); pg.visible = false; screen_box.add_child(pg); app_pages["bank"] = pg
	_bank_bal_lbl = Label.new(); _bank_bal_lbl.text = "PAYTM BANK: ₹%d" % player.player_money; _bank_bal_lbl.add_theme_font_size_override("font_size", 12); _bank_bal_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.65)); pg.add_child(_bank_bal_lbl)
	_bank_usd_lbl = Label.new(); _bank_usd_lbl.text = "Creator USD: $0.00 (1K Views = $5 = ₹480)"; _bank_usd_lbl.add_theme_font_size_override("font_size", 9); _bank_usd_lbl.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0)); pg.add_child(_bank_usd_lbl)
	_bank_pend_lbl = Label.new(); _bank_pend_lbl.text = "Live/Game Pending: ₹0"; _bank_pend_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_bank_pend_lbl)
	var paytm_btn: Button = _btn("💸 PAYTM CONVERT $ -> ₹ (5% Fee)", Color(0.06, 0.34, 0.68), Color(0.35, 0.88, 1.0), 9, pg); _bind_tap(paytm_btn, func():
		if pending_usd_balance >= 1.0:
			var usd_amt: float = pending_usd_balance
			var gross_inr: float = usd_amt * USD_TO_INR_RATE
			var fee_inr: float = gross_inr * PAYTM_FEE_RATE
			var net_inr: int = int(round(gross_inr - fee_inr))
			pending_usd_balance = 0.0
			player.add_money(net_inr)
			bank_transactions.insert(0, "+ ₹%d Paytm ($%.1f - ₹%d fee)" % [net_inr, usd_amt, int(round(fee_inr))])
			add_notification("💸 Paytm Converted $%.1f -> +₹%d!" % [usd_amt, net_inr], true)
			_refresh_bank_ui()
		else:
			player.show_toast("❌ Minimum $1.00 chahiye (1K views = $5)", Color(1.0, 0.35, 0.35))
	)
	var w_btn: Button = _btn("💵 WITHDRAW PENDING ₹ EARNINGS", Color(0.10, 0.42, 0.22), Color(0.45, 1.0, 0.65), 9, pg); _bind_tap(w_btn, func():
		if pending_creator_balance > 0:
			var a: int = pending_creator_balance; pending_creator_balance = 0; player.add_money(a)
			bank_transactions.insert(0, "+ ₹%d Creator Payout" % a); add_notification("🏦 +₹%d withdrawn to Bank!" % a, true); _refresh_bank_ui()
	)
	var fd_r := HBoxContainer.new(); pg.add_child(fd_r)
	_bank_fd_lbl = Label.new(); _bank_fd_lbl.text = "FD: 0 (+25% in 2m)"; _bank_fd_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _bank_fd_lbl.add_theme_font_size_override("font_size", 9); fd_r.add_child(_bank_fd_lbl)
	var fd_b: Button = _btn("+FD ₹8000", Color(0.14, 0.24, 0.38), Color(0.45, 0.85, 1.0), 9, fd_r); _bind_tap(fd_b, func():
		if player.player_money >= 8000:
			player.add_money(-8000); log_bank_expense("FD Locked", 8000); fd_deposits.append({ "amount": 8000, "elapsed": 0.0, "duration": 120.0, "rate": 0.25 }); _refresh_bank_ui()
	)
	var scr: SmoothTouchScroll = _make_scroll(pg); var iv := VBoxContainer.new(); iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scr.add_child(iv)
	_bank_stock_vbox = VBoxContainer.new(); _bank_stock_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; iv.add_child(_bank_stock_vbox)
	_bank_tx_vbox = VBoxContainer.new(); _bank_tx_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; iv.add_child(_bank_tx_vbox)

func log_bank_expense(desc: String, amount: int) -> void:
	bank_transactions.insert(0, "- ₹%d %s" % [amount, desc])

func _refresh_bank_ui() -> void:
	if is_instance_valid(_bank_bal_lbl): _bank_bal_lbl.text = "PAYTM BANK: ₹%d" % player.player_money
	if is_instance_valid(_bank_usd_lbl): _bank_usd_lbl.text = "USD Wallet: $%.2f (~₹%d @ 5%% fee)" % [pending_usd_balance, int(round(pending_usd_balance * USD_TO_INR_RATE * (1.0 - PAYTM_FEE_RATE)))]
	if is_instance_valid(_bank_pend_lbl): _bank_pend_lbl.text = "Live/Game Pending: ₹%d" % pending_creator_balance
	if is_instance_valid(_bank_fd_lbl): _bank_fd_lbl.text = "Active FDs: %d (+25%% in 2m)" % fd_deposits.size()
	if is_instance_valid(_bank_stock_vbox):
		for ch in _bank_stock_vbox.get_children(): ch.queue_free()
		for i in range(stocks.size()):
			var s: Dictionary = stocks[i]
			var r := HBoxContainer.new(); _bank_stock_vbox.add_child(r)
			var l := Label.new(); l.text = "%s ₹%.0f (Own:%d)" % [s["sym"], float(s["price"]), int(s["owned"])]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 9); r.add_child(l)
			var idx_c: int = i
			var bb: Button = _btn("BUY", Color(0.10, 0.34, 0.18), Color(0.35, 0.95, 0.55), 8, r); _bind_tap(bb, func():
				var pr: int = int(round(float(stocks[idx_c]["price"])))
				if player.player_money >= pr: player.add_money(-pr); stocks[idx_c]["owned"] = int(stocks[idx_c]["owned"]) + 1; _refresh_bank_ui()
			)
			var sb: Button = _btn("SELL", Color(0.36, 0.12, 0.12), Color(1.0, 0.4, 0.4), 8, r); _bind_tap(sb, func():
				if int(stocks[idx_c]["owned"]) > 0:
					var pr: int = int(round(float(stocks[idx_c]["price"])))
					stocks[idx_c]["owned"] = int(stocks[idx_c]["owned"]) - 1; player.add_money(pr); _refresh_bank_ui()
			)
	if is_instance_valid(_bank_tx_vbox):
		for ch in _bank_tx_vbox.get_children(): ch.queue_free()
		for tx in bank_transactions:
			var l := Label.new(); l.text = tx; l.add_theme_font_size_override("font_size", 9); _bank_tx_vbox.add_child(l)

func _build_discord_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.visible = false; screen_box.add_child(pg); app_pages["discord"] = pg
	_discord_server_lbl = Label.new(); _discord_server_lbl.text = "# %s" % _discord_cur_srv; _discord_server_lbl.add_theme_font_size_override("font_size", 10); pg.add_child(_discord_server_lbl)
	var scr: SmoothTouchScroll = _make_scroll(pg); _discord_chat_vbox = VBoxContainer.new(); scr.add_child(_discord_chat_vbox)
	var sr := HBoxContainer.new(); pg.add_child(sr)
	_discord_msg_edit = LineEdit.new(); _discord_msg_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sr.add_child(_discord_msg_edit)
	var sb: Button = _btn("SEND", Color(0.345, 0.396, 0.949), Color(0.65, 0.72, 1.0), 10, sr); _bind_tap(sb, func(): if _discord_msg_edit.text != "": var l := Label.new(); l.text = "You: " + _discord_msg_edit.text; _discord_msg_edit.text = ""; _discord_chat_vbox.add_child(l))

func _refresh_discord_chat() -> void:
	for ch in _discord_chat_vbox.get_children(): ch.queue_free()
	var l := Label.new(); l.text = "SKJ_Dev: Welcome to %s!" % _discord_cur_srv; l.add_theme_font_size_override("font_size", 10); _discord_chat_vbox.add_child(l)

func _build_call_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.visible = false; screen_box.add_child(pg); app_pages["call"] = pg
	_call_status_lbl = Label.new(); _call_status_lbl.text = "Helpline: 112 Rescue (₹3500)"; _call_status_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL; pg.add_child(_call_status_lbl)
	var cb: Button = _btn("📞 CALL FOR HELP (₹3500)", Color(0.08, 0.42, 0.18), Color(0.35, 1.0, 0.55), 11, pg); _bind_tap(cb, func():
		if not _help_call_active and player.player_money >= 3500:
			player.add_money(-3500); _help_call_active = true; _call_status_lbl.text = "Dialing 112 (3s)..."
			await get_tree().create_timer(3.0).timeout
			_help_call_active = false; player.add_item_to_bag("water_bottle", 2); player.add_item_to_bag("medkit", 1)
			add_notification("🚁 Rescue Help Arrived!", true); _call_status_lbl.text = "✅ Help Arrived!"
	)

func _build_scanner_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.visible = false; screen_box.add_child(pg); app_pages["scanner"] = pg
	var sb: Button = _btn("📡 SCAN NEARBY", Color(0.08, 0.32, 0.36), Color(0.35, 0.95, 0.88), 10, pg); _bind_tap(sb, _do_scan)
	var scr: SmoothTouchScroll = _make_scroll(pg); _scan_res_vbox = VBoxContainer.new(); scr.add_child(_scan_res_vbox)

func _do_scan() -> void:
	for ch in _scan_res_vbox.get_children(): ch.queue_free()
	var p_pos: Vector3 = player.global_position
	for grp in ["item", "car_part", "coconut", "fruit", "vehicle", "enemy"]:
		for node in get_tree().get_nodes_in_group(grp):
			if node is Node3D and (node as Node3D).visible and p_pos.distance_to((node as Node3D).global_position) <= 120.0:
				var l := Label.new(); l.text = "• [%s] %.1fm" % [grp.to_upper(), p_pos.distance_to((node as Node3D).global_position)]; l.add_theme_font_size_override("font_size", 9); _scan_res_vbox.add_child(l)


# ==========================================
# CAMERA APP (REAL FRONT CAMERA TOGGLE + STORAGE SAVE)
# ==========================================
func _build_camera_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 4); pg.visible = false; screen_box.add_child(pg); app_pages["camera"] = pg

	var top_r := HBoxContainer.new(); pg.add_child(top_r)
	var cam_lbl := Label.new(); cam_lbl.text = "📷 CAMERA"; cam_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cam_lbl.add_theme_font_size_override("font_size", 10); top_r.add_child(cam_lbl)

	_front_cam_btn = _btn("🤳 FRONT CAM: OFF", Color(0.14, 0.20, 0.32), Color(0.45, 0.85, 1.0), 9, top_r, true)
	_front_cam_btn.toggled.connect(_on_toggle_real_front_camera)

	_cam_preview = TextureRect.new(); _cam_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _cam_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _cam_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL; pg.add_child(_cam_preview)

	var snap: Button = _btn("📸 CLICK PHOTO + SAVE", Color(0.10, 0.28, 0.42), Color(0.4, 0.9, 1.0), 10, pg)
	_bind_tap(snap, func():
		_flash_overlay.color.a = 0.88; create_tween().tween_property(_flash_overlay, "color:a", 0.0, 0.35)
		var img: Image = null
		if _use_real_front_cam and _cam_preview.texture != null:
			img = _cam_preview.texture.get_image()
		if img == null or img.is_empty():
			img = await player.capture_clean_viewport_image()
		if img != null and not img.is_empty():
			var dir_path := _ensure_media_storage_dir()
			var file_path := dir_path.path_join("PHOTO_%d.enc" % Time.get_unix_time_from_system())
			_save_encrypted_png(file_path, img)
			var tex: ImageTexture = ImageTexture.create_from_image(img)
			saved_photos.append({ "tex": tex, "file_path": file_path, "size_mb": snappedf(randf_range(2.2, 5.4), 0.1) })
			_cam_preview.texture = tex
			player.play_shutter_sfx()
			add_notification("📸 Saved to %s" % MEDIA_FOLDER_NAME, false)
	)


func _on_toggle_real_front_camera(enabled: bool) -> void:
	_use_real_front_cam = enabled
	_front_cam_btn.text = "🤳 FRONT CAM: ON" if enabled else "🤳 FRONT CAM: OFF"
	_cam_preview.flip_h = enabled

	if enabled:
		# Android / Device Real Front Camera Feed activate karein
		if CameraServer.get_feed_count() > 0:
			var chosen_feed: CameraFeed = null
			for idx in range(CameraServer.get_feed_count()):
				var f := CameraServer.get_feed(idx)
				if f != null:
					chosen_feed = f
					if f.get_position() == CameraFeed.FEED_FRONT:
						break
			if chosen_feed != null:
				_cam_feed = chosen_feed
				_cam_feed.set_active(true)
				_cam_feed_tex = CameraTexture.new()
				_cam_feed_tex.camera_feed_id = _cam_feed.get_id()
				_cam_preview.texture = _cam_feed_tex
				player.show_toast("🤳 Real Front Camera Active!", Color(0.35, 1.0, 0.55))
				return
		player.show_toast("🤳 Selfie Mirror Mode (No hardware feed)", Color(1.0, 0.85, 0.35))
	else:
		if _cam_feed != null:
			_cam_feed.set_active(false)
			_cam_feed = null
		_cam_feed_tex = null


# ==========================================
# VIDEO RECORDER (SAVES TO "SKJ desert survival Media")
# ==========================================
func _build_video_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.visible = false; screen_box.add_child(pg); app_pages["video"] = pg
	_vid_status_lbl = Label.new(); _vid_status_lbl.text = "Record dabate hi HUD hide hoga; clip %s mein save hogi!" % MEDIA_FOLDER_NAME; _vid_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _vid_status_lbl.add_theme_font_size_override("font_size", 9); pg.add_child(_vid_status_lbl)
	_vid_player_rect = TextureRect.new(); _vid_player_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _vid_player_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _vid_player_rect.custom_minimum_size = Vector2(0, 92); pg.add_child(_vid_player_rect)
	_vid_rec_btn = _btn("🔴 START RECORDING (CLEAN HUD)", Color(0.45, 0.10, 0.14), Color(1.0, 0.35, 0.35), 10, pg); _bind_tap(_vid_rec_btn, _toggle_rec)
	var scr: SmoothTouchScroll = _make_scroll(pg); _vid_list_vbox = VBoxContainer.new(); scr.add_child(_vid_list_vbox)

func _toggle_rec() -> void:
	if not _is_recording:
		_is_recording = true; _rec_accum = 0.0; _rec_frames.clear()
		_vid_rec_btn.text = "⏹ STOP RECORDING"
		_floating_rec_pill.visible = true
		if is_open(): toggle_phone()
		if is_instance_valid(player._hud_layer): player._hud_layer.visible = false
	else:
		_stop_recording_and_reopen_phone()

func _stop_recording_and_reopen_phone() -> void:
	if not _is_recording: return
	_is_recording = false
	_floating_rec_pill.visible = false
	_vid_rec_btn.text = "🔴 START RECORDING (CLEAN HUD)"
	if is_instance_valid(player._hud_layer): player._hud_layer.visible = true
	if _rec_frames.size() > 0:
		var dur: float = float(_rec_frames.size()) / maxf(player.video_record_fps, 1.0)
		var dir_path := _ensure_media_storage_dir()
		var clip_name := "VIDEO_%d" % Time.get_unix_time_from_system()
		var file_path := dir_path.path_join("%s.enc" % clip_name)
		var first_img := _rec_frames[0].get_image()
		if first_img != null and not first_img.is_empty():
			_save_encrypted_png(file_path, first_img)
		saved_videos.insert(0, { "title": "Clip #%d" % (saved_videos.size() + 1), "frames": _rec_frames.duplicate(), "file_path": file_path, "duration": dur, "size_mb": snappedf(maxf(4.5, dur * 2.8), 0.1) })
		add_notification("🎥 Saved to %s (%.1fs)!" % [MEDIA_FOLDER_NAME, dur], true)
	_rec_frames.clear()
	if not is_open(): toggle_phone()
	_unlock_phone(); open_app("video")

func _refresh_video_list() -> void:
	for ch in _vid_list_vbox.get_children(): ch.queue_free()
	for i in range(saved_videos.size()):
		var v: Dictionary = saved_videos[i]
		var r := HBoxContainer.new(); _vid_list_vbox.add_child(r)
		var l := Label.new(); l.text = "🎥 %s (%.1fs)" % [v["title"], float(v["duration"])]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 9); r.add_child(l)
		var idx_c: int = i
		var pb: Button = _btn("▶ PLAY", Color(0.10, 0.30, 0.16), Color(0.35, 0.95, 0.55), 9, r); _bind_tap(pb, func():
			_playing_clip_idx = idx_c
			_playing_frame_idx = 0
			_playing_accum = 0.0
			var fp := str(saved_videos[idx_c].get("file_path", ""))
			if fp != "" and not FileAccess.file_exists(fp):
				_vid_player_rect.texture = _black_fallback_tex
				_vid_status_lbl.text = "⚠️ Media file deleted (Black Screen)"
				return
			var frs: Array = saved_videos[idx_c]["frames"]
			if not frs.is_empty():
				_vid_player_rect.texture = frs[0]
				_vid_status_lbl.text = "▶ Playing: %s (%d frames)" % [saved_videos[idx_c]["title"], frs.size()]
		)

func _build_gallery_page() -> void:
	var scr: SmoothTouchScroll = _make_scroll(screen_box); scr.set_anchors_preset(Control.PRESET_FULL_RECT); scr.visible = false; app_pages["gallery"] = scr
	_gallery_vbox = VBoxContainer.new(); scr.add_child(_gallery_vbox)

func _refresh_gallery_ui() -> void:
	for ch in _gallery_vbox.get_children(): ch.queue_free()
	for i in range(saved_photos.size() - 1, -1, -1):
		var fp := str(saved_photos[i].get("file_path", ""))
		var tr := TextureRect.new()
		# Agar folder delete ho gaya hai toh black texture dikhegi
		tr.texture = _resolve_media_tex(fp, saved_photos[i].get("tex"))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; tr.custom_minimum_size = Vector2(260, 100); _gallery_vbox.add_child(tr)


# ==========================================
# MP3 MUSIC PLAYER (WITH FOLDER SELECT OPTION!)
# ==========================================
func _build_mp3_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.add_theme_constant_override("separation", 6); pg.visible = false; screen_box.add_child(pg); app_pages["mp3"] = pg

	var folder_btn: Button = _btn("📂 SELECT MUSIC FOLDER", Color(0.12, 0.24, 0.38), Color(0.45, 0.85, 1.0), 10, pg)
	_bind_tap(folder_btn, _open_mp3_folder_picker)

	_mp3_lbl = Label.new(); _mp3_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _mp3_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _mp3_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL; pg.add_child(_mp3_lbl)

	var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; pg.add_child(r)
	var b1: Button = _btn("⏮", Color(0.14, 0.18, 0.24), Color(0.5, 0.7, 0.9), 11, r); _bind_tap(b1, func(): player.phone_mp3_prev(); _refresh_mp3_ui())
	var bp: Button = _btn("▶ PLAY", Color(0.10, 0.32, 0.18), Color(0.35, 0.95, 0.55), 11, r); _bind_tap(bp, func(): player.phone_mp3_toggle(); _refresh_mp3_ui())
	var b2: Button = _btn("⏭", Color(0.14, 0.18, 0.24), Color(0.5, 0.7, 0.9), 11, r); _bind_tap(b2, func(): player.phone_mp3_next(); _refresh_mp3_ui())

	_mp3_folder_dialog = FileDialog.new()
	_mp3_folder_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	_mp3_folder_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_mp3_folder_dialog.title = "Select MP3 Music Folder"
	_mp3_folder_dialog.dir_selected.connect(_on_mp3_folder_selected)
	add_child(_mp3_folder_dialog)


func _open_mp3_folder_picker() -> void:
	if OS.has_feature("android"):
		OS.request_permissions()
		var music_dir := OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
		if music_dir != "" and DirAccess.dir_exists_absolute(music_dir):
			_mp3_folder_dialog.current_dir = music_dir
	_mp3_folder_dialog.popup_centered_ratio(0.85)


func _on_mp3_folder_selected(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		player.show_toast("❌ Folder open nahi hua!", Color(1.0, 0.35, 0.35))
		return
	var loaded_tracks: Array[Dictionary] = []
	dir.list_dir_begin()
	var fn := dir.get_next()
	while fn != "":
		if not dir.current_is_dir():
			var low := fn.to_lower()
			if low.ends_with(".mp3") or low.ends_with(".ogg") or low.ends_with(".wav"):
				loaded_tracks.append({ "name": fn.get_basename(), "path": dir_path.path_join(fn), "builtin": false })
		fn = dir.get_next()
	dir.list_dir_end()

	if loaded_tracks.is_empty():
		player.show_toast("⚠️ Is folder mein koi MP3/WAV file nahi mili!", Color(1.0, 0.80, 0.30))
		return

	player.set("_mp3_tracks", loaded_tracks)
	player.set("_mp3_idx", 0)
	if is_instance_valid(player.get("_mp3_player")):
		(player.get("_mp3_player") as AudioStreamPlayer).stop()
	player.phone_mp3_toggle()
	_refresh_mp3_ui()
	add_notification("🎵 %d Songs loaded from folder!" % loaded_tracks.size(), true)


func _refresh_mp3_ui() -> void:
	if is_instance_valid(_mp3_lbl): _mp3_lbl.text = player.get_mp3_status_text()


func _build_tow_page() -> void:
	var pg := VBoxContainer.new(); pg.set_anchors_preset(Control.PRESET_FULL_RECT); pg.visible = false; screen_box.add_child(pg); app_pages["tow"] = pg
	_tow_lbl = Label.new(); _tow_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL; pg.add_child(_tow_lbl)
	var cb: Button = _btn("📞 CALL CRANE (₹%d)" % player.tow_service_cost, Color(0.10, 0.34, 0.16), Color(0.35, 1.0, 0.52), 11, pg); _bind_tap(cb, func(): _tow_lbl.text = player.call_tow_service())

func _toggle_phone_torch() -> void:
	_torch_on = not _torch_on
	if is_instance_valid(_phone_torch_light): _phone_torch_light.visible = _torch_on
	player.show_toast("🔦 Phone Torch: %s" % ("ON" if _torch_on else "OFF"), Color(1.0, 0.88, 0.35))


# ==========================================
# PROCESS LOOP: AI COMMENTS + SUBSCRIBER MULTIPLIER + VIDEO PLAYBACK
# ==========================================
func _process(delta: float) -> void:
	if not is_instance_valid(player) or player.is_dead:
		return

	# 1. Variable Network Speed + Data Balance Check
	_net_fluctuate_t += delta
	if _net_fluctuate_t >= 4.5:
		_net_fluctuate_t = 0.0
		if data_balance_mb <= 0.0:
			network_speed_kbs = 0.0
			network_bars_txt = "📶 No Data"
		else:
			var dist_from_road: float = absf(player.global_position.x - WorldRoadMath.get_road_x(player.global_position.z)) if get_node_or_null("/root/WorldRoadMath") != null else 0.0
			if dist_from_road > 65.0 or randf() < 0.25:
				network_speed_kbs = randf_range(120.0, 300.0)
				network_bars_txt = "📶 2G"
			else:
				network_speed_kbs = randf_range(850.0, 1300.0)
				network_bars_txt = "📶 4G+"
		if is_instance_valid(header_lbl):
			header_lbl.text = "%s %.1fGB | ₹%d" % [network_bars_txt, data_balance_mb / 1024.0, player.player_money]

	# 2. Upload Queue
	if not upload_queue.is_empty() and network_speed_kbs > 0.0:
		var job: Dictionary = upload_queue[0]
		var step_kb: float = network_speed_kbs * delta
		job["uploaded_kb"] = float(job["uploaded_kb"]) + step_kb
		data_balance_mb = maxf(0.0, data_balance_mb - (step_kb / 1024.0))
		var pct: int = mini(100, int((float(job["uploaded_kb"]) / maxf(1.0, float(job["total_kb"]))) * 100.0))
		if str(job["platform"]) == "youtube" and is_instance_valid(_yt_upload_status_lbl):
			_yt_upload_status_lbl.visible = true
			_yt_upload_status_lbl.text = "⬆ Uploading '%s'... %d%% (%.0f KB/s)" % [job["title"], pct, network_speed_kbs]
		elif str(job["platform"]) == "instagram" and is_instance_valid(_ig_upload_status_lbl):
			_ig_upload_status_lbl.visible = true
			_ig_upload_status_lbl.text = "⬆ Uploading '%s'... %d%% (%.0f KB/s)" % [job["title"], pct, network_speed_kbs]

		if float(job["uploaded_kb"]) >= float(job["total_kb"]):
			var m: Dictionary = job["media"]
			var init_cmt := DesertSocialDB.get_random_yt_comment() if str(job["platform"]) == "youtube" else DesertSocialDB.get_random_insta_comment()
			if str(job["platform"]) == "youtube":
				yt_posts.insert(0, {
					"title": str(job["title"]),
					"is_video": bool(m["is_video"]),
					"file_path": str(m.get("file_path", "")),
					"tex": m["tex"],
					"frames": m["frames"],
					"duration": float(m["duration"]),
					"has_links": bool(job.get("has_links", false)),
					"boost_timer": 0.0,
					"boost_power": 1.0,
					"views": 1,
					"likes": 1,
					"earned": 0,
					"age": 0.0,
					"sim_accum": 0.0,
					"expired": false,
					"comments": [init_cmt]
				})
				_yt_upload_status_lbl.visible = false
				add_notification("▶ YouTube: '%s' uploaded!" % job["title"], true)
				if current_app == "youtube": _refresh_youtube_feed()
			else:
				insta_posts.insert(0, {
					"caption": str(job["caption"]),
					"is_video": bool(m["is_video"]),
					"file_path": str(m.get("file_path", "")),
					"tex": m["tex"],
					"frames": m["frames"],
					"duration": float(m["duration"]),
					"has_links": bool(job.get("has_links", false)),
					"boost_timer": 0.0,
					"boost_power": 1.0,
					"views": 1,
					"likes": 1,
					"earned": 0,
					"age": 0.0,
					"sim_accum": 0.0,
					"expired": false,
					"comments": [init_cmt]
				})
				_ig_upload_status_lbl.visible = false
				add_notification("📸 Instagram: '%s' posted!" % job["title"], true)
				if current_app == "instagram": _refresh_instagram_feed()
			upload_queue.remove_at(0)

	# 3. Live Stream Simulation (Subscriber/Follower Multiplier Applied)
	if _is_live_streaming:
		if data_balance_mb <= 0.0:
			data_balance_mb = 0.0
			_toggle_live_stream()
			add_notification("❌ Mobile Data Khatam! Live Stream Disconnected.", true)
			player.show_toast("❌ 4G Data Khatam! Recharge App se data pack dalwayein!", Color(1.0, 0.35, 0.35))
		else:
			var stream_mb_per_sec: float = clampf((network_speed_kbs / 1024.0) * 0.65, 0.15, 0.95)
			data_balance_mb = maxf(0.0, data_balance_mb - stream_mb_per_sec * delta)

			var aud_now: int = yt_subscribers if _live_platform == "YouTube" else ig_followers
			var live_speed: float = 1.0 + (float(aud_now) / 400.0)
			_live_accum += delta * minf(live_speed, 4.0)
			if _live_accum >= 2.2:
				_live_accum = 0.0
				_live_viewers = maxi(4, _live_viewers + randi_range(-1, 5 + int(aud_now / 150)))
				var cmt: String = DesertSocialDB.get_random_yt_comment() if _live_platform == "YouTube" else DesertSocialDB.get_random_insta_comment()
				_add_live_chat_line(cmt)
				if randf() < 0.55:
					var sub_gain: int = maxi(1, int(round(1.0 + float(aud_now) / 500.0)))
					if _live_platform == "YouTube":
						yt_subscribers += sub_gain
						add_notification("🔔 +%d YouTube Subscriber! (%d)" % [sub_gain, yt_subscribers], true)
					else:
						ig_followers += sub_gain
						add_notification("🔔 +%d Instagram Follower! (%d)" % [sub_gain, ig_followers], true)
				var active_mon: bool = yt_monetized if _live_platform == "YouTube" else ig_monetized
				if active_mon:
					var earn_step: int = randi_range(80, 250) + int(aud_now * 0.15)
					_live_earned += earn_step
					if randf() < 0.42:
						var don: int = [300, 500, 1000, 2000][randi() % 4]
						_live_earned += don
						_add_live_chat_line("💰 SUPERCHAT DONATION: +₹%d! 🔥" % don, Color(1.0, 0.85, 0.25))
						add_notification("💰 Live Superchat: +₹%d!" % don, true)
				_floating_live_pill.text = "🔴 LIVE: %d | ₹%d | %.0fMB" % [_live_viewers, _live_earned, data_balance_mb]
				if is_instance_valid(_live_status_lbl):
					_live_status_lbl.text = "🔴 LIVE (%s) | 👁 %d | 💰 ₹%d | 📶 %.0f MB Left" % [_live_platform, _live_viewers, _live_earned, data_balance_mb]

	# 4. YOUTUBE POSTS: CONTROLLED GROWTH + 1K VIEWS = $5 (Paytm Convert)
	var yt_fame_mult: float = clampf(1.0 + (float(yt_subscribers) / 2500.0), 1.0, 3.0)
	for idx_y in range(yt_posts.size()):
		var p: Dictionary = yt_posts[idx_y]
		if bool(p["expired"]): continue
		p["age"] = float(p["age"]) + delta
		# Video 3 minute (180s) baad naturally viral hona band ho jayegi
		if float(p["age"]) >= 180.0:
			p["expired"] = true
			continue

		var boost_mult: float = 1.0
		if float(p.get("boost_timer", 0.0)) > 0.0:
			p["boost_timer"] = maxf(0.0, float(p["boost_timer"]) - delta)
			boost_mult = 2.0

		p["sim_accum"] = float(p["sim_accum"]) + delta
		if float(p["sim_accum"]) >= 4.0:
			p["sim_accum"] = 0.0
			var vg: int = int(round(randi_range(12, 45) * yt_fame_mult * boost_mult))
			p["views"] = int(p["views"]) + vg
			yt_total_views += vg

			if randf() < 0.65:
				p["likes"] = int(p["likes"]) + maxi(1, int(vg * 0.08))

			if randf() < 0.45:
				var cmts_arr: Array = p["comments"]
				var new_cmt := DesertSocialDB.get_random_yt_comment()
				cmts_arr.insert(0, new_cmt)
				if cmts_arr.size() > 25:
					cmts_arr.resize(25)
				if current_app == "youtube" and _watching_yt_idx == idx_y:
					_open_yt_watch(idx_y)

			if randf() < 0.35:
				var s_gain := maxi(1, int(vg / 25))
				yt_subscribers += s_gain
				if bool(p.get("has_links", false)) and randf() < 0.35:
					ig_followers += maxi(1, int(s_gain * 0.4))
					tw_followers += 1

			if not yt_monetized and yt_subscribers >= 1000 and yt_total_views >= 1000:
				yt_monetized = true
				add_notification("🎉 YouTube Monetized (1K Subs & 1K Views)!", true)

			# Exact 1,000 Views = $5 (Paytm se ₹480 mein convert hoga)
			var unpaid_yt: int = yt_total_views - yt_paid_views
			if yt_monetized and unpaid_yt >= 1000:
				var k_blocks: int = int(unpaid_yt / 1000)
				var usd_earned: float = float(k_blocks) * USD_PER_1K_VIEWS
				yt_paid_views += k_blocks * 1000
				pending_usd_balance += usd_earned
				p["earned"] = int(p["earned"]) + int(round(usd_earned * USD_TO_INR_RATE))
				add_notification("💵 YouTube +$%.0f (1K Views) -> Paytm Bank!" % usd_earned, true)

			if current_app == "youtube":
				_refresh_youtube_feed()

	# 5. INSTAGRAM POSTS: CONTROLLED GROWTH + 1K VIEWS = $5 (Paytm Convert)
	var ig_fame_mult: float = clampf(1.0 + (float(ig_followers) / 2500.0), 1.0, 3.0)
	for idx_i in range(insta_posts.size()):
		var ig: Dictionary = insta_posts[idx_i]
		if bool(ig["expired"]): continue
		ig["age"] = float(ig["age"]) + delta
		if float(ig["age"]) >= 180.0:
			ig["expired"] = true
			continue

		var ig_boost: float = 1.0
		if float(ig.get("boost_timer", 0.0)) > 0.0:
			ig["boost_timer"] = maxf(0.0, float(ig["boost_timer"]) - delta)
			ig_boost = 2.0

		ig["sim_accum"] = float(ig["sim_accum"]) + delta
		if float(ig["sim_accum"]) >= 4.0:
			ig["sim_accum"] = 0.0
			var ivg: int = int(round(randi_range(12, 45) * ig_fame_mult * ig_boost))
			ig["views"] = int(ig["views"]) + ivg
			ig_total_views += ivg

			if randf() < 0.70:
				ig["likes"] = int(ig["likes"]) + maxi(1, int(ivg * 0.10))

			if randf() < 0.45:
				var ig_cmts: Array = ig["comments"]
				var new_ig_cmt := DesertSocialDB.get_random_insta_comment()
				ig_cmts.insert(0, new_ig_cmt)
				if ig_cmts.size() > 25:
					ig_cmts.resize(25)
				if current_app == "instagram" and _watching_ig_idx == idx_i:
					_open_ig_watch(idx_i)

			if randf() < 0.35:
				var f_gain := maxi(1, int(ivg / 25))
				ig_followers += f_gain
				if bool(ig.get("has_links", false)) and randf() < 0.35:
					yt_subscribers += maxi(1, int(f_gain * 0.4))
					tw_followers += 1

			if not ig_monetized and ig_followers >= 1000:
				ig_monetized = true
				add_notification("🎉 Instagram Monetized (1K Followers)!", true)

			var unpaid_ig: int = ig_total_views - ig_paid_views
			if ig_monetized and unpaid_ig >= 1000:
				var ig_blocks: int = int(unpaid_ig / 1000)
				var ig_usd: float = float(ig_blocks) * USD_PER_1K_VIEWS
				ig_paid_views += ig_blocks * 1000
				pending_usd_balance += ig_usd
				ig["earned"] = int(ig["earned"]) + int(round(ig_usd * USD_TO_INR_RATE))
				add_notification("💵 Instagram +$%.0f (1K Views) -> Paytm Bank!" % ig_usd, true)

			if current_app == "instagram":
				_refresh_instagram_feed()

	# 6. FD, Share Market & Play Store Games
	for i in range(fd_deposits.size() - 1, -1, -1):
		var fd: Dictionary = fd_deposits[i]
		fd["elapsed"] = float(fd["elapsed"]) + delta
		if float(fd["elapsed"]) >= float(fd["duration"]):
			var pay: int = int(round(float(fd["amount"]) * (1.0 + float(fd["rate"]))))
			player.add_money(pay); bank_transactions.insert(0, "+ ₹%d FD Matured" % pay)
			add_notification("🏦 Fixed Deposit Matured! +₹%d" % pay, true)
			fd_deposits.remove_at(i)

	_market_timer += delta
	if _market_timer >= 8.0:
		_market_timer = 0.0
		for s in stocks:
			s["prev"] = float(s["price"])
			s["price"] = clampf(float(s["price"]) * randf_range(0.91, 1.11), 150.0, 6500.0)
		if current_app == "bank": _refresh_bank_ui()

	if _ge_building:
		_ge_build_t += delta
		var pct: float = minf(100.0, (_ge_build_t / 4.0) * 100.0)
		if is_instance_valid(_ge_prog_bar): _ge_prog_bar.value = pct
		if pct >= 100.0:
			_ge_building = false; _ge_prog_bar.visible = false
			var g_name: String = _ge_title_edit.text.strip_edges()
			if g_name == "": g_name = "Desert Craft #%d" % (published_games.size() + 1)
			_ge_title_edit.text = ""
			published_games.insert(0, { "title": g_name, "genre": _ge_genres[_ge_genre_idx], "downloads": 15, "earned": 0, "accum": 0.0 })
			add_notification("🎮 Play Store: '%s' is LIVE!" % g_name, true)
			_refresh_published_games()

	for g in published_games:
		g["accum"] = float(g["accum"]) + delta
		if float(g["accum"]) >= 10.0:
			g["accum"] = 0.0; g["downloads"] = int(g["downloads"]) + randi_range(8, 35)
			var rev: int = randi_range(10, 50); g["earned"] = int(g["earned"]) + rev; pending_creator_balance += rev
			if current_app == "game_engine": _refresh_published_games()

	# 7. Clean Video Recording
	if _is_recording:
		_rec_accum += delta
		var step: float = 1.0 / maxf(player.video_record_fps, 1.0)
		if _rec_accum >= step:
			_rec_accum = 0.0
			if _rec_frames.size() < player.max_video_frames:
				var img: Image = await player.capture_clean_viewport_image()
				if img != null and not img.is_empty():
					_rec_frames.append(ImageTexture.create_from_image(img))
					_floating_rec_pill.text = "⏹ STOP REC (%.1fs)" % (float(_rec_frames.size()) / maxf(player.video_record_fps, 1.0))

	# 8. Camera Preview & Video Playback
	if is_open() and not is_locked:
		if current_app == "camera" and is_instance_valid(_cam_preview) and not _use_real_front_cam:
			_cam_timer += delta
			if _cam_timer >= 0.12:
				_cam_timer = 0.0
				var limg: Image = get_viewport().get_texture().get_image()
				if limg != null and not limg.is_empty(): _cam_preview.texture = ImageTexture.create_from_image(limg)

		if current_app == "video" and _playing_clip_idx >= 0 and _playing_clip_idx < saved_videos.size():
			var fp_v := str(saved_videos[_playing_clip_idx].get("file_path", ""))
			if fp_v != "" and not FileAccess.file_exists(fp_v):
				_vid_player_rect.texture = _black_fallback_tex
			else:
				var frs: Array = saved_videos[_playing_clip_idx]["frames"]
				if not frs.is_empty() and is_instance_valid(_vid_player_rect):
					_playing_accum += delta
					if _playing_accum >= 1.0 / maxf(player.video_record_fps, 1.0):
						_playing_accum = 0.0
						_playing_frame_idx = (_playing_frame_idx + 1) % frs.size()
						_vid_player_rect.texture = frs[_playing_frame_idx]

		if current_app == "youtube" and _watching_yt_idx >= 0 and _watching_yt_idx < yt_posts.size():
			var y_post: Dictionary = yt_posts[_watching_yt_idx]
			var fp_y := str(y_post.get("file_path", ""))
			if fp_y != "" and not FileAccess.file_exists(fp_y):
				_yt_watch_rect.texture = _black_fallback_tex
			else:
				var yfrs: Array = y_post["frames"]
				if not yfrs.is_empty() and is_instance_valid(_yt_watch_rect):
					_playing_accum += delta
					if _playing_accum >= 1.0 / maxf(player.video_record_fps, 1.0):
						_playing_accum = 0.0
						_playing_frame_idx = (_playing_frame_idx + 1) % yfrs.size()
						_yt_watch_rect.texture = yfrs[_playing_frame_idx]

		if current_app == "instagram" and _watching_ig_idx >= 0 and _watching_ig_idx < insta_posts.size():
			var i_post: Dictionary = insta_posts[_watching_ig_idx]
			var fp_i := str(i_post.get("file_path", ""))
			if fp_i != "" and not FileAccess.file_exists(fp_i):
				_ig_watch_rect.texture = _black_fallback_tex
			else:
				var ifrs: Array = i_post["frames"]
				if not ifrs.is_empty() and is_instance_valid(_ig_watch_rect):
					_playing_accum += delta
					if _playing_accum >= 1.0 / maxf(player.video_record_fps, 1.0):
						_playing_accum = 0.0
						_playing_frame_idx = (_playing_frame_idx + 1) % ifrs.size()
						_ig_watch_rect.texture = ifrs[_playing_frame_idx]
