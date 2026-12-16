@tool
extends EditorPlugin

var dock: Control
var preset_opt: OptionButton
var shape_opt: OptionButton
var color_pick: ColorPickerButton
var metallic_slider: HSlider
var roughness_slider: HSlider
var emit_slider: HSlider
var speed_slider: HSlider
var strength_slider: HSlider
var name_edit: LineEdit
var code_preview: TextEdit
var status_lbl: Label

# Live 3D Preview nodes
var preview_vp: SubViewport
var preview_mesh: MeshInstance3D
var preview_shader: Shader
var preview_mat: ShaderMaterial

func _enter_tree() -> void:
	_build_ui()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)

func _exit_tree() -> void:
	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()

func _process(delta: float) -> void:
	if is_instance_valid(preview_mesh):
		preview_mesh.rotate_y(delta * 0.65)

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "ShaderMaker"
	scroll.custom_minimum_size = Vector2(260, 0)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)
	dock = scroll

	var title := Label.new()
	title.text = "Quick Shader Editor"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# --- LIVE 3D PREVIEW BOX ---
	var vp_container := SubViewportContainer.new()
	vp_container.custom_minimum_size = Vector2(240, 170)
	vp_container.stretch = true
	vbox.add_child(vp_container)

	preview_vp = SubViewport.new()
	preview_vp.size = Vector2i(240, 170)
	preview_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_vp.own_world_3d = true
	vp_container.add_child(preview_vp)

	# Camera
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.35, 2.7)
	cam.look_at_from_position(cam.position, Vector3.ZERO, Vector3.UP)
	preview_vp.add_child(cam)

	# Lighting + Background
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.14, 0.18, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.85, 0.9, 1.0)
	env.ambient_light_energy = 0.65
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	preview_vp.add_child(world_env)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-40, 35, 0)
	key_light.light_energy = 1.4
	preview_vp.add_child(key_light)

	# Preview Mesh & Material
	preview_shader = Shader.new()
	preview_mat = ShaderMaterial.new()
	preview_mat.shader = preview_shader

	preview_mesh = MeshInstance3D.new()
	preview_mesh.mesh = SphereMesh.new()
	preview_mesh.material_override = preview_mat
	preview_vp.add_child(preview_mesh)

	# Shape Selector
	var sh_row := HBoxContainer.new()
	var sh_lbl := Label.new()
	sh_lbl.text = "Preview Shape:"
	sh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shape_opt = OptionButton.new()
	shape_opt.add_item("Sphere", 0)
	shape_opt.add_item("Box (Van Panel)", 1)
	shape_opt.add_item("Plane (Road/Sand)", 2)
	shape_opt.item_selected.connect(_on_shape_changed)
	sh_row.add_child(sh_lbl)
	sh_row.add_child(shape_opt)
	vbox.add_child(sh_row)

	# Preset
	var p_row := HBoxContainer.new()
	var pl := Label.new()
	pl.text = "Preset:"
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_opt = OptionButton.new()
	preset_opt.add_item("Rusty Metal / Van Body", 0)
	preset_opt.add_item("Desert Sand / Heat", 1)
	preset_opt.add_item("Water / Wave", 2)
	preset_opt.add_item("Glass / Windshield", 3)
	preset_opt.add_item("Glow / Engine Heat", 4)
	preset_opt.item_selected.connect(func(_idx): _refresh_code())
	p_row.add_child(pl)
	p_row.add_child(preset_opt)
	vbox.add_child(p_row)

	# Base Color
	var c_row := HBoxContainer.new()
	var cl := Label.new()
	cl.text = "Base Color:"
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	color_pick = ColorPickerButton.new()
	color_pick.color = Color(0.55, 0.35, 0.22, 1.0)
	color_pick.custom_minimum_size = Vector2(90, 26)
	color_pick.color_changed.connect(func(_c): _refresh_code())
	c_row.add_child(cl)
	c_row.add_child(color_pick)
	vbox.add_child(c_row)

	metallic_slider = _add_labeled_slider(vbox, "Metallic", 0.0, 1.0, 0.6)
	roughness_slider = _add_labeled_slider(vbox, "Roughness", 0.0, 1.0, 0.45)
	emit_slider = _add_labeled_slider(vbox, "Emission / Glow", 0.0, 5.0, 0.0)
	speed_slider = _add_labeled_slider(vbox, "Anim Speed", 0.0, 5.0, 1.2)
	strength_slider = _add_labeled_slider(vbox, "Effect Strength", 0.0, 2.0, 0.35)

	# Shader Name
	var nl := Label.new()
	nl.text = "Save Name (no extension):"
	vbox.add_child(nl)
	name_edit = LineEdit.new()
	name_edit.text = "custom_van_shader"
	vbox.add_child(name_edit)

	# Code Preview (Manual edit karne par bhi live update)
	code_preview = TextEdit.new()
	code_preview.custom_minimum_size = Vector2(0, 120)
	code_preview.editable = true
	code_preview.text_changed.connect(_apply_live_preview)
	vbox.add_child(code_preview)

	# Save Buttons
	var save_shader_btn := Button.new()
	save_shader_btn.text = "Save .gdshader Only"
	save_shader_btn.pressed.connect(func(): _save_assets(false))
	vbox.add_child(save_shader_btn)

	var save_mat_btn := Button.new()
	save_mat_btn.text = "Save .gdshader + Material (.tres)"
	save_mat_btn.pressed.connect(func(): _save_assets(true))
	vbox.add_child(save_mat_btn)

	status_lbl = Label.new()
	status_lbl.text = "Live Preview Active."
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(status_lbl)

	_refresh_code()

func _on_shape_changed(idx: int) -> void:
	if not is_instance_valid(preview_mesh):
		return
	match idx:
		0:
			preview_mesh.mesh = SphereMesh.new()
			preview_mesh.rotation = Vector3.ZERO
		1:
			preview_mesh.mesh = BoxMesh.new()
			preview_mesh.rotation = Vector3.ZERO
		2:
			var pm := PlaneMesh.new()
			pm.size = Vector2(2.0, 2.0)
			pm.subdivide_width = 16
			pm.subdivide_depth = 16
			preview_mesh.mesh = pm
			preview_mesh.rotation_degrees = Vector3(25, 0, 0)

func _add_labeled_slider(parent: Control, label_txt: String, mn: float, mx: float, val: float) -> HSlider:
	var l := Label.new()
	l.text = label_txt
	parent.add_child(l)
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = 0.05
	s.value = val
	s.value_changed.connect(func(_v): _refresh_code())
	parent.add_child(s)
	return s

func _generate_shader_code() -> String:
	var p: int = preset_opt.selected
	var c: Color = color_pick.color
	var met: float = metallic_slider.value
	var rgh: float = roughness_slider.value
	var emt: float = emit_slider.value
	var spd: float = speed_slider.value
	var strg: float = strength_slider.value

	var base_header := "shader_type spatial;\n"
	if p == 3:
		base_header += "render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;\n"

	var code := base_header + """
uniform vec4 base_color : source_color = vec4(%.3f, %.3f, %.3f, %.3f);
uniform float metallic_val : hint_range(0.0, 1.0) = %.3f;
uniform float roughness_val : hint_range(0.0, 1.0) = %.3f;
uniform float emission_strength : hint_range(0.0, 5.0) = %.3f;
uniform float anim_speed : hint_range(0.0, 5.0) = %.3f;
uniform float effect_strength : hint_range(0.0, 2.0) = %.3f;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
""" % [c.r, c.g, c.b, c.a, met, rgh, emt, spd, strg]

	match p:
		0: # Rusty Metal
			code += """
void fragment() {
	float grit = hash(floor(UV * 64.0));
	float rust = smoothstep(0.45, 0.85, sin(UV.x * 18.0) * cos(UV.y * 18.0) * 0.5 + 0.5) * effect_strength;
	vec3 rust_col = vec3(0.42, 0.16, 0.06);
	ALBEDO = mix(base_color.rgb, rust_col, clamp(rust, 0.0, 0.85));
	METALLIC = mix(metallic_val, 0.1, clamp(rust, 0.0, 1.0));
	ROUGHNESS = clamp(roughness_val + grit * 0.12 + rust * 0.35, 0.05, 1.0);
	EMISSION = ALBEDO * emission_strength;
}
"""
		1: # Desert Sand / Heat
			code += """
void fragment() {
	float grain = hash(floor(UV * 120.0));
	float ripple = sin(UV.x * 40.0 + sin(UV.y * 10.0) * 1.5 + TIME * anim_speed * 0.2) * 0.5 + 0.5;
	ALBEDO = base_color.rgb * (0.85 + ripple * 0.15 * effect_strength + (grain - 0.5) * 0.08);
	METALLIC = metallic_val * 0.1;
	ROUGHNESS = clamp(roughness_val + 0.25, 0.05, 1.0);
	EMISSION = ALBEDO * emission_strength;
}
"""
		2: # Water / Wave
			code += """
void vertex() {
	VERTEX.y += sin(VERTEX.x * 2.5 + TIME * anim_speed) * cos(VERTEX.z * 2.5 + TIME * anim_speed) * 0.08 * effect_strength;
}
void fragment() {
	float shimmer = sin(UV.x * 30.0 + TIME * anim_speed) * sin(UV.y * 30.0 - TIME * anim_speed) * 0.5 + 0.5;
	ALBEDO = mix(base_color.rgb, vec3(0.85, 0.95, 1.0), shimmer * 0.25 * effect_strength);
	ALPHA = clamp(base_color.a, 0.3, 0.95);
	METALLIC = metallic_val;
	ROUGHNESS = clamp(roughness_val, 0.02, 0.5);
}
"""
		3: # Glass / Windshield
			code += """
void fragment() {
	float fresnel = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0);
	ALBEDO = mix(base_color.rgb, vec3(0.9, 0.96, 1.0), fresnel * effect_strength);
	ALPHA = clamp(0.18 + fresnel * 0.65, 0.12, 0.95);
	METALLIC = metallic_val * 0.5;
	ROUGHNESS = clamp(roughness_val * 0.25, 0.02, 0.35);
}
"""
		4: # Glow / Engine Heat
			code += """
void fragment() {
	float pulse = (sin(TIME * anim_speed * 3.0) * 0.5 + 0.5) * effect_strength;
	ALBEDO = base_color.rgb;
	METALLIC = metallic_val;
	ROUGHNESS = roughness_val;
	EMISSION = base_color.rgb * (emission_strength + pulse * 1.5);
}
"""
	return code

func _refresh_code() -> void:
	if is_instance_valid(code_preview):
		code_preview.text = _generate_shader_code()
		_apply_live_preview()

func _apply_live_preview() -> void:
	if is_instance_valid(preview_shader) and is_instance_valid(code_preview):
		preview_shader.code = code_preview.text

func _save_assets(also_material: bool) -> void:
	var sname := name_edit.text.strip_edges()
	if sname == "":
		status_lbl.text = "Naam daalo!"
		return
	DirAccess.make_dir_recursive_absolute("res://shaders")
	var shader_path := "res://shaders/%s.gdshader" % sname

	var f := FileAccess.open(shader_path, FileAccess.WRITE)
	if f == null:
		status_lbl.text = "Shader save nahi hua."
		return
	f.store_string(code_preview.text)
	f.close()

	get_editor_interface().get_resource_filesystem().scan()

	if also_material:
		var sh := Shader.new()
		sh.code = code_preview.text
		var mat := ShaderMaterial.new()
		mat.shader = sh
		var mat_path := "res://shaders/%s_mat.tres" % sname
		var err := ResourceSaver.save(mat, mat_path)
		if err == OK:
			status_lbl.text = "Saved:\n%s\n%s" % [shader_path, mat_path]
		else:
			status_lbl.text = "Shader saved, Material error: %d" % err
	else:
		status_lbl.text = "Saved: " + shader_path
