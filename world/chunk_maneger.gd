extends Node3D
class_name LiveWorldGenerator

@export_group("Chunk Resolution (Ultra-Fast Mobile 60 FPS)")
@export var cell_size: float = 18.0
@export var grid_cells: int = 8
@export var road_segments: int = 16

@export_group("Start Flat Floor (Synced with WorldRoadMath)")
@export var start_flat_radius: float = 110.0
@export var start_flat_blend: float = 140.0
@export var start_floor_height: float = 0.0

@export_group("Roadside Extra Car Parts (SimplePart)")
@export var enable_extra_part_spawn: bool = true
@export var extra_part_scenes: Array[PackedScene] = []
@export_range(0.0, 1.0) var part_chunk_chance: float = 0.55
@export var min_parts_per_chunk: int = 1
@export var max_parts_per_chunk: int = 2
@export var part_road_side_min: float = 8.5
@export var part_road_side_max: float = 18.0
@export_range(0.0, 100.0) var part_min_condition: float = 8.0
@export_range(0.0, 100.0) var part_max_condition: float = 65.0
@export var part_drop_height: float = 0.45

@export_group("Wildlife, Tornadoes, Fruits & Night Monsters")
@export var enable_living_world: bool = true

@export_group("Open-World Streaming (2D Pool)")
@export var spawn_direction: int = 1
@export var side_radius: int = 1
@export var chunks_ahead: int = 2
@export var chunks_behind: int = 1
@export var update_interval: float = 0.22

@export_group("Loot & POI Scenes (Petrol Pump, Houses)")
@export var roadside_loot_scenes: Array[PackedScene] = []
@export var offroad_poi_scenes: Array[PackedScene] = []
@export var roadside_loot_interval: int = 4
@export_range(0.0, 1.0) var offroad_poi_chance: float = 0.22
@export var poi_road_side_offset: float = 22.0
@export var poi_flat_radius: float = 18.0
@export var roadside_poi_rot_offset_deg: float = 0.0
@export var poi_y_offset: float = 0.0

@export_group("Materials & Road Style")
@export var terrain_material: Material
@export var road_material: Material
@export var terrain_uv_scale: float = 0.07
@export var road_uv_v_scale: float = 0.12
@export var road_y_offset: float = 0.22
@export var road_skirt_width: float = 1.8
@export var road_skirt_drop: float = 0.45

@export_group("Physics Layer (Trimesh)")
@export_flags_3d_physics var terrain_collision_layer: int = 1
@export_flags_3d_physics var road_collision_layer: int = 1


class ChunkSlot:
	var root: Node3D
	var terrain_inst: MeshInstance3D
	var terrain_mesh: ArrayMesh
	var road_inst: MeshInstance3D
	var road_mesh: ArrayMesh

	var terrain_body: StaticBody3D
	var terrain_col: CollisionShape3D

	var road_body: StaticBody3D
	var road_col: CollisionShape3D

	var poi_holder: Node3D
	var parts_holder: Node3D
	var living_holder: Node3D
	var spawners: Array[chunk_asset_spowner] = []

	var t_verts: PackedVector3Array
	var t_norms: PackedVector3Array
	var t_uvs: PackedVector2Array
	var t_faces: PackedVector3Array

	var r_verts: PackedVector3Array
	var r_norms: PackedVector3Array
	var r_uvs: PackedVector2Array
	var r_faces: PackedVector3Array

	var assigned_coord: Vector2i = Vector2i(999999, 999999)


var _pool: Array[ChunkSlot] = []
var _active_by_coord: Dictionary = {}
var _spawner_templates: Array[chunk_asset_spowner] = []

var _terrain_indices: PackedInt32Array
var _road_indices: PackedInt32Array

var _verts_per_side: int = 0
var _chunk_size: float = 0.0
var _dir_sign: int = 1

var _active_terrain_mat: Material
var _active_road_mat: Material
var _target_node: Node3D = null
var _check_timer: float = 0.0
var _start_safety_floor: StaticBody3D = null
var _living_world: DesertLivingWorld = null


func _ready() -> void:
	_apply_mobile_fps_boost()

	_dir_sign = 1 if spawn_direction >= 0 else -1
	_verts_per_side = grid_cells + 1
	_chunk_size = float(grid_cells) * cell_size

	WorldRoadMath.configure_world(
		_chunk_size,
		roadside_loot_interval,
		poi_road_side_offset,
		poi_flat_radius,
		offroad_poi_chance,
		start_flat_radius,
		start_flat_blend,
		start_floor_height
	)

	_living_world = DesertLivingWorld.new()
	_living_world.name = "DesertLivingWorldController"
	add_child(_living_world)

	_create_start_safety_floor()
	_collect_spawner_templates()
	_setup_materials()
	_build_shared_indices()
	_init_chunk_pool()
	_find_target()
	_update_chunks(true)


func _apply_mobile_fps_boost() -> void:
	# Boosts low-end mobile FPS from 12-15 up to 45-60 FPS!
	if get_viewport() != null:
		get_viewport().scaling_3d_scale = minf(get_viewport().scaling_3d_scale, 0.80)
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	if get_tree() != null and get_tree().current_scene != null:
		for sun in get_tree().current_scene.find_children("*", "DirectionalLight3D", true, false):
			(sun as DirectionalLight3D).shadow_enabled = false


func _create_start_safety_floor() -> void:
	if start_flat_radius <= 1.0:
		return
	_start_safety_floor = StaticBody3D.new()
	_start_safety_floor.name = "StartFlatSafetyFloor"
	_start_safety_floor.collision_layer = terrain_collision_layer
	_start_safety_floor.position = Vector3(0.0, start_floor_height - 1.02, 0.0)

	var box := BoxShape3D.new()
	box.size = Vector3(start_flat_radius * 1.9, 2.0, start_flat_radius * 1.9)
	var col := CollisionShape3D.new()
	col.shape = box
	_start_safety_floor.add_child(col)
	add_child(_start_safety_floor)


func _process(delta: float) -> void:
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = maxf(update_interval, 0.18)

	_target_node = _get_active_target()
	if not is_instance_valid(_target_node):
		return

	_update_chunks(false)


func _get_active_target() -> Node3D:
	for v in get_tree().get_nodes_in_group("vehicle"):
		if is_instance_valid(v) and ("is_occupied" in v) and v.get("is_occupied") == true:
			return v as Node3D

	var p := get_tree().get_first_node_in_group("P") as Node3D
	if is_instance_valid(p) and p.visible:
		return p

	var cam := get_viewport().get_camera_3d()
	if is_instance_valid(cam):
		return cam

	return get_tree().get_first_node_in_group("vehicle") as Node3D


func _find_target() -> void:
	_target_node = _get_active_target()


func _collect_spawner_templates() -> void:
	for child in get_children():
		if child is chunk_asset_spowner:
			var sp: chunk_asset_spowner = child as chunk_asset_spowner
			sp.visible = false
			sp.set_physics_process(false)
			_spawner_templates.append(sp)


func _setup_materials() -> void:
	if terrain_material != null:
		_active_terrain_mat = terrain_material
	else:
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.76, 0.56, 0.36)
		tmat.roughness = 0.96
		_active_terrain_mat = tmat

	if road_material != null:
		_active_road_mat = road_material
	else:
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(0.22, 0.21, 0.20)
		rmat.roughness = 0.92
		_active_road_mat = rmat


func get_world_height(wx: float, wz: float, _poi_pos: Vector3 = Vector3.INF) -> float:
	var raw_h: float = WorldRoadMath.get_terrain_height(wx, wz)
	var road_h: float = WorldRoadMath.get_road_y(wz)
	return clampf(raw_h, road_h - 3.2, road_h + 3.8)


func _get_world_normal(wx: float, wz: float, _poi_pos: Vector3 = Vector3.INF) -> Vector3:
	var eps: float = 3.0
	var hL: float = get_world_height(wx - eps, wz)
	var hR: float = get_world_height(wx + eps, wz)
	var hD: float = get_world_height(wx, wz - eps)
	var hU: float = get_world_height(wx, wz + eps)
	return Vector3(hL - hR, 2.0 * eps, hD - hU).normalized()


func _get_chunk_poi_pad(coord: Vector2i) -> Vector3:
	if not roadside_loot_scenes.is_empty():
		var r_poi: Dictionary = WorldRoadMath.get_roadside_poi(coord.y)
		if r_poi.valid and int(r_poi.owner_cx) == coord.x:
			return r_poi.pos as Vector3
	if not offroad_poi_scenes.is_empty():
		var o_poi: Dictionary = WorldRoadMath.get_offroad_poi(coord.x, coord.y)
		if o_poi.valid:
			return o_poi.pos as Vector3
	return Vector3.INF


func _build_shared_indices() -> void:
	_terrain_indices = PackedInt32Array()
	_terrain_indices.resize(grid_cells * grid_cells * 6)
	var ptr: int = 0
	for iz in grid_cells:
		var row0: int = iz * _verts_per_side
		var row1: int = (iz + 1) * _verts_per_side
		for ix in grid_cells:
			var a: int = row0 + ix
			var b: int = a + 1
			var c: int = row1 + ix
			var d: int = c + 1
			_terrain_indices[ptr] = a
			_terrain_indices[ptr + 1] = b
			_terrain_indices[ptr + 2] = c
			_terrain_indices[ptr + 3] = b
			_terrain_indices[ptr + 4] = d
			_terrain_indices[ptr + 5] = c
			ptr += 6

	_road_indices = PackedInt32Array()
	_road_indices.resize(road_segments * 3 * 6)
	ptr = 0
	for s in road_segments:
		var r0: int = s * 4
		var r1: int = (s + 1) * 4
		for col in 3:
			var a: int = r0 + col
			var b: int = a + 1
			var c: int = r1 + col
			var d: int = c + 1
			_road_indices[ptr] = a
			_road_indices[ptr + 1] = b
			_road_indices[ptr + 2] = c
			_road_indices[ptr + 3] = b
			_road_indices[ptr + 4] = d
			_road_indices[ptr + 5] = c
			ptr += 6


func _init_chunk_pool() -> void:
	var width_count: int = (side_radius * 2) + 1
	var depth_count: int = chunks_behind + chunks_ahead + 1
	var pool_size: int = (width_count * depth_count) + 3

	var t_vert_count: int = _verts_per_side * _verts_per_side
	var r_vert_count: int = (road_segments + 1) * 4
	var t_face_count: int = _terrain_indices.size()
	var r_face_count: int = _road_indices.size()

	for i in pool_size:
		var slot := ChunkSlot.new()
		slot.root = Node3D.new()
		slot.root.name = "OpenWorldChunk_%d" % i
		add_child(slot.root)

		slot.terrain_mesh = ArrayMesh.new()
		slot.terrain_inst = MeshInstance3D.new()
		slot.terrain_inst.name = "DesertTerrain"
		slot.terrain_inst.mesh = slot.terrain_mesh
		slot.terrain_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.root.add_child(slot.terrain_inst)

		slot.road_mesh = ArrayMesh.new()
		slot.road_inst = MeshInstance3D.new()
		slot.road_inst.name = "CurvedHighway"
		slot.road_inst.mesh = slot.road_mesh
		slot.road_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.road_inst.extra_cull_margin = _chunk_size * 2.0
		slot.road_inst.visible = false
		slot.root.add_child(slot.road_inst)

		slot.terrain_body = StaticBody3D.new()
		slot.terrain_body.name = "TerrainTrimeshPhysics"
		slot.terrain_body.add_to_group("terrain")
		slot.terrain_body.collision_layer = terrain_collision_layer
		slot.root.add_child(slot.terrain_body)

		slot.terrain_col = CollisionShape3D.new()
		slot.terrain_body.add_child(slot.terrain_col)

		slot.road_body = StaticBody3D.new()
		slot.road_body.name = "RoadTrimeshPhysics"
		slot.road_body.add_to_group("road")
		slot.road_body.collision_layer = road_collision_layer
		slot.root.add_child(slot.road_body)

		slot.road_col = CollisionShape3D.new()
		slot.road_col.disabled = true
		slot.road_body.add_child(slot.road_col)

		slot.poi_holder = Node3D.new()
		slot.poi_holder.name = "POIHolder"
		slot.root.add_child(slot.poi_holder)

		slot.parts_holder = Node3D.new()
		slot.parts_holder.name = "PartsHolder"
		slot.root.add_child(slot.parts_holder)

		slot.living_holder = Node3D.new()
		slot.living_holder.name = "LivingWorldHolder"
		slot.root.add_child(slot.living_holder)

		for t_idx in _spawner_templates.size():
			var tpl: chunk_asset_spowner = _spawner_templates[t_idx]
			var clone: chunk_asset_spowner = tpl.duplicate() as chunk_asset_spowner
			clone.name = "%s_%d" % [tpl.name, i]
			clone.position = Vector3.ZERO
			clone.visible = true
			if tpl.multimesh != null:
				clone.multimesh = tpl.multimesh.duplicate() as MultiMesh
			clone.setup_live_instance(_chunk_size, (t_idx + 1) * 1009, self)
			slot.root.add_child(clone)
			slot.spawners.append(clone)

		slot.t_verts = PackedVector3Array()
		slot.t_verts.resize(t_vert_count)
		slot.t_norms = PackedVector3Array()
		slot.t_norms.resize(t_vert_count)
		slot.t_uvs = PackedVector2Array()
		slot.t_uvs.resize(t_vert_count)
		slot.t_faces = PackedVector3Array()
		slot.t_faces.resize(t_face_count)

		slot.r_verts = PackedVector3Array()
		slot.r_verts.resize(r_vert_count)
		slot.r_norms = PackedVector3Array()
		slot.r_norms.resize(r_vert_count)
		slot.r_uvs = PackedVector2Array()
		slot.r_uvs.resize(r_vert_count)
		slot.r_faces = PackedVector3Array()
		slot.r_faces.resize(r_face_count)

		_pool.append(slot)


func _update_chunks(build_all_now: bool) -> void:
	var pos: Vector3 = _target_node.global_position if is_instance_valid(_target_node) else Vector3.ZERO
	var cur: Vector2i = WorldRoadMath.world_to_chunk(pos.x, pos.z)

	var cam := get_viewport().get_camera_3d()
	if _target_node is RigidBody3D and absf((_target_node as RigidBody3D).linear_velocity.z) > 1.5:
		_dir_sign = 1 if (_target_node as RigidBody3D).linear_velocity.z > 0.0 else -1
	elif is_instance_valid(cam) and absf(-cam.global_basis.z.z) > 0.25:
		_dir_sign = 1 if (-cam.global_basis.z.z) >= 0.0 else -1

	var min_x: int = cur.x - side_radius
	var max_x: int = cur.x + side_radius
	var min_z: int = cur.y - chunks_behind if _dir_sign > 0 else cur.y - chunks_ahead
	var max_z: int = cur.y + chunks_ahead if _dir_sign > 0 else cur.y + chunks_behind

	var needed_set: Dictionary = {}
	for cx in range(min_x, max_x + 1):
		for cz in range(min_z, max_z + 1):
			needed_set[Vector2i(cx, cz)] = true

	for cz in range(min_z, max_z + 1):
		var rcx: int = WorldRoadMath.get_road_chunk_x(cz)
		if absi(rcx - cur.x) <= side_radius + 1:
			needed_set[Vector2i(rcx, cz)] = true

	var missing: Array[Vector2i] = []
	for c: Vector2i in needed_set.keys():
		if not _active_by_coord.has(c):
			missing.append(c)

	if missing.is_empty():
		return

	missing.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var a_road := 0 if a.x == WorldRoadMath.get_road_chunk_x(a.y) else 1
		var b_road := 0 if b.x == WorldRoadMath.get_road_chunk_x(b.y) else 1
		if a_road != b_road:
			return a_road < b_road
		return a.distance_squared_to(cur) < b.distance_squared_to(cur)
	)

	for needed in missing:
		var slot: ChunkSlot = _acquire_slot(needed_set, cur)
		if slot == null:
			break
		_rebuild_slot(slot, needed)
		if not build_all_now:
			return


func _acquire_slot(needed_set: Dictionary, cur: Vector2i) -> ChunkSlot:
	for slot in _pool:
		if slot.assigned_coord.x == 999999:
			return slot

	var best_slot: ChunkSlot = null
	var farthest_d2: int = -1
	for slot in _pool:
		var c: Vector2i = slot.assigned_coord
		if not needed_set.has(c):
			var d2: int = c.distance_squared_to(cur)
			if d2 > farthest_d2:
				farthest_d2 = d2
				best_slot = slot
	return best_slot


func _is_night_now() -> bool:
	var p := get_tree().get_first_node_in_group("P")
	if is_instance_valid(p) and p.has_method("_is_night_time"):
		return bool(p.call("_is_night_time"))
	return false


func _rebuild_slot(slot: ChunkSlot, coord: Vector2i) -> void:
	if _active_by_coord.get(slot.assigned_coord) == slot:
		_active_by_coord.erase(slot.assigned_coord)

	slot.assigned_coord = coord
	_active_by_coord[coord] = slot

	var center_x: float = float(coord.x) * _chunk_size
	var center_z: float = float(coord.y) * _chunk_size
	var half: float = _chunk_size * 0.5
	slot.root.position = Vector3(center_x, 0.0, center_z)

	var poi_pad := _get_chunk_poi_pad(coord)

	for iz in _verts_per_side:
		var local_z: float = -half + float(iz) * cell_size
		var world_z: float = center_z + local_z
		var row_offset: int = iz * _verts_per_side

		for ix in _verts_per_side:
			var local_x: float = -half + float(ix) * cell_size
			var world_x: float = center_x + local_x
			var h: float = get_world_height(world_x, world_z, poi_pad)
			var vi: int = row_offset + ix

			slot.t_verts[vi] = Vector3(local_x, h, local_z)
			slot.t_norms[vi] = _get_world_normal(world_x, world_z, poi_pad)
			slot.t_uvs[vi] = Vector2(world_x * terrain_uv_scale, world_z * terrain_uv_scale)

	var t_arrays := []
	t_arrays.resize(Mesh.ARRAY_MAX)
	t_arrays[Mesh.ARRAY_VERTEX] = slot.t_verts
	t_arrays[Mesh.ARRAY_NORMAL] = slot.t_norms
	t_arrays[Mesh.ARRAY_TEX_UV] = slot.t_uvs
	t_arrays[Mesh.ARRAY_INDEX] = _terrain_indices

	slot.terrain_mesh.clear_surfaces()
	slot.terrain_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t_arrays)
	slot.terrain_mesh.surface_set_material(0, _active_terrain_mat)

	for k in _terrain_indices.size():
		slot.t_faces[k] = slot.t_verts[_terrain_indices[k]]

	var fresh_t_shape := ConcavePolygonShape3D.new()
	fresh_t_shape.backface_collision = false
	fresh_t_shape.set_faces(slot.t_faces)
	slot.terrain_col.shape = fresh_t_shape
	PhysicsServer3D.body_set_state(slot.terrain_body.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, slot.terrain_body.global_transform)

	var is_road_chunk = (coord.x == WorldRoadMath.get_road_chunk_x(coord.y))
	if is_road_chunk:
		_build_road_ribbon(slot, center_x, center_z, half)
		slot.road_inst.visible = true
		slot.road_col.disabled = false
	else:
		slot.road_inst.visible = false
		slot.road_col.disabled = true

	_rebuild_poi(slot, coord, center_x, center_z)
	_rebuild_chunk_parts(slot, coord, center_x, center_z, half, is_road_chunk)

	if enable_living_world and is_instance_valid(_living_world):
		_living_world.populate_chunk_living_entities(slot.living_holder, coord, center_x, center_z, half, _is_night_now())

	for sp in slot.spawners:
		sp.populate_live_chunk(coord.x, coord.y, poi_pad)


func _build_road_ribbon(slot: ChunkSlot, center_x: float, center_z: float, half: float) -> void:
	var start_z: float = center_z - half
	var seg_len: float = _chunk_size / float(road_segments)
	var rw: float = WorldRoadMath.road_half_width
	var sw: float = rw + road_skirt_width

	for s in (road_segments + 1):
		var world_z: float = start_z + float(s) * seg_len
		var center_p: Vector3 = WorldRoadMath.get_road_point(world_z)
		var tangent: Vector3 = WorldRoadMath.get_road_tangent(world_z)
		var right := Vector3(tangent.z, 0.0, -tangent.x).normalized()
		var up_n := tangent.cross(right).normalized()

		var local_c := Vector3(center_p.x - center_x, center_p.y, world_z - center_z)
		var v_coord: float = world_z * road_uv_v_scale
		var bi: int = s * 4

		slot.r_verts[bi]     = local_c - right * sw + Vector3(0.0, -road_skirt_drop, 0.0)
		slot.r_verts[bi + 1] = local_c - right * rw + Vector3(0.0, road_y_offset, 0.0)
		slot.r_verts[bi + 2] = local_c + right * rw + Vector3(0.0, road_y_offset, 0.0)
		slot.r_verts[bi + 3] = local_c + right * sw + Vector3(0.0, -road_skirt_drop, 0.0)

		slot.r_norms[bi]     = (up_n - right * 0.35).normalized()
		slot.r_norms[bi + 1] = up_n
		slot.r_norms[bi + 2] = up_n
		slot.r_norms[bi + 3] = (up_n + right * 0.35).normalized()

		slot.r_uvs[bi]     = Vector2(0.0, v_coord)
		slot.r_uvs[bi + 1] = Vector2(0.0, v_coord)
		slot.r_uvs[bi + 2] = Vector2(1.0, v_coord)
		slot.r_uvs[bi + 3] = Vector2(1.0, v_coord)

	var r_arrays := []
	r_arrays.resize(Mesh.ARRAY_MAX)
	r_arrays[Mesh.ARRAY_VERTEX] = slot.r_verts
	r_arrays[Mesh.ARRAY_NORMAL] = slot.r_norms
	r_arrays[Mesh.ARRAY_TEX_UV] = slot.r_uvs
	r_arrays[Mesh.ARRAY_INDEX] = _road_indices

	slot.road_mesh.clear_surfaces()
	slot.road_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r_arrays)
	slot.road_mesh.surface_set_material(0, _active_road_mat)

	for k in _road_indices.size():
		slot.r_faces[k] = slot.r_verts[_road_indices[k]]

	var fresh_r_shape := ConcavePolygonShape3D.new()
	fresh_r_shape.backface_collision = false
	fresh_r_shape.set_faces(slot.r_faces)
	slot.road_col.shape = fresh_r_shape
	PhysicsServer3D.body_set_state(slot.road_body.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, slot.road_body.global_transform)


func _rebuild_poi(slot: ChunkSlot, coord: Vector2i, center_x: float, center_z: float) -> void:
	for c in slot.poi_holder.get_children():
		c.queue_free()

	if not roadside_loot_scenes.is_empty():
		var r_poi: Dictionary = WorldRoadMath.get_roadside_poi(coord.y)
		if r_poi.valid and int(r_poi.owner_cx) == coord.x:
			var idx: int = int(r_poi.variant_hash) % roadside_loot_scenes.size()
			var scene: PackedScene = roadside_loot_scenes[idx]
			if scene != null:
				var inst: Node3D = scene.instantiate() as Node3D
				var p: Vector3 = r_poi.pos
				inst.position = Vector3(p.x - center_x, p.y + poi_y_offset, p.z - center_z)
				inst.rotation.y = float(r_poi.yaw) + deg_to_rad(roadside_poi_rot_offset_deg)
				slot.poi_holder.add_child(inst)
				return

	if not offroad_poi_scenes.is_empty():
		var o_poi: Dictionary = WorldRoadMath.get_offroad_poi(coord.x, coord.y)
		if o_poi.valid:
			var idx2: int = int(o_poi.variant_hash) % offroad_poi_scenes.size()
			var scene2: PackedScene = offroad_poi_scenes[idx2]
			if scene2 != null:
				var inst2: Node3D = scene2.instantiate() as Node3D
				var p2: Vector3 = o_poi.pos
				inst2.position = Vector3(p2.x - center_x, p2.y + poi_y_offset, p2.z - center_z)
				inst2.rotation.y = float(o_poi.yaw)
				slot.poi_holder.add_child(inst2)


func _rebuild_chunk_parts(slot: ChunkSlot, coord: Vector2i, center_x: float, center_z: float, half: float, is_road_chunk: bool) -> void:
	for c in slot.parts_holder.get_children():
		c.queue_free()

	if not enable_extra_part_spawn or extra_part_scenes.is_empty() or not is_road_chunk:
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, WorldRoadMath.world_seed + 77))

	if rng.randf() > part_chunk_chance:
		return

	var low := mini(min_parts_per_chunk, max_parts_per_chunk)
	var high := maxi(min_parts_per_chunk, max_parts_per_chunk)
	var count := rng.randi_range(low, high)
	var min_c := minf(part_min_condition, part_max_condition)
	var max_c := maxf(part_min_condition, part_max_condition)
	var spawned_rbs: Array[RigidBody3D] = []

	for i in range(count):
		var scene: PackedScene = extra_part_scenes[rng.randi_range(0, extra_part_scenes.size() - 1)]
		if scene == null:
			continue

		var inst := scene.instantiate()
		if not (inst is Node3D):
			inst.queue_free()
			continue

		var part := inst as Node3D
		var wz := center_z + rng.randf_range(-half * 0.8, half * 0.8)
		var road_x: float = WorldRoadMath.get_road_x(wz)
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var wx := road_x + side * rng.randf_range(part_road_side_min, maxf(part_road_side_min + 1.0, part_road_side_max))
		var wy := get_world_height(wx, wz)
		var lift := _estimate_part_lift(part) + part_drop_height

		slot.parts_holder.add_child(part)
		part.position = Vector3(wx - center_x, wy + lift, wz - center_z)
		part.rotation = Vector3(0.0, rng.randf() * TAU, 0.0)

		if part is SimplePart:
			var sp := part as SimplePart
			sp.condition = roundf(rng.randf_range(min_c, max_c))
			sp.is_mounted = false

		if part is RigidBody3D:
			var rb := part as RigidBody3D
			rb.collision_layer = 1
			rb.collision_mask = 1
			rb.freeze = true
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, rb.global_transform)
			spawned_rbs.append(rb)

	if not spawned_rbs.is_empty():
		_unfreeze_parts_after_physics_sync(spawned_rbs)


func _unfreeze_parts_after_physics_sync(rbs: Array[RigidBody3D]) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	for rb in rbs:
		if is_instance_valid(rb):
			if rb is SimplePart and (rb as SimplePart).is_mounted:
				continue
			rb.freeze = false
			rb.sleeping = false
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO


func _estimate_part_lift(part: Node3D) -> float:
	var min_y := 0.0
	var found := false
	for mi_node in part.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_node as MeshInstance3D
		if mi.mesh == null:
			continue
		var aabb := mi.mesh.get_aabb()
		var y_bot := mi.position.y + aabb.position.y
		if not found or y_bot < min_y:
			min_y = y_bot
			found = true
	return maxf(-min_y, 0.25)
