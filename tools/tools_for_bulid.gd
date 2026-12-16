@tool
extends EditorScript

# Jahan branch scenes save hongi (folder khud ban jayega)
const SAVE_FOLDER := "res://parts/new_update"

func _run() -> void:
	var selection := EditorInterface.get_selection()
	var selected_nodes := selection.get_selected_nodes()
	
	if selected_nodes.is_empty():
		push_warning("AutoPartBuilder: Pehle Scene Tree mein kisi MeshInstance3D ya Node3D ko select karein!")
		return

	var edited_root := EditorInterface.get_edited_scene_root()
	if edited_root == null:
		push_error("AutoPartBuilder: Koi active scene open nahi hai!")
		return

	# Ensure save folder exists
	if not DirAccess.dir_exists_absolute(SAVE_FOLDER):
		DirAccess.make_dir_recursive_absolute(SAVE_FOLDER)

	var processed_count := 0
	for node in selected_nodes:
		if node == edited_root:
			push_warning("AutoPartBuilder: Root node ko convert nahi kar sakte: " + node.name)
			continue
		if not (node is Node3D):
			push_warning("AutoPartBuilder: Sirf Node3D ya MeshInstance3D select karein: " + node.name)
			continue
		if node is PartSlot or node is SimplePart:
			push_warning("AutoPartBuilder: Yeh pehle se PartSlot ya SimplePart hai: " + node.name)
			continue

		_convert_to_branch_part_slot(node as Node3D, edited_root)
		processed_count += 1

	if processed_count > 0:
		EditorInterface.get_resource_filesystem().scan()
		print("✅ AutoPartBuilder: Total %d part(s) ko SimplePart branch scene + PartSlot mein convert kar diya gaya!" % processed_count)


func _convert_to_branch_part_slot(target_node: Node3D, scene_root: Node) -> void:
	var parent_node := target_node.get_parent()
	if parent_node == null:
		return

	var raw_name: String = target_node.name
	var orig_transform: Transform3D = target_node.transform
	var sibling_idx: int = target_node.get_index()

	# 1. Exact naam se SimplePart.PartType match karna
	var matched_type: SimplePart.PartType = _detect_part_type(raw_name)
	var is_door_part: bool = _check_is_door(raw_name, matched_type)

	# 2. Naya PartSlot banayein (same position/rotation par)
	var slot := PartSlot.new()
	slot.name = "Slot_" + raw_name
	slot.accepted_type = matched_type
	slot.transform = orig_transform
	parent_node.add_child(slot)
	parent_node.move_child(slot, sibling_idx)
	slot.owner = scene_root

	# 3. Naya SimplePart (RigidBody3D) banayein jo Branch Scene ka root banega
	var part_root := SimplePart.new()
	part_root.name = raw_name
	part_root.part_type = matched_type
	part_root.part_name = raw_name # Exact mesh/node ka naam
	part_root.is_door = is_door_part
	part_root.condition = 100.0

	# 4. Target mesh/node ko SimplePart ke andar move karein aur local transform reset karein
	parent_node.remove_child(target_node)
	part_root.add_child(target_node)
	target_node.transform = Transform3D.IDENTITY
	target_node.owner = part_root

	# Agar target_node ke andar aur child meshes hain, unka owner bhi part_root set karein
	_set_owner_recursive(target_node, part_root)

	# 5. Automatic CollisionShape3D generate karein (taaki RigidBody3D aur RayCast kaam kare)
	_generate_collision_for_part(part_root, target_node)

	# 6. Branch Scene (.tscn) save karein
	var safe_file_name := raw_name.validate_filename()
	var scene_path := SAVE_FOLDER.path_join(safe_file_name + ".tscn")
	var packed := PackedScene.new()
	var err := packed.pack(part_root)
	if err != OK:
		push_error("AutoPartBuilder: Scene pack failed for '%s' (Error %d)" % [raw_name, err])
		part_root.free()
		return

	err = ResourceSaver.save(packed, scene_path)
	part_root.free()
	if err != OK:
		push_error("AutoPartBuilder: Scene save failed at '%s' (Error %d)" % [scene_path, err])
		return

	# 7. Saved Branch Scene ko load karke PartSlot ke andar instance (reparent) karein
	var saved_scene := load(scene_path) as PackedScene
	if saved_scene != null:
		var instanced_part := saved_scene.instantiate() as SimplePart
		slot.add_child(instanced_part)
		instanced_part.owner = scene_root
		instanced_part.transform = Transform3D.IDENTITY
		slot.mounted_part = instanced_part
		
		# Ghost mesh aur snap_offset bhi auto-set karein taaki SimpleVehicle ke saath ready rahe
		_setup_slot_ghost_and_offset(slot, instanced_part, scene_root)

	print("🔧 Converted '%s' -> Type: %s | Saved: %s | Slot: %s" % [
		raw_name,
		SimplePart.PartType.keys()[matched_type],
		scene_path,
		slot.name
	])


func _set_owner_recursive(node: Node, new_owner: Node) -> void:
	for ch in node.get_children():
		ch.owner = new_owner
		_set_owner_recursive(ch, new_owner)


func _generate_collision_for_part(part_root: SimplePart, mesh_holder: Node3D) -> void:
	# Check agar pehle se CollisionShape3D hai
	if not part_root.find_children("*", "CollisionShape3D", true, false).is_empty():
		return

	var meshes := mesh_holder.find_children("*", "MeshInstance3D", true, false)
	if mesh_holder is MeshInstance3D:
		meshes.push_front(mesh_holder)

	for m_node in meshes:
		var mi := m_node as MeshInstance3D
		if mi.mesh == null:
			continue
		var shape := mi.mesh.create_convex_shape(true, true)
		if shape != null:
			var col := CollisionShape3D.new()
			col.name = "Col_" + mi.name
			col.shape = shape
			col.transform = _get_rel_transform(mi, part_root)
			part_root.add_child(col)
			col.owner = part_root


func _setup_slot_ghost_and_offset(slot: PartSlot, part: SimplePart, scene_root: Node) -> void:
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.albedo_color = Color(0.15, 1.0, 0.3, 0.4)
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var ghost_root := Node3D.new()
	ghost_root.name = "GhostMesh"
	ghost_root.visible = false
	slot.add_child(ghost_root)
	ghost_root.owner = scene_root

	var center_sum := Vector3.ZERO
	var count := 0
	for m_node in part.find_children("*", "MeshInstance3D", true, false):
		var mi := m_node as MeshInstance3D
		if mi.mesh == null:
			continue
		var g := MeshInstance3D.new()
		g.name = "Ghost_" + mi.name
		g.mesh = mi.mesh
		g.transform = _get_rel_transform(mi, part)
		g.material_override = ghost_mat
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost_root.add_child(g)
		g.owner = scene_root
		center_sum += g.transform * mi.mesh.get_aabb().get_center()
		count += 1

	if count > 0:
		slot.snap_offset = center_sum / float(count)
	slot.ghost_mesh = ghost_root


func _get_rel_transform(node: Node3D, root: Node) -> Transform3D:
	var tf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			tf = (cur as Node3D).transform * tf
		cur = cur.get_parent()
	return tf


# ==========================================
# EXACT NAME TO SimplePart.PartType MATCHER
# ==========================================
func _detect_part_type(mesh_name: String) -> SimplePart.PartType:
	var keys := SimplePart.PartType.keys()
	var clean := mesh_name.strip_edges()

	# 1. Exact case-sensitive match (e.g. "Hood", "Trunk", "car_door_L", "WHEEL_FL")
	for i in range(keys.size()):
		if keys[i] == clean:
			return i as SimplePart.PartType

	# 2. Exact case-insensitive match (e.g. "hood", "bumper_f", "engine")
	var low := clean.to_lower()
	for i in range(keys.size()):
		if keys[i].to_lower() == low:
			return i as SimplePart.PartType

	# 3. Partial / Substring match (e.g. "My_Hood_01" -> Hood, "car_door_L_mesh" -> car_door_L)
	for i in range(keys.size()):
		if low.contains(keys[i].to_lower()):
			return i as SimplePart.PartType

	# 4. Smart keyword fallback
	if low.contains("bonnet") or low.contains("hood"):
		return SimplePart.PartType.Hood
	if low.contains("diggi") or low.contains("trunk") or low.contains("boot"):
		return SimplePart.PartType.Trunk
	if low.contains("door"):
		if low.contains("_l") or low.contains("left"):
			return SimplePart.PartType.car_door_L
		if low.contains("_r") or low.contains("right"):
			return SimplePart.PartType.car_door_R
		return SimplePart.PartType.DOOR_FL
	if low.contains("wheel") or low.contains("tyre"):
		if low.contains("fl"): return SimplePart.PartType.WHEEL_FL
		if low.contains("fr"): return SimplePart.PartType.WHEEL_FR
		if low.contains("rl"): return SimplePart.PartType.WHEEL_RL
		if low.contains("rr"): return SimplePart.PartType.WHEEL_RR
		return SimplePart.PartType.WHEEL
	if low.contains("bumper"):
		return SimplePart.PartType.BUMPER_R if low.contains("_r") or low.contains("rear") else SimplePart.PartType.BUMPER_F
	if low.contains("windshield") or low.contains("glass"):
		return SimplePart.PartType.WINDSHIELD
	if low.contains("steer"):
		return SimplePart.PartType.STEERING
	if low.contains("engine"):
		return SimplePart.PartType.ENGINE
	if low.contains("battery"):
		return SimplePart.PartType.BATTERY
	if low.contains("fuel") or low.contains("tank"):
		return SimplePart.PartType.FUEL_TANK
	if low.contains("tail") or low.contains("light"):
		return SimplePart.PartType.TAILLIGHTS

	return SimplePart.PartType.DETAILS


func _check_is_door(mesh_name: String, p_type: SimplePart.PartType) -> bool:
	var low := mesh_name.to_lower()
	if p_type in [
		SimplePart.PartType.DOOR_FL,
		SimplePart.PartType.DOOR_FR,
		SimplePart.PartType.DOOR_RL,
		SimplePart.PartType.DOOR_RR,
		SimplePart.PartType.DOOR_SLIDE,
		SimplePart.PartType.car_door_L,
		SimplePart.PartType.car_door_R,
		SimplePart.PartType.Hood,
		SimplePart.PartType.Trunk
	]:
		return true
	return low.contains("door") or low.contains("hood") or low.contains("bonnet") or low.contains("trunk") or low.contains("diggi")
