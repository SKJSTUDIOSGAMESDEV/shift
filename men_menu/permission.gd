extends Node

signal permissions_updated(all_granted: bool)

const PERM_CFG_PATH := "user://permissions_state.cfg"

# Zaroori Android Permissions
const REQUIRED_PERMISSIONS: Array[String] = [
	"android.permission.CAMERA",
	"android.permission.RECORD_AUDIO",
	"android.permission.READ_MEDIA_IMAGES",
	"android.permission.READ_MEDIA_VIDEO",
	"android.permission.READ_MEDIA_AUDIO",
	"android.permission.READ_EXTERNAL_STORAGE",
	"android.permission.WRITE_EXTERNAL_STORAGE"
]

var permissions_granted: bool = false
var _prompt_layer: CanvasLayer = null
var _prompt_panel: PanelContainer = null
var _status_lbl: Label = null


func _ready() -> void:
	_load_saved_state()
	_build_app_info_popup()

	if OS.has_feature("android"):
		# Thoda delay taaki main scene load ho jaye
		await get_tree().create_timer(0.6).timeout
		check_and_request_permissions(false)
	else:
		permissions_granted = true
		_save_state()


func _notification(what: int) -> void:
	# Jab user Phone ke "App Info" settings se wapas game mein aaye toh dubara check karein
	if what == NOTIFICATION_APPLICATION_RESUMED and OS.has_feature("android"):
		await get_tree().create_timer(0.3).timeout
		refresh_permission_status()


# ==========================================
# 1. SAVE & LOAD PERMISSION STATE
# ==========================================
func _save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("permissions", "all_granted", permissions_granted)
	cfg.set_value("permissions", "last_checked", Time.get_unix_time_from_system())
	cfg.save(PERM_CFG_PATH)


func _load_saved_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PERM_CFG_PATH) == OK:
		permissions_granted = bool(cfg.get_value("permissions", "all_granted", false))


# ==========================================
# 2. CHECK & REQUEST PERMISSIONS
# ==========================================
func check_and_request_permissions(force_popup_if_denied: bool = true) -> void:
	if not OS.has_feature("android"):
		permissions_granted = true
		_save_state()
		emit_signal("permissions_updated", true)
		return

	if _are_core_permissions_granted():
		permissions_granted = true
		_save_state()
		_hide_popup()
		emit_signal("permissions_updated", true)
		return

	# Android runtime permission dialog trigger karein
	OS.request_permissions()

	# User ke dialog response ke liye 1.2s wait karke status verify karein
	await get_tree().create_timer(1.2).timeout
	refresh_permission_status(force_popup_if_denied)


func refresh_permission_status(show_settings_prompt: bool = true) -> bool:
	if not OS.has_feature("android"):
		permissions_granted = true
		return true

	var ok := _are_core_permissions_granted()
	permissions_granted = ok
	_save_state()
	emit_signal("permissions_updated", ok)

	if ok:
		_hide_popup()
	elif show_settings_prompt:
		_show_popup()

	return ok


func _are_core_permissions_granted() -> bool:
	var granted_list: PackedStringArray = OS.get_granted_permissions()
	var has_cam := granted_list.has("android.permission.CAMERA")
	var has_media := (
		granted_list.has("android.permission.READ_MEDIA_IMAGES")
		or granted_list.has("android.permission.READ_EXTERNAL_STORAGE")
		or granted_list.has("android.permission.WRITE_EXTERNAL_STORAGE")
	)
	return has_cam and has_media


# ==========================================
# 3. OPEN PHONE "APP INFO" SETTINGS DIRECTLY
# ==========================================
func open_android_app_info() -> void:
	if not OS.has_feature("android"):
		return

	# Godot Android Engine singleton se direct App Info kholne ki koshish
	if Engine.has_singleton("GodotAndroid"):
		var android_plugin = Engine.get_singleton("GodotAndroid")
		if android_plugin.has_method("openAppSettings"):
			android_plugin.call("openAppSettings")
			return

	# Fallback: Android Intent URI se direct App Details / Permissions page kholein
	var pkg_name := str(ProjectSettings.get_setting("application/config/name", "com.skj.desertsurvival"))
	if OS.has_method("get_unique_id"):
		# Package intent URI
		var intent_uri := "intent:#Intent;action=android.settings.APPLICATION_DETAILS_SETTINGS;data=package:%s;end" % pkg_name
		var err := OS.shell_open(intent_uri)
		if err != OK:
			OS.shell_open("package:" + pkg_name)


# ==========================================
# 4. CLEAN IN-GAME POPUP FOR APP INFO REDIRECT
# ==========================================
func _build_app_info_popup() -> void:
	_prompt_layer = CanvasLayer.new()
	_prompt_layer.name = "PermissionManagerLayer"
	_prompt_layer.layer = 190
	add_child(_prompt_layer)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 0.5
	_prompt_panel.anchor_bottom = 0.5
	_prompt_panel.offset_left = -180.0
	_prompt_panel.offset_right = 180.0
	_prompt_panel.offset_top = -110.0
	_prompt_panel.offset_bottom = 110.0
	_prompt_panel.visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.11, 0.97)
	sb.border_color = Color(0.35, 0.85, 1.0, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	_prompt_panel.add_theme_stylebox_override("panel", sb)
	_prompt_layer.add_child(_prompt_panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	_prompt_panel.add_child(vb)

	var title := Label.new()
	title.text = "🔐 PERMISSIONS REQUIRED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.45, 0.92, 1.0))
	vb.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.text = "Camera, Storage aur Audio ke liye App Info -> Permissions mein jakar Allow karein."
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 11)
	vb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	var settings_btn := Button.new()
	settings_btn.text = "⚙️ OPEN APP INFO"
	settings_btn.custom_minimum_size = Vector2(145, 36)
	settings_btn.pressed.connect(open_android_app_info)
	btn_row.add_child(settings_btn)

	var retry_btn := Button.new()
	retry_btn.text = "🔄 RECHECK"
	retry_btn.custom_minimum_size = Vector2(105, 36)
	retry_btn.pressed.connect(func(): check_and_request_permissions(true))
	btn_row.add_child(retry_btn)

	var close_btn := Button.new()
	close_btn.text = "LATER"
	close_btn.custom_minimum_size = Vector2(70, 36)
	close_btn.pressed.connect(_hide_popup)
	btn_row.add_child(close_btn)


func _show_popup() -> void:
	if is_instance_valid(_prompt_panel):
		_prompt_panel.visible = true
		_prompt_panel.move_to_front()


func _hide_popup() -> void:
	if is_instance_valid(_prompt_panel):
		_prompt_panel.visible = false
