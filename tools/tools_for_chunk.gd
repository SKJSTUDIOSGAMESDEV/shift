@tool
extends EditorScript

# ==============================================================================
# GlbToTscnConverter.gd (Godot 4.8 Android - EditorScript)
# Run via: Script Editor -> File -> Run (or Ctrl+Shift+X)
# ==============================================================================

## Apne folder paths yahan set karein:
const SOURCE_FOLDER: String = "res://DBH_20_Chunks_Curved/"
const OUTPUT_FOLDER: String = "res://chunks"

const COLLISION_LAYER_NUM: int = 1
const ADD_ROAD_AND_TERRAIN_GROUPS: bool = true
const DISABLE_SHADOWS_FOR_MOBILE: bool = true


func _run() -> void:
	if not DirAccess.dir_exists_absolute(SOURCE_FOLDER):
		push_error("Source folder nahi mila: " + SOURCE_FOLDER)
		return

	if not DirAccess.dir_exists_absolute(OUTPUT_FOLDER):
		DirAccess.make_dir_recursive_absolute(OUTPUT_FOLDER)

	var dir := DirAccess.open(SOURCE_FOLDER)
	if dir == null:
		push_error("Source folder open nahi hua: " + SOURCE_FOLDER)
		return

	var converted_count := 0
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".glb"):
			var glb_path := SOURCE_FOLDER.path_join(file_name)
			var base_name := file_name.get_basename()
			var tscn_path := OUTPUT_FOLDER.path_join(base_name + ".tscn")
			if _convert_single_glb(glb_path, tscn_path, base_name):
				converted_count += 1
		file_name = dir.get_next()
	dir.list_dir_end()

	EditorInterface.get_resource_filesystem().scan()
	print("DONE! Total %d .glb files converted to .tscn in %s" % [converted_count, OUTPUT_FOLDER])


func _convert_single_glb(glb_path: String, tscn_path: String, base_name: String) -> bool:
	var packed := load(glb_path) as PackedScene
	if packed == null:
		push_warning("Load fail hua: " + glb_path)
		return false

	var src_root := packed.instantiate()
	if src_root == null:
		return false

	var new_root := Node3D.new()
	new_root.name = base_name
	if ADD_ROAD_AND_TERRAIN_GROUPS:
		new_root.add_to_group("terrain")
		if "road" in base_name.to_lower():
			new_root.add_to_group("road")

	_extract_meshes_to_static_bodies(src_root, new_root, new_root)
	src_root.queue_free()

	var out_packed := PackedScene.new()
	var err := out_packed.pack(new_root)
	new_root.queue_free()

	if err != OK:
		push_error("Pack fail hua for %s (err=%d)" % [base_name, err])
		return false

	err = ResourceSaver.save(out_packed, tscn_path)
	if err != OK:
		push_error("Save fail hua: " + tscn_path)
		return false

	print("Saved: ", tscn_path)
	return true


func _extract_meshes_to_static_bodies(node: Node, target_parent: Node3D, scene_owner: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var sb := StaticBody3D.new()
			sb.name = mi.name + "_Body"
			sb.transform = mi.transform
			sb.collision_layer = COLLISION_LAYER_NUM
			sb.collision_mask = COLLISION_LAYER_NUM
			if ADD_ROAD_AND_TERRAIN_GROUPS:
				sb.add_to_group("terrain")
				if "road" in String(mi.name).to_lower() or "highway" in String(mi.name).to_lower():
					sb.add_to_group("road")
			target_parent.add_child(sb)
			sb.owner = scene_owner

			var new_mi := MeshInstance3D.new()
			new_mi.name = mi.name
			new_mi.mesh = mi.mesh
			new_mi.material_override = mi.material_override
			if DISABLE_SHADOWS_FOR_MOBILE:
				new_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sb.add_child(new_mi)
			new_mi.owner = scene_owner

			var shape := mi.mesh.create_trimesh_shape()
			if shape != null:
				var cs := CollisionShape3D.new()
				cs.name = mi.name + "_Col"
				cs.shape = shape
				sb.add_child(cs)
				cs.owner = scene_owner

	for child in node.get_children():
		_extract_meshes_to_static_bodies(child, target_parent, scene_owner)
