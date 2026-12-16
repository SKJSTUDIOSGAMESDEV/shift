# ==============================================================================
# van_svg_hud_integration.gd
# Paste these 2 functions into your van.gd (SimpleVehicle) to activate all
# AAA SVG textures from res://svg_hud/ automatically!
# ==============================================================================

func _load_svg_style(svg_path: String, margin: int = 10) -> StyleBoxTexture:
	if not ResourceLoader.exists(svg_path):
		return null
	var tex := load(svg_path) as Texture2D
	if tex == null:
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

# Replace inside _ensure_port_ui_assets() in van.gd:
#   var p_svg := _load_svg_style("res://svg_hud/hud_panel_bg.svg", 14)
#   _ui_tex_cache["panel"] = p_svg if p_svg != null else _make_sculpted_style(Color(0.04, 0.05, 0.07, 0.42), Color(1.0, 1.0, 1.0, 0.78), 10, 1, 2)
#   var s_svg := _load_svg_style("res://svg_hud/speedo_cluster_bg.svg", 14)
#   _ui_tex_cache["speedo_panel"] = s_svg if s_svg != null else _ui_tex_cache["panel"]
#   _ui_tex_cache["btn_dark"] = _load_svg_style("res://svg_hud/btn_utility_dark.svg", 9)
#   _ui_tex_cache["btn_amber"] = _load_svg_style("res://svg_hud/btn_utility_active.svg", 9)
#   _ui_tex_cache["btn_green"] = _load_svg_style("res://svg_hud/btn_engine_on.svg", 9)
#   _ui_tex_cache["btn_red"] = _load_svg_style("res://svg_hud/btn_engine_off.svg", 9)
#   _ui_tex_cache["gas_pedal"] = _load_svg_style("res://svg_hud/pedal_gas.svg", 12)
#   _ui_tex_cache["brake_pedal"] = _load_svg_style("res://svg_hud/pedal_brake.svg", 12)
#   _ui_tex_cache["wheel_tex"] = load("res://svg_hud/steering_wheel.svg") as Texture2D
#
# In _build_inbuilt_hud(), apply to _tc_panel, _gas_btn and _brk_btn:
#   _tc_panel.add_theme_stylebox_override("panel", _ui_tex_cache["speedo_panel"])
#   _gas_btn.add_theme_stylebox_override("normal", _ui_tex_cache["gas_pedal"])
#   _gas_btn.add_theme_stylebox_override("hover", _ui_tex_cache["gas_pedal"])
#   _gas_btn.add_theme_stylebox_override("pressed", _ui_tex_cache["gas_pedal"])
#   _brk_btn.add_theme_stylebox_override("normal", _ui_tex_cache["brake_pedal"])
#   _brk_btn.add_theme_stylebox_override("hover", _ui_tex_cache["brake_pedal"])
#   _brk_btn.add_theme_stylebox_override("pressed", _ui_tex_cache["brake_pedal"])
