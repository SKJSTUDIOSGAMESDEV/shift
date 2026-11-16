extends Node3D
class_name LiveWorldGenerator

@export_group("Chunk Resolution (Low-End Mobile)")
@export var cell_size: float = 10.0               # 10m grid cell (bada open world + low-poly trimesh)
@export var grid_cells: int = 14                  # 14 * 10 = 140m x 140m open-world chunk (~392 tris)
@export var road_segments: int = 30               # Smooth curved highway (~180 tris)

@export_group("Open-World Streaming (2D Pool)")
@export var spawn_direction: int = 1              # 1 = +Z forward, -1 = -Z forward
@export var side_radius: int = 1                  # 1 = 3 chunks wide (420m open desert)
@export var chunks_ahead: int = 2                 # Aage 2 chunks (280m - 350m view)
@export var chunks_behind: int = 1                # Peeche 1 chunk + buffer (instant delete band)
@export var update_interval: float = 0.2

@export_group("Loot & POI Scenes (Petrol Pump, Houses)")
@export var roadside_loot_scenes: Array[PackedScene] = []   # Petrol pump, motel, garage (road ke kinare)
@export var offroad_poi_scenes: Array[PackedScene] = []     # Abandoned house, junkyard, ruins (desert mein)
@export var roadside_loot_interval: int = 4                 # Har 4 chunk (~560m) par 1 roadside POI
@export_range(0.0, 1.0) var offroad_poi_chance: float = 0.22
@export var poi_road_side_offset: float = 22.0              # Road center se Petrol Pump ki doori
@export var poi_flat_radius: float = 18.0                   # Building ke neeche flat ground radius
@export var roadside_poi_rot_offset_deg: float = 0.0        # Gate ulta ho to 90, 180 ya -90 karein
@export var poi_y_offset: float = 0.0

@export_group("Materials & Road Style")
@export var terrain_material: Material
@export var road_material: Material
@export var terrain_uv_scale: float = 0.07
@export var road_uv_v_scale: float = 0.12
@export var road_y_offset: float = 0.22                     # Hills & curves par Z-fighting rokne ke liye
@export var road_skirt_width: float = 1.8
@export var road_skirt_drop: float = 0.45

@export_group("Physics Layer (Trimesh)")
@export_flags_3d_physics var terrain_collision_layer: int = 1
@export_flags_3d_physics var road_collision_layer: int = 1  # Road ko alag layer deni ho to yahan set karein

class ChunkSlot:
	var root: Node3D
	var terrain_inst: MeshInstance3D
	var terrain_mesh: ArrayMesh
	var road_inst: MeshInstance3D
	var road_mesh: ArrayMesh

	var terrain_body: StaticBody3D
	var terrain_col: CollisionShape3D
	var terrain_trimesh: ConcavePolygonShape3D

	var road_body: StaticBody3D
	var road_col: CollisionShape3D
	var road_trimesh: ConcavePolygonShape3D

	var poi_holder: Node3D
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
var _active_by_coord: Dictionary = {}             # { Vector2i : ChunkSlot }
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

func _ready() -> void:
	_dir_sign = 1 if spawn_direction >= 0 else -1
	_verts_per_side = grid_cells + 1
	_chunk_size = float(grid_cells) * cell_size

	WorldRoadMath.configure_world(
		_chunk_size,
		roadside_loot_interval,
		poi_road_side_offset,
		poi_flat_radius,
		offroad_poi_chance
	)

	_collect_spawner_templates()
	_setup_materials()
	_build_shared_indices()
	_init_chunk_pool()
	_find_target()
	_update_chunks(true)

func _process(delta: float) -> void:
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = update_interval

	if not is_instance_valid(_target_node):
		_find_target()
		if not is_instance_valid(_target_node):
			return

	_update_chunks(false)

func _find_target() -> void:
	_target_node = get_tree().get_first_node_in_group("P") as Node3D
	if not is_instance_valid(_target_node):
		_target_node = get_tree().get_first_node_in_group("vehicle") as Node3D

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
	var pool_size: int = (width_count * depth_count) + depth_count + 2

	var t_vert_count: int = _verts_per_side * _verts_per_side
	var r_vert_count: int = (road_segments + 1) * 4
	var t_face_count: int = _terrain_indices.size()
	var r_face_count: int = _road_indices.size()

	for i in pool_size:
		var slot := ChunkSlot.new()
		slot.root = Node3D.new()
		slot.root.name = "OpenWorldChunk_%d" % i
		add_child(slot.root)

		# 1. Terrain Mesh
		slot.terrain_mesh = ArrayMesh.new()
		slot.terrain_inst = MeshInstance3D.new()
		slot.terrain_inst.name = "DesertTerrain"
		slot.terrain_inst.mesh = slot.terrain_mesh
		slot.terrain_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.root.add_child(slot.terrain_inst)

		# 2. Curved Road Mesh
		slot.road_mesh = ArrayMesh.new()
		slot.road_inst = MeshInstance3D.new()
		slot.road_inst.name = "CurvedHighway"
		slot.road_inst.mesh = slot.road_mesh
		slot.road_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.road_inst.extra_cull_margin = _chunk_size * 2.5
		slot.road_inst.visible = false
		slot.root.add_child(slot.road_inst)

		# 3. Pooled Terrain Trimesh Physics (Exact visual match, scale 1,1,1)
		slot.terrain_body = StaticBody3D.new()
		slot.terrain_body.name = "TerrainTrimeshPhysics"
		slot.terrain_body.collision_layer = terrain_collision_layer
		slot.root.add_child(slot.terrain_body)

		slot.terrain_trimesh = ConcavePolygonShape3D.new()
		slot.terrain_col = CollisionShape3D.new()
		slot.terrain_col.shape = slot.terrain_trimesh
		slot.terrain_body.add_child(slot.terrain_col)

		# 4. Pooled Road Trimesh Physics (Tyres exact asphalt par chalenge)
		slot.road_body = StaticBody3D.new()
		slot.road_body.name = "RoadTrimeshPhysics"
		slot.road_body.add_to_group("road")
		slot.road_body.collision_layer = road_collision_layer
		slot.root.add_child(slot.road_body)

		slot.road_trimesh = ConcavePolygonShape3D.new()
		slot.road_col = CollisionShape3D.new()
		slot.road_col.shape = slot.road_trimesh
		slot.road_col.disabled = true
		slot.road_body.add_child(slot.road_col)

		# 5. POI Holder
		slot.poi_holder = Node3D.new()
		slot.poi_holder.name = "POIHolder"
		slot.root.add_child(slot.poi_holder)

		# 6. Reusable MultiMesh Prop Spawners
		for t_idx in _spawner_templates.size():
			var tpl: chunk_asset_spowner = _spawner_templates[t_idx]
			var clone: chunk_asset_spowner = tpl.duplicate() as chunk_asset_spowner
			clone.name = "%s_%d" % [tpl.name, i]
			clone.position = Vector3.ZERO
			clone.visible = true
			if tpl.multimesh != null:
				clone.multimesh = tpl.multimesh.duplicate() as MultiMesh
			clone.setup_live_instance(_chunk_size, (t_idx + 1) * 1009)
			slot.root.add_child(clone)
			slot.spawners.append(clone)

		# 7. Pre-allocated Buffers (Zero GC spikes)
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

# ==========================================
# 2D OPEN-WORLD SLIDING WINDOW + CURVE TRACKING
# ==========================================
func _update_chunks(build_all_now: bool) -> void:
	var pos: Vector3 = _target_node.global_position if is_instance_valid(_target_node) else Vector3.ZERO
	var cur: Vector2i = WorldRoadMath.world_to_chunk(pos.x, pos.z)

	var min_x: int = cur.x - side_radius
	var max_x: int = cur.x + side_radius
	var min_z: int = cur.y - chunks_behind if _dir_sign > 0 else cur.y - chunks_ahead
	var max_z: int = cur.y + chunks_ahead if _dir_sign > 0 else cur.y + chunks_behind

	var needed_set: Dictionary = {}
	for cx in range(min_x, max_x + 1):
		for cz in range(min_z, max_z + 1):
			needed_set[Vector2i(cx, cz)] = true

	# Sharp curve par aage ki road agar side_radius se bahar mud jaye, to us chunk ko bhi zinda rakho
	for cz in range(min_z, max_z + 1):
		var rcx: int = WorldRoadMath.get_road_chunk_x(cz)
		if absi(rcx - cur.x) <= side_radius + 2:
			needed_set[Vector2i(rcx, cz)] = true

	var missing: Array[Vector2i] = []
	for c: Vector2i in needed_set.keys():
		if not _active_by_coord.has(c):
			missing.append(c)

	if missing.is_empty():
		return

	missing.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(cur) < b.distance_squared_to(cur)
	)

	for needed in missing:
		var slot: ChunkSlot = _acquire_slot(needed_set, cur)
		if slot == null:
			break
		_rebuild_slot(slot, needed)
		if not build_all_now:
			return # Low-end mobile par stutter rokne ke liye 1 tick = max 1 chunk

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

# ==========================================
# REBUILD TERRAIN + ROAD + TRIMESH + POI + PROPS
# ==========================================
func _rebuild_slot(slot: ChunkSlot, coord: Vector2i) -> void:
	if _active_by_coord.get(slot.assigned_coord) == slot:
		_active_by_coord.erase(slot.assigned_coord)

	slot.assigned_coord = coord
	_active_by_coord[coord] = slot

	var center_x: float = float(coord.x) * _chunk_size
	var center_z: float = float(coord.y) * _chunk_size
	var half: float = _chunk_size * 0.5
	slot.root.position = Vector3(center_x, 0.0, center_z)

	# 1. Open-World Terrain Mesh + Pooled Trimesh Collision
	for iz in _verts_per_side:
		var local_z: float = -half + float(iz) * cell_size
		var world_z: float = center_z + local_z
		var row_offset: int = iz * _verts_per_side

		for ix in _verts_per_side:
			var local_x: float = -half + float(ix) * cell_size
			var world_x: float = center_x + local_x
			var h: float = WorldRoadMath.get_terrain_height(world_x, world_z)
			var vi: int = row_offset + ix

			slot.t_verts[vi] = Vector3(local_x, h, local_z)
			slot.t_norms[vi] = WorldRoadMath.get_terrain_normal(world_x, world_z)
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
	slot.terrain_trimesh.set_faces(slot.t_faces)

	# 2. Curved Highway Ribbon + Exact Road Trimesh Collision
	if coord.x == WorldRoadMath.get_road_chunk_x(coord.y):
		_build_road_ribbon(slot, center_x, center_z, half)
		slot.road_inst.visible = true
		slot.road_col.disabled = false
	else:
		slot.road_inst.visible = false
		slot.road_col.disabled = true

	# 3. Petrol Pump / House / Off-Road POI Spawn
	_rebuild_poi(slot, coord, center_x, center_z)

	# 4. Zero-Raycast MultiMesh Props (Cactus, Rocks, Trees)
	for sp in slot.spawners:
		sp.populate_live_chunk(coord.x, coord.y)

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
		var up_n: Vector3 = tangent.cross(right).normalized()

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
	slot.road_trimesh.set_faces(slot.r_faces)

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
