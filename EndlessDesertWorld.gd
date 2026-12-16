extends Node3D
class_name EndlessDesertWorld

@export_group("Performance & Recycled Chunk Streaming (CSGBox3D Inbuilt Collision)")
@export var world_seed: int = 2026
@export var chunk_size: float = 128.0
@export var slab_thickness: float = 2.0
@export_range(1, 2, 1) var view_radius_chunks: int = 1
@export_range(0.45, 1.0, 0.05) var mobile_render_scale: float = 0.60
@export var enable_chunk_collision: bool = true
@export var enable_death_road_posts: bool = false
@export var enable_distant_mountain_ring: bool = false

@export_group("Tree Meshes & Rotation Settings")
@export var tree_meshes: Array[Mesh] = []
@export_range(0, 24, 1) var trees_per_chunk: int = 0
@export var tree_base_rotation_deg: Vector3 = Vector3.ZERO
@export var tree_random_y_rotation: bool = true
@export_range(0.0, 20.0, 0.5) var tree_max_tilt_deg: float = 4.0
@export var tree_scale_range: Vector2 = Vector2(0.85, 1.35)
@export var tree_y_offset: float = -0.15
@export var enable_tree_collision: bool = false

@export_group("Grass & Rock Meshes")
@export var grass_meshes: Array[Mesh] = []
@export_range(0, 160, 10) var grass_per_chunk: int = 0
@export var grass_base_rotation_deg: Vector3 = Vector3.ZERO
@export var grass_scale_range: Vector2 = Vector2(0.75, 1.30)
@export var grass_cull_distance: float = 68.0

@export var rock_meshes: Array[Mesh] = []
@export_range(0, 24, 1) var rocks_per_chunk: int = 0
@export var rock_base_rotation_deg: Vector3 = Vector3.ZERO
@export var rock_scale_range: Vector2 = Vector2(0.75, 2.25)
@export var prop_road_clearance: float = 3.2

@export_group("Desert & Highway Colors (DBH Style Base)")
@export var sand_gold_color: Color = Color(0.84, 0.66, 0.42)
@export var road_asphalt_color: Color = Color(0.19, 0.19, 0.21)
@export var road_line_yellow: Color = Color(0.95, 0.74, 0.20)
@export var road_edge_white: Color = Color(0.86, 0.85, 0.82)

@export_group("External Sky3D Integration")
@export var use_external_sky3d: bool = true
@export var external_sky_node_path: NodePath = NodePath("")
@export_range(0.0, 24.0, 0.5) var night_start_hour: float = 19.0
@export_range(0.0, 24.0, 0.5) var night_end_hour: float = 6.0
@export var enable_sun_shadows: bool = false

var is_night: bool = false

# Recycle pool: CSGBox3D chunks are reused instead of queue_free() / trimesh rebuild
var _loaded_chunks: Dictionary = {}
var _chunk_has_physics: Dictionary = {}
var _chunk_pool: Array[Node3D] = []
var _pending_chunk_coords: Array[Vector2i] = []
@export_range(8, 48, 4) var max_chunk_pool_size: int = 24
@export_range(1, 3, 1) var chunks_built_per_frame: int = 1
var _last_center_chunk: Vector2i = Vector2i(999999, 999999)

var _terrain_shader_mat: ShaderMaterial = null
var _road_shader_mat: ShaderMaterial = null
var _mountain_ring: MeshInstance3D = null
var _post_mesh: BoxMesh = null
var _target_tracker: Node3D = null
var _external_sky_node: Node = null
var _sky_searched: bool = false
var _sun_light_cache: DirectionalLight3D = null
var _night_check_timer: float = 0.0
var _wrm_cache: Node = null


func _ready() -> void:
	if OS.has_feature("mobile") or OS.has_feature("android"):
		if get_viewport() != null:
			get_viewport().scaling_3d_scale = mobile_render_scale

	_wrm_cache = get_node_or_null("/root/WorldRoadMath")
	if _wrm_cache != null and _wrm_cache.has_method("set_seed"):
		_wrm_cache.call("set_seed", world_seed)

	_build_fast_desert_materials()
	_build_death_road_post_mesh()
	if enable_distant_mountain_ring:
		_build_distant_mountain_ring()
	_update_day_night_cycle(0.0)

	var start_pos := _get_focus_world_pos()
	var cx := int(floor(start_pos.x / chunk_size))
	var cz := int(floor(start_pos.z / chunk_size))
	_last_center_chunk = Vector2i(cx, cz)
	for dz in range(-view_radius_chunks, view_radius_chunks + 1):
		for dx in range(-view_radius_chunks, view_radius_chunks + 1):
			_pending_chunk_coords.append(Vector2i(cx + dx, cz + dz))
	_pending_chunk_coords.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(_last_center_chunk) < b.distance_squared_to(_last_center_chunk)
	)


func _process(delta: float) -> void:
	_night_check_timer -= delta
	if _night_check_timer <= 0.0:
		_night_check_timer = 1.0
		_update_day_night_cycle(delta)

	_update_chunk_streaming()
	if is_instance_valid(_mountain_ring):
		var fp := _get_focus_world_pos()
		_mountain_ring.global_position = Vector3(fp.x, fp.y * 0.35 - 12.0, fp.z)


func _get_focus_world_pos() -> Vector3:
	if is_instance_valid(_target_tracker):
		return _target_tracker.global_position
	if get_tree() != null:
		var p := get_tree().get_first_node_in_group("P")
		if p is Node3D:
			_target_tracker = p as Node3D
			return _target_tracker.global_position
		var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
		if is_instance_valid(cam):
			return cam.global_position
	return Vector3.ZERO


func _build_death_road_post_mesh() -> void:
	_post_mesh = BoxMesh.new()
	_post_mesh.size = Vector3(0.22, 0.78, 0.22)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.68, 0.16)
	mat.roughness = 0.65
	_post_mesh.material = mat


func _build_distant_mountain_ring() -> void:
	var segs := 64
	var radius := 900.0
	var base_y := -95.0

	var pos := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()

	for i in range(segs + 1):
		var ang := (float(i) / float(segs)) * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		var vx := ca * radius
		var vz := sa * radius

		var broad := sin(ang * 3.0 + 0.7) * 28.0 + cos(ang * 7.0 - 0.4) * 16.0
		var jagged := absf(sin(ang * 17.0 + 1.3)) * 19.0 + cos(ang * 23.0) * 8.0
		var peak_h := maxf(28.0, 72.0 + broad + jagged)

		var n_in := Vector3(-ca, 0.35, -sa).normalized()
		pos.append(Vector3(vx, base_y, vz)); norms.append(n_in); cols.append(Color(0.36, 0.22, 0.16))
		pos.append(Vector3(vx * 0.96, peak_h * 0.48, vz * 0.96)); norms.append(n_in); cols.append(Color(0.62, 0.38, 0.24))
		pos.append(Vector3(vx * 0.92, peak_h, vz * 0.92)); norms.append(n_in); cols.append(Color(0.84, 0.60, 0.38))

	for i in range(segs):
		var b0 := i * 3; var m0 := b0 + 1; var t0 := b0 + 2
		var b1 := (i + 1) * 3; var m1 := b1 + 1; var t1 := b1 + 2
		idx.append(b0); idx.append(b1); idx.append(m0)
		idx.append(b1); idx.append(m1); idx.append(m0)
		idx.append(m0); idx.append(m1); idx.append(t0)
		idx.append(m1); idx.append(t1); idx.append(t0)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx

	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	_mountain_ring = MeshInstance3D.new()
	_mountain_ring.name = "DistantCanyonSkyline"
	_mountain_ring.mesh = m
	_mountain_ring.material_override = mat
	_mountain_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mountain_ring)


# ==========================================
# 1. RECYCLED CSGBOX3D CHUNK STREAMING (INBUILT COLLISION, ZERO TRIMESH SPIKE)
# ==========================================
func _set_chunk_physics_enabled(chunk_root: Node3D, enabled: bool) -> void:
	var csg_floor := chunk_root.get_node_or_null("TerrainCSGBox") as CSGBox3D
	if csg_floor != null:
		csg_floor.use_collision = enabled
		csg_floor.collision_layer = 1 if enabled else 0
		csg_floor.collision_mask = 1 if enabled else 0
	for child in chunk_root.get_children():
		if child is StaticBody3D and String(child.name).begins_with("TreeCollision_"):
			child.collision_layer = 1 if enabled else 0
			child.collision_mask = 1 if enabled else 0


func _recycle_chunk(coord: Vector2i) -> void:
	if not _loaded_chunks.has(coord):
		return
	var chunk_root: Node3D = _loaded_chunks[coord]
	_loaded_chunks.erase(coord)
	_chunk_has_physics.erase(coord)
	if not is_instance_valid(chunk_root):
		return

	chunk_root.visible = false
	_set_chunk_physics_enabled(chunk_root, false)
	for child in chunk_root.get_children():
		if child is MultiMeshInstance3D and child.multimesh != null:
			child.multimesh.instance_count = 0
			child.visible = false
	if _chunk_pool.size() < max_chunk_pool_size:
		_chunk_pool.append(chunk_root)
	else:
		chunk_root.queue_free()


func _update_chunk_streaming() -> void:
	var focus := _get_focus_world_pos()
	var center_c := Vector2i(int(floor(focus.x / chunk_size)), int(floor(focus.z / chunk_size)))

	if center_c != _last_center_chunk:
		_last_center_chunk = center_c
		_pending_chunk_coords.clear()

		var needed: Dictionary = {}
		var candidates: Array[Vector2i] = []
		for dz in range(-view_radius_chunks, view_radius_chunks + 1):
			for dx in range(-view_radius_chunks, view_radius_chunks + 1):
				var cc := Vector2i(center_c.x + dx, center_c.y + dz)
				needed[cc] = true
				var want_phys := enable_chunk_collision and (absi(dx) <= 1 and absi(dz) <= 1)
				if not _loaded_chunks.has(cc):
					candidates.append(cc)
				else:
					var existing_root := _loaded_chunks[cc] as Node3D
					var had_phys := bool(_chunk_has_physics.get(cc, false))
					if want_phys != had_phys and is_instance_valid(existing_root):
						_set_chunk_physics_enabled(existing_root, want_phys)
						_chunk_has_physics[cc] = want_phys

		candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return a.distance_squared_to(center_c) < b.distance_squared_to(center_c)
		)
		_pending_chunk_coords = candidates

		var to_recycle: Array[Vector2i] = []
		for existing_c in _loaded_chunks.keys():
			if not needed.has(existing_c):
				to_recycle.append(existing_c)
		for rem_c in to_recycle:
			_recycle_chunk(rem_c)

	var built_now := 0
	while not _pending_chunk_coords.is_empty() and built_now < chunks_built_per_frame:
		var next_c: Vector2i = _pending_chunk_coords.pop_front()
		if not _loaded_chunks.has(next_c):
			var is_near := enable_chunk_collision and (absi(next_c.x - center_c.x) <= 1 and absi(next_c.y - center_c.y) <= 1)
			_spawn_or_recycle_chunk(next_c, is_near)
			built_now += 1


func _spawn_or_recycle_chunk(coord: Vector2i, with_physics: bool) -> void:
	var chunk_root: Node3D
	var csg_floor: CSGBox3D
	var road_mi: MeshInstance3D

	if not _chunk_pool.is_empty():
		chunk_root = _chunk_pool.pop_back()
		chunk_root.visible = true
		csg_floor = chunk_root.get_node_or_null("TerrainCSGBox") as CSGBox3D
		road_mi = chunk_root.get_node_or_null("HighwayStrip") as MeshInstance3D
	else:
		chunk_root = Node3D.new()
		add_child(chunk_root)

		csg_floor = CSGBox3D.new()
		csg_floor.name = "TerrainCSGBox"
		csg_floor.add_to_group("terrain")
		csg_floor.add_to_group("road")
		csg_floor.material = _terrain_shader_mat
		csg_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		csg_floor.size = Vector3(chunk_size, slab_thickness, chunk_size)
		csg_floor.position = Vector3(chunk_size * 0.5, -slab_thickness * 0.5, chunk_size * 0.5)
		chunk_root.add_child(csg_floor)

		road_mi = MeshInstance3D.new()
		road_mi.name = "HighwayStrip"
		road_mi.material_override = _road_shader_mat
		road_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chunk_root.add_child(road_mi)

	chunk_root.name = "DesertChunk_%d_%d" % [coord.x, coord.y]
	var origin_x := float(coord.x) * chunk_size
	var origin_z := float(coord.y) * chunk_size
	chunk_root.position = Vector3(origin_x, 0.0, origin_z)
	_loaded_chunks[coord] = chunk_root
	_chunk_has_physics[coord] = with_physics

	var wrm := _wrm_cache
	if not is_instance_valid(wrm):
		wrm = get_node_or_null("/root/WorldRoadMath")
		_wrm_cache = wrm
	var road_hw := float(wrm.get("road_half_width")) if (wrm != null and "road_half_width" in wrm) else 7.4
	var floor_y := _sample_height(wrm, origin_x + chunk_size * 0.5, origin_z + chunk_size * 0.5)

	# CSGBox3D inbuilt collision (no trimesh BVH spike on Android!)
	if csg_floor != null:
		csg_floor.size = Vector3(chunk_size, slab_thickness, chunk_size)
		csg_floor.position = Vector3(chunk_size * 0.5, floor_y - slab_thickness * 0.5, chunk_size * 0.5)
		csg_floor.use_collision = enable_chunk_collision and with_physics
		csg_floor.collision_layer = 1 if (enable_chunk_collision and with_physics) else 0
		csg_floor.collision_mask = 1 if (enable_chunk_collision and with_physics) else 0

	# Lightweight flat road quad only on chunks intersected by highway
	if road_mi != null:
		var mid_z := origin_z + chunk_size * 0.5
		var rx := _sample_road_x(wrm, mid_z)
		var road_touches_chunk := (rx + road_hw >= origin_x) and (rx - road_hw <= origin_x + chunk_size)
		road_mi.visible = road_touches_chunk
		if road_touches_chunk:
			var qm := road_mi.mesh as QuadMesh
			if qm == null:
				qm = QuadMesh.new()
				road_mi.mesh = qm
			qm.size = Vector2(road_hw * 2.0, chunk_size)
			road_mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			road_mi.position = Vector3(rx - origin_x, floor_y + 0.03, chunk_size * 0.5)

	_populate_foliage_and_props(chunk_root, coord, origin_x, origin_z, wrm, road_hw, with_physics)


func _populate_foliage_and_props(chunk_root: Node3D, coord: Vector2i, origin_x: float, origin_z: float, wrm: Node, road_hw: float, with_physics: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, world_seed))
	var safe_dist := road_hw + prop_road_clearance

	if enable_death_road_posts and _post_mesh != null:
		var post_tfs: Array = []
		var lz_cur := 3.0
		while lz_cur < chunk_size - 2.0:
			var wz := origin_z + lz_cur
			var death_f := 1.0
			if wrm != null and wrm.has_method("get_death_road_factor"):
				death_f = float(wrm.call("get_death_road_factor", wz))
			if death_f > 0.25:
				var rx := _sample_road_x(wrm, wz)
				var ry := _sample_road_y(wrm, wz)
				var cliff_dir := 1.0
				if wrm != null and wrm.has_method("get_cliff_side"):
					cliff_dir = -1.0 if float(wrm.call("get_cliff_side", wz)) >= 0.0 else 1.0
				var post_wx := rx + cliff_dir * (road_hw + 0.35)
				if post_wx >= origin_x and post_wx <= origin_x + chunk_size:
					var py := _sample_height(wrm, post_wx, wz)
					if py <= ry + 0.4:
						post_tfs.append(Transform3D(Basis.IDENTITY, Vector3(post_wx - origin_x, py + 0.36, lz_cur)))
			lz_cur += 10.0
		_create_multimesh_batch(chunk_root, "DeathRoadPosts", _post_mesh, post_tfs, false, 120.0)

	var tree_collision_index := 0
	for old_child in chunk_root.get_children():
		if old_child is StaticBody3D and String(old_child.name).begins_with("TreeCollision_"):
			old_child.collision_layer = 0
			old_child.collision_mask = 0
	if not tree_meshes.is_empty() and trees_per_chunk > 0:
		var valid_trees: Array[Mesh] = []
		for tm in tree_meshes:
			if tm != null: valid_trees.append(tm)
		if not valid_trees.is_empty():
			var buckets: Array[Array] = []
			for _i in range(valid_trees.size()): buckets.append([])
			var base_tree_basis := Basis.from_euler(Vector3(
				deg_to_rad(tree_base_rotation_deg.x),
				deg_to_rad(tree_base_rotation_deg.y),
				deg_to_rad(tree_base_rotation_deg.z)
			))

			for _t in range(trees_per_chunk):
				var lx := rng.randf_range(1.5, chunk_size - 1.5)
				var lz := rng.randf_range(1.5, chunk_size - 1.5)
				var wx := origin_x + lx
				var wz := origin_z + lz
				if absf(wx - _sample_road_x(wrm, wz)) < safe_dist:
					continue
				var wy := _sample_height(wrm, wx, wz)
				var sc := rng.randf_range(tree_scale_range.x, tree_scale_range.y)
				var yaw := rng.randf_range(0.0, TAU) if tree_random_y_rotation else 0.0
				var max_t := deg_to_rad(tree_max_tilt_deg)
				var world_rot := Basis.from_euler(Vector3(rng.randf_range(-max_t, max_t), yaw, rng.randf_range(-max_t, max_t)))
				var final_basis := (world_rot * base_tree_basis).scaled(Vector3.ONE * sc)
				buckets[rng.randi() % valid_trees.size()].append(Transform3D(final_basis, Vector3(lx, wy + tree_y_offset, lz)))

				if enable_tree_collision and with_physics:
					var body_name := "TreeCollision_%d" % tree_collision_index
					var t_body := chunk_root.get_node_or_null(body_name) as StaticBody3D
					if t_body == null:
						t_body = StaticBody3D.new()
						t_body.name = body_name
						var t_col := CollisionShape3D.new()
						t_col.name = "Shape"
						t_body.add_child(t_col)
						chunk_root.add_child(t_body)
					var t_col_node := t_body.get_node("Shape") as CollisionShape3D
					var cyl := t_col_node.shape as CylinderShape3D
					if cyl == null:
						cyl = CylinderShape3D.new()
						t_col_node.shape = cyl
					cyl.radius = 0.30 * sc
					cyl.height = 3.0 * sc
					t_body.position = Vector3(lx, wy + 1.5 * sc, lz)
					t_body.collision_layer = 1
					t_body.collision_mask = 1
					tree_collision_index += 1

			for bi in range(valid_trees.size()):
				_create_multimesh_batch(chunk_root, "TreeBatch_%d" % bi, valid_trees[bi], buckets[bi], enable_sun_shadows, 0.0)

	if not grass_meshes.is_empty() and grass_per_chunk > 0:
		var valid_grass: Array[Mesh] = []
		for gm in grass_meshes:
			if gm != null: valid_grass.append(gm)
		if not valid_grass.is_empty():
			var g_buckets: Array[Array] = []
			for _i in range(valid_grass.size()): g_buckets.append([])
			var base_grass_basis := Basis.from_euler(Vector3(
				deg_to_rad(grass_base_rotation_deg.x),
				deg_to_rad(grass_base_rotation_deg.y),
				deg_to_rad(grass_base_rotation_deg.z)
			))

			for _g in range(grass_per_chunk):
				var lx := rng.randf_range(0.5, chunk_size - 0.5)
				var lz := rng.randf_range(0.5, chunk_size - 0.5)
				var wx := origin_x + lx
				var wz := origin_z + lz
				if absf(wx - _sample_road_x(wrm, wz)) < (road_hw + 0.55):
					continue
				var wy := _sample_height(wrm, wx, wz)
				var sc := rng.randf_range(grass_scale_range.x, grass_scale_range.y)
				var b := (Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)) * base_grass_basis).scaled(Vector3.ONE * sc)
				g_buckets[rng.randi() % valid_grass.size()].append(Transform3D(b, Vector3(lx, wy - 0.04, lz)))

			for bi in range(valid_grass.size()):
				_create_multimesh_batch(chunk_root, "GrassBatch_%d" % bi, valid_grass[bi], g_buckets[bi], false, grass_cull_distance)

	if not rock_meshes.is_empty() and rocks_per_chunk > 0:
		var valid_rocks: Array[Mesh] = []
		for rm in rock_meshes:
			if rm != null: valid_rocks.append(rm)
		if not valid_rocks.is_empty():
			var r_buckets: Array[Array] = []
			for _i in range(valid_rocks.size()): r_buckets.append([])
			var base_rock_basis := Basis.from_euler(Vector3(
				deg_to_rad(rock_base_rotation_deg.x),
				deg_to_rad(rock_base_rotation_deg.y),
				deg_to_rad(rock_base_rotation_deg.z)
			))

			for _r in range(rocks_per_chunk):
				var lx := rng.randf_range(1.5, chunk_size - 1.5)
				var lz := rng.randf_range(1.5, chunk_size - 1.5)
				var wx := origin_x + lx
				var wz := origin_z + lz
				if absf(wx - _sample_road_x(wrm, wz)) < safe_dist:
					continue
				var wy := _sample_height(wrm, wx, wz)
				var sc := rng.randf_range(rock_scale_range.x, rock_scale_range.y)
				var b := (Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))) * base_rock_basis).scaled(Vector3.ONE * sc)
				r_buckets[rng.randi() % valid_rocks.size()].append(Transform3D(b, Vector3(lx, wy - 0.14 * sc, lz)))

			for bi in range(valid_rocks.size()):
				_create_multimesh_batch(chunk_root, "RockBatch_%d" % bi, valid_rocks[bi], r_buckets[bi], false, 130.0)


func _create_multimesh_batch(parent: Node3D, node_name: String, mesh_res: Mesh, transforms: Array, cast_sh: bool, cull_dist: float) -> void:
	var mmi := parent.get_node_or_null(node_name) as MultiMeshInstance3D
	if transforms.is_empty():
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
		return

	if mmi == null:
		mmi = MultiMeshInstance3D.new()
		mmi.name = node_name
		parent.add_child(mmi)
	var mm := mmi.multimesh
	if mm == null:
		mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh_res
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.visible = true
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cull_dist > 0.0:
		mmi.visibility_range_end = cull_dist
		mmi.visibility_range_end_margin = 12.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


func _sample_road_x(wrm: Node, wz: float) -> float:
	if wrm != null and wrm.has_method("get_road_x"):
		return float(wrm.call("get_road_x", wz))
	return sin(wz * 0.0040) * 115.0


func _sample_road_y(wrm: Node, wz: float) -> float:
	if wrm != null and wrm.has_method("get_road_y"):
		return float(wrm.call("get_road_y", wz))
	return sin(wz * 0.0022) * 16.0


func _sample_height(wrm: Node, wx: float, wz: float) -> float:
	if wrm != null and wrm.has_method("get_terrain_height"):
		return float(wrm.call("get_terrain_height", wx, wz))
	return _sample_road_y(null, wz)


# ==========================================
# 2. ULTRA-FAST MOBILE DESERT & HIGHWAY SHADERS (LOW-END MALI-G52 SAFE)
# ==========================================
func _build_fast_desert_materials() -> void:
	var sand_sh := Shader.new()
	sand_sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_disabled;

uniform vec3 sand_gold : source_color = vec3(0.84, 0.66, 0.42);
uniform vec3 sand_terra : source_color = vec3(0.69, 0.42, 0.25);
uniform vec3 sand_pale : source_color = vec3(0.90, 0.78, 0.58);

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	float macro_wave = sin(wp.x * 0.025 + wp.y * 0.018) * 0.5 + 0.5;
	float ripple = sin(wp.x * 0.9 + wp.y * 0.45 + macro_wave * 2.5) * 0.5 + 0.5;
	float grain = hash21(floor(wp * 2.0));

	vec3 col = mix(sand_gold, sand_terra, macro_wave * 0.55);
	col = mix(col, sand_pale, ripple * 0.22);
	col *= (0.93 + (grain - 0.5) * 0.07);

	ALBEDO = col;
	ROUGHNESS = 0.95;
}
"""
	_terrain_shader_mat = ShaderMaterial.new()
	_terrain_shader_mat.shader = sand_sh
	_terrain_shader_mat.set_shader_parameter("sand_gold", sand_gold_color)

	var road_sh := Shader.new()
	road_sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_disabled;

uniform vec3 asphalt_col : source_color = vec3(0.19, 0.19, 0.21);
uniform vec3 lane_yellow : source_color = vec3(0.95, 0.74, 0.20);
uniform vec3 edge_white : source_color = vec3(0.86, 0.85, 0.82);

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float u = UV.x;
	vec3 col = asphalt_col;

	// Subtle tire tracks
	float rut = smoothstep(0.10, 0.0, abs(u - 0.32)) + smoothstep(0.10, 0.0, abs(u - 0.68));
	col *= (1.0 - rut * 0.14);

	// Dashed yellow center line
	float dash = step(0.45, fract(v_world_pos.z * 0.13));
	float center_line = smoothstep(0.018, 0.008, abs(u - 0.5)) * dash;
	col = mix(col, lane_yellow, center_line * 0.90);

	// White edge lines
	float edge = max(smoothstep(0.015, 0.007, abs(u - 0.06)), smoothstep(0.015, 0.007, abs(u - 0.94)));
	col = mix(col, edge_white, edge * 0.75);

	ALBEDO = col;
	ROUGHNESS = 0.92;
}
"""
	_road_shader_mat = ShaderMaterial.new()
	_road_shader_mat.shader = road_sh
	_road_shader_mat.set_shader_parameter("asphalt_col", road_asphalt_color)
	_road_shader_mat.set_shader_parameter("lane_yellow", road_line_yellow)
	_road_shader_mat.set_shader_parameter("edge_white", road_edge_white)


# ==========================================
# 3. EXTERNAL SKY3D NIGHT SYNC (CACHED, ZERO PER-FRAME SCAN)
# ==========================================
func _find_external_sky_node() -> Node:
	if external_sky_node_path != NodePath(""):
		var n := get_node_or_null(external_sky_node_path)
		if is_instance_valid(n):
			return n
	if _sky_searched:
		return null
	_sky_searched = true
	var root := get_tree().current_scene if get_tree() != null else null
	if root == null:
		return null
	var queue: Array[Node] = [root]
	var head := 0
	while head < queue.size():
		var n := queue[head]
		head += 1
		if n.has_method("is_night") or "Sky3D" in n.name or "sky3d" in n.name.to_lower() or "current_time" in n or "time_of_day" in n:
			return n
		if n is DirectionalLight3D and _sun_light_cache == null:
			_sun_light_cache = n as DirectionalLight3D
		for ch in n.get_children():
			queue.append(ch)
	return null


func _update_day_night_cycle(_delta: float) -> void:
	if not is_instance_valid(_external_sky_node):
		_external_sky_node = _find_external_sky_node()

	if is_instance_valid(_external_sky_node):
		if _external_sky_node.has_method("is_night"):
			is_night = bool(_external_sky_node.call("is_night"))
			return
		var tod := -1.0
		if "current_time" in _external_sky_node:
			tod = float(_external_sky_node.get("current_time"))
		elif "time_of_day" in _external_sky_node:
			tod = float(_external_sky_node.get("time_of_day"))
		if tod >= 0.0:
			is_night = (tod >= night_start_hour or tod < night_end_hour) if night_start_hour > night_end_hour else (tod >= night_start_hour and tod < night_end_hour)
			return

	if is_instance_valid(_sun_light_cache):
		is_night = _sun_light_cache.light_energy < 0.35
