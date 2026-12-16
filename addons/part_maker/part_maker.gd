@tool
extends EditorPlugin

const RES_FOLDER := "res://part_resources/"
const SCENE_FOLDER := "res://part_scenes/"

var _btn: Button = null

func _enter_tree() -> void:
	_btn = Button.new()
	_btn.text = "⚡ Make DBH Part (.tres)"
	_btn.tooltip_text = "Selected meshes ko .tres Resource + Branch Scene + Slot mein badlein"
	_btn.pressed.connect(_on_build_pressed)
	add_control_to_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, _btn)


func _exit_tree() -> void:
	if is_instance_valid(_btn):
		remove_control_from_container(EditorPlugin.CONTAINER_SPATIAL_EDITOR_MENU, _btn)
		_btn.queue_free()


func _on_build_pressed() -> void:
	var raw_selected := EditorInterface.get_selection().get_selected_nodes()
	var root := EditorInterface.get_edited_scene_root()
	if raw_selected.is_empty() or root == null:
		push_warning("DBH Builder: Pehle Scene Tree mein kisi mesh/node ko select karein!")
		return

	if not DirAccess.dir_exists_absolute(RES_FOLDER):
		DirAccess.make_dir_recursive_absolute(RES_FOLDER)
	if not DirAccess.dir_exists_absolute(SCENE_FOLDER):
		DirAccess.make_dir_recursive_absolute(SCENE_FOLDER)

	# Filter: Agar parent aur child dono selected hain, toh sirf top parent ko rakhein
	var top_targets: Array[Node3D] = []
	for node in raw_selected:
		if node == root or not (node is Node3D):
			continue
		if node is PartSlot or node is SimplePart or node is VehicleWheel3D:
			continue
		if _has_selected_ancestor(node, raw_selected):
			continue
		top_targets.append(node as Node3D)

	if top_targets.is_empty():
		push_warning("DBH Builder: Koi valid Node3D/MeshInstance3D select nahi hua!")
		return

	var done := 0
	for target in top_targets:
		if is_instance_valid(target):
			_build_single_dbh_part(target, root)
			done += 1

	if done > 0:
		EditorInterface.get_resource_filesystem().scan()
		print("✅ DBH Builder: %d part(s) ek saath convert ho gaye!" % done)


func _has_selected_ancestor(node: Node, selected_list: Array[Node]) -> bool:
	var cur := node.get_parent()
	while cur != null:
		if selected_list.has(cur):
			return true
		cur = cur.get_parent()
	return false


func _find_nearest_wheel_node(root: Node, world_pos: Vector3) -> VehicleWheel3D:
	var best_w: VehicleWheel3D = null
	var best_d := 1.2 # 1.2 meter ke andar sabse nazdeeki VehicleWheel3D
	for ch in root.find_children("*", "VehicleWheel3D", true, false):
		var w := ch as VehicleWheel3D
		var d := w.global_position.distance_to(world_pos)
		if d < best_d:
			best_d = d
			best_w = w
	return best_w


func _build_single_dbh_part(target: Node3D, scene_root: Node) -> void:
	var parent := target.get_parent()
	if parent == null:
		return

	var exact_name: String = target.name
	var safe_file: String = exact_name.validate_filename()
	var orig_global_tf: Transform3D = target.global_transform
	var idx: int = target.get_index()

	# Agar wheel mesh hai aur VehicleWheel3D ke bahar hai, toh uske andar attach karein
	var slot_parent: Node3D = parent as Node3D
	var is_wheel := exact_name.to_lower().contains("wheel") or exact_name.to_lower().contains("tyre")
	if is_wheel and not (parent is VehicleWheel3D):
		var near_w := _find_nearest_wheel_node(scene_root, orig_global_tf.origin)
		if near_w != null:
			slot_parent = near_w

	# 1. .tres Resource file banayein
	var res_path := RES_FOLDER.path_join(safe_file + ".tres")
	var data := VehiclePartData.new()
	data.part_id = exact_name
	data.display_name = exact_name
	data.slot_category = exact_name
	data.is_openable = _is_openable_name(exact_name)
	data.hinge_axis = Vector3.RIGHT if _is_lid_name(exact_name) else Vector3.UP
	ResourceSaver.save(data, res_path)
	var saved_res := load(res_path) as VehiclePartData

	# 2. DBHPartSlot banayein
	var slot := DBHPartSlot.new()
	slot.name = "Slot_" + exact_name
	slot.accepted_part_data = saved_res
	slot_parent.add_child(slot)
	if slot_parent == parent:
		slot_parent.move_child(slot, idx)
	slot.global_transform = orig_global_tf
	slot.owner = scene_root

	# 3. DBHPart (RigidBody3D) branch scene banayein
	var part := DBHPart.new()
	part.name = exact_name
	part.part_name = exact_name
	part.part_data = saved_res
	part.is_door = saved_res.is_openable

	parent.remove_child(target)
	part.add_child(target)
	target.transform = Transform3D.IDENTITY
	target.owner = part
	_set_owner_recursive(target, part)

	_generate_collision(part, target)

	var tscn_path := SCENE_FOLDER.path_join(safe_file + ".tscn")
	var packed := PackedScene.new()
	if packed.pack(part) == OK:
		ResourceSaver.save(packed, tscn_path)
	part.free()

	# 4. Saved Branch Scene ko Slot ke andar mount karein
	var inst := (load(tscn_path) as PackedScene).instantiate() as DBHPart
	slot.add_child(inst)
	inst.owner = scene_root
	inst.transform = Transform3D.IDENTITY
	slot.mounted_part = inst
	_create_ghost_mesh(slot, inst, scene_root)


func _is_openable_name(n: String) -> bool:
	var low := n.to_lower()
	return low.contains("door") or low.contains("hood") or low.contains("bonnet") or low.contains("trunk") or low.contains("diggi")


func _is_lid_name(n: String) -> bool:
	var low := n.to_lower()
	return low.contains("hood") or low.contains("bonnet") or low.contains("trunk") or low.contains("diggi")


func _set_owner_recursive(n: Node, o: Node) -> void:
	for c in n.get_children():
		c.owner = o
		_set_owner_recursive(c, o)


func _generate_collision(part: Node3D, holder: Node3D) -> void:
	var meshes := holder.find_children("*", "MeshInstance3D", true, false)
	if holder is MeshInstance3D:
		meshes.push_front(holder)
	for m in meshes:
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var sh := mi.mesh.create_convex_shape(true, true)
		if sh != null:
			var col := CollisionShape3D.new()
			col.name = "Col_" + mi.name
			col.shape = sh
			col.transform = _rel_tf(mi, part)
			part.add_child(col)
			col.owner = part


func _create_ghost_mesh(slot: PartSlot, part: Node3D, scene_root: Node) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 1.0, 0.3, 0.4)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var ghost_root := Node3D.new()
	ghost_root.name = "GhostMesh"
	ghost_root.visible = false
	slot.add_child(ghost_root)
	ghost_root.owner = scene_root

	var center_sum := Vector3.ZERO
	var count := 0
	for m in part.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var g := MeshInstance3D.new()
		g.mesh = mi.mesh
		g.transform = _rel_tf(mi, part)
		g.material_override = mat
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost_root.add_child(g)
		g.owner = scene_root
		center_sum += g.transform * mi.mesh.get_aabb().get_center()
		count += 1

	if count > 0:
		slot.snap_offset = center_sum / float(count)
	slot.ghost_mesh = ghost_root


func _rel_tf(node: Node3D, root: Node) -> Transform3D:
	var tf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			tf = (cur as Node3D).transform * tf
		cur = cur.get_parent()
	return tf
