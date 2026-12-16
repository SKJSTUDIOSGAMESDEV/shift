extends Node3D
class_name EndlessDesertWorld

# ==============================================================================
# EndlessDesertWorld.gd (Live DBH Procedural Open-World | Godot 4.8 Android)
# - Smooth curved highway + desert dunes + mesas live in Godot
# - Realistic wind-rippled desert & crisp asphalt shader (ZERO reflection)
# - Auto Golden-Hour Desert Lighting & Horizon Fog
# - Recycles a small pool of chunks (2GB-3GB RAM / Helio G85 friendly)
# - Pooled POIs, MultiMesh props, Food items & Wrecked/Abandoned cars
# ==============================================================================

signal poi_spawned(poi_type: String, poi_node: Node3D, world_pos: Vector3)
signal weather_changed(weather_name: String)
signal day_phase_changed(phase_name: String, hour: float)

@export_group("1. Live World & Performance (Low-End Mobile)")
@export var world_seed: int = 104729
@export var chunk_size: float = 128.0
## 12 = smooth road & dunes with very low CPU/GPU cost on Helio G85
@export_range(8, 20, 2) var chunk_subdivisions: int = 12
## 1 = 3x3 chunks around player (best for 2GB-3GB RAM)
@export_range(1, 2, 1) var view_radius_chunks: int = 1
@export_range(1, 2, 1) var physics_radius_chunks: int = 1
@export var target_node: Node3D = null
@export_range(1, 3, 1) var ground_collision_layer: int = 1

@export_group("2. DBH Lighting & Atmosphere")
@export var auto_setup_desert_environment: bool = true
@export var fog_color: Color = Color(0.88, 0.74, 0.57)
@export_range(0.001, 0.015, 0.0005) var fog_density: float = 0.0042

@export_group("3. DBH Road & Desert Colors")
@export var road_half_width: float = 10.5
@export var sand_gold_color: Color = Color(0.82, 0.65, 0.43)
@export var sand_terra_color: Color = Color(0.64, 0.41, 0.25)
@export var rock_cliff_color: Color = Color(0.44, 0.28, 0.19)
@export var road_asphalt_color: Color = Color(0.15, 0.15, 0.16)
@export var road_line_yellow: Color = Color(0.92, 0.70, 0.16)
@export var road_edge_white: Color = Color(0.82, 0.80, 0.74)

@export_group("4. POI Spawner (Petrol Pump, Garage, etc.)")
@export var enable_pois: bool = true
@export_range(1, 10, 1) var roadside_poi_interval_chunks: int = 3
@export var poi_road_side_offset: float = 24.0
@export var poi_y_offset: float = 0.0
@export_range(1, 3, 1) var max_pooled_pois_per_type: int = 2
@export var petrol_pump_scenes: Array[PackedScene] = []
@export var garage_scenes: Array[PackedScene] = []
@export var junkyard_scenes: Array[PackedScene] = []
@export var old_house_scenes: Array[PackedScene] = []

@export_group("5. Natural Props (MultiMesh, Fast)")
@export var enable_props: bool = true
## False rakha hai taaki green placeholder blocks na dikhein
@export var use_placeholder_if_empty: bool = false
@export var tree_meshes: Array[Mesh] = []
@export_range(0, 16, 1) var trees_per_chunk: int = 6
@export var cactus_meshes: Array[Mesh] = []
@export_range(0, 18, 1) var cactus_per_chunk: int = 8
@export var rock_meshes: Array[Mesh] = []
@export_range(0, 16, 1) var rocks_per_chunk: int = 6
@export var grass_meshes: Array[Mesh] = []
@export_range(0, 40, 10) var grass_per_chunk: int = 20

@export_group("6. Food Item Spawner (Pooled: Coconut, Wild Fruit, Food Can)")
@export var enable_food_spawner: bool = true
@export_range(0, 5, 1) var food_per_chunk: int = 2
@export_range(4, 24, 2) var max_pooled_food: int = 12
@export var food_y_offset: float = 0.25

@export_group("7. Wrecked / Abandoned Cars Spawner (Pooled)")
@export var enable_wrecked_cars: bool = true
## Inspector mein apni tuti-futi / rusty car .tscn scenes drag-and-drop karein
@export var wrecked_car_scenes: Array[PackedScene] = []
@export_range(0.05, 1.0, 0.05) var wrecked_car_spawn_chance: float = 0.45
@export_range(1, 3, 1) var max_wrecks_per_chunk: int = 1
@export_range(2, 10, 1) var max_pooled_wrecks: int = 6
@export var wreck_y_offset: float = 0.05
@export var wreck_cull_distance: float = 165.0

# Compatibility flags (so other scripts never break)
@export_group("Compatibility Flags")
@export var time_of_day: float = 12.0
var is_night: bool = false
var current_phase: String = "DAY"
var is_sandstorm_active: bool = false

## Sirf khane ke items: 7 = FOOD_CAN, 9 = COCONUT, 10 = WILD_FRUIT
const FOOD_TYPES: Array[int] = [
	SimpleItem.ItemType.FOOD_CAN,
	SimpleItem.ItemType.COCONUT,
	SimpleItem.ItemType.WILD_FRUIT,
]

# Chunk Pools
var _active_chunks: Dictionary = {}   # Vector2i -> Dictionary slot
var _free_slots: Array[Dictionary] = []
var _pending_coords: Array[Vector2i] = []
var _last_center: Vector2i = Vector2i(999999, 999999)
var _stream_timer: float = 0.0

# Shared Buffers (allocated once)
var _grid_w: int = 0
var _base_uvs := PackedVector2Array()
var _base_indices := PackedInt32Array()

# Assets & Pools
var _terrain_mat: ShaderMaterial = null
var _wrm: Node = null
var _poi_pool: Dictionary = {}
var _food_pool: Array[SimpleItem] = []
var _wreck_pool: Array[Node3D] = []
var _fb_tree: Mesh = null
var _fb_cactus: Mesh = null
var _fb_rock: Mesh = null
var _fb_grass: Mesh = null


func _ready() -> void:
	_wrm = get_node_or_null("/root/WorldRoadMath")
	if _wrm != null:
		if _wrm.has_method("configure_world"):
			_wrm.call("configure_world", chunk_size, roadside_poi_interval_chunks, poi_road_side_offset, 20.0, 0.0)
		if _wrm.has_method("set_world_seed"):
			_wrm.call("set_world_seed", world_seed)

	if auto_setup_desert_environment:
		_setup_desert_lighting_and_fog()

	_init_grid_buffers()
	_build_fused_terrain_shader()
	_build_fallback_meshes()
	_preallocate_chunk_slots()
	_queue_chunks_around_target()


func _setup_desert_lighting_and_fog() -> void:
	var scene_root := get_tree().current_scene if get_tree() != null else self
	var sun: DirectionalLight3D = null
	var we: WorldEnvironment = null

	var stack: Array[Node] = [scene_root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is DirectionalLight3D and sun == null:
			sun = n as DirectionalLight3D
		elif n is WorldEnvironment and we == null:
			we = n as WorldEnvironment
		for ch in n.get_children():
			stack.append(ch)

	if sun == null:
		sun = DirectionalLight3D.new()
		sun.name = "DBH_GoldenSun"
		add_child(sun)
	sun.rotation_degrees = Vector3(-28.0, 42.0, 0.0)
	sun.light_color = Color(1.0, 0.89, 0.72)
	sun.light_energy = 1.4
	sun.shadow_enabled = false

	if we == null:
		we = WorldEnvironment.new()
		we.name = "DBH_DesertEnv"
		add_child(we)

	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.24, 0.48, 0.78)
	sky_mat.sky_horizon_color = fog_color
	sky_mat.ground_bottom_color = Color(0.48, 0.34, 0.22)
	sky_mat.ground_horizon_color = fog_color

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.85
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	env.fog_sky_affect = 0.45
	env.glow_enabled = false
	env.ssao_enabled = false
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	we.environment = env


func _init_grid_buffers() -> void:
	var subs := maxi(chunk_subdivisions, 6)
	_grid_w = subs + 1
	var total := _grid_w * _grid_w
	_base_uvs.resize(total)
	_base_indices.resize(subs * subs * 6)

	var inv_s := 1.0 / float(subs)
	for iz in range(_grid_w):
		var ro := iz * _grid_w
		for ix in range(_grid_w):
			_base_uvs[ro + ix] = Vector2(float(ix) * inv_s, float(iz) * inv_s)

	var ii := 0
	for iz in range(subs):
		var r0 := iz * _grid_w
		var r1 := (iz + 1) * _grid_w
		for ix in range(subs):
			var v00 := r0 + ix
			var v10 := v00 + 1
			var v01 := r1 + ix
			var v11 := v01 + 1
			_base_indices[ii] = v00; _base_indices[ii + 1] = v10; _base_indices[ii + 2] = v01
			_base_indices[ii + 3] = v10; _base_indices[ii + 4] = v11; _base_indices[ii + 5] = v01
			ii += 6


func _preallocate_chunk_slots() -> void:
	var side := view_radius_chunks * 2 + 1
	var pool_count := side * side
	var total := _grid_w * _grid_w

	for i in range(pool_count):
		var root := Node3D.new()
		root.name = "LiveChunk_%d" % i
		root.visible = false
		add_child(root)

		var mi := MeshInstance3D.new()
		mi.name = "TerrainMesh"
		mi.mesh = ArrayMesh.new()
		mi.material_override = _terrain_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)

		var body := StaticBody3D.new()
		body.name = "TerrainBody"
		body.collision_layer = ground_collision_layer
		body.collision_mask = ground_collision_layer
		body.add_to_group("terrain")
		body.add_to_group("road")
		root.add_child(body)

		var hm := HeightMapShape3D.new()
		hm.map_width = _grid_w
		hm.map_depth = _grid_w
		var cs := CollisionShape3D.new()
		cs.shape = hm
		body.add_child(cs)

		var poi_holder := Node3D.new()
		poi_holder.name = "POI_Holder"
		root.add_child(poi_holder)

		var verts := PackedVector3Array(); verts.resize(total)
		var norms := PackedVector3Array(); norms.resize(total)
		var cols := PackedColorArray(); cols.resize(total)
		var heights := PackedFloat32Array(); heights.resize(total)

		_free_slots.append({
			"root": root,
			"mi": mi,
			"body": body,
			"cs": cs,
			"hm": hm,
			"poi_holder": poi_holder,
			"verts": verts,
			"norms": norms,
			"cols": cols,
			"heights": heights,
			"poi_node": null,
			"poi_type": ""
		})


func _process(delta: float) -> void:
	_stream_timer -= delta
	if _stream_timer > 0.0 and _pending_coords.is_empty():
		return
	_stream_timer = 0.22
	_queue_chunks_around_target()

	# Build max 1 chunk per frame so mobile never freezes
	if not _pending_coords.is_empty() and not _free_slots.is_empty():
		var coord: Vector2i = _pending_coords.pop_front()
		if not _active_chunks.has(coord):
			var slot: Dictionary = _free_slots.pop_back()
			_build_chunk_in_slot(slot, coord)
			_active_chunks[coord] = slot


func _get_target_pos() -> Vector3:
	if is_instance_valid(target_node):
		return target_node.global_position
	var tree := get_tree()
	if tree != null:
		var v := tree.get_first_node_in_group("vehicle") as Node3D
		if is_instance_valid(v):
			target_node = v
			return v.global_position
		var p := tree.get_first_node_in_group("P") as Node3D
		if is_instance_valid(p):
			target_node = p
			return p.global_position
		var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
		if is_instance_valid(cam):
			return cam.global_position
	return Vector3.ZERO


func _queue_chunks_around_target() -> void:
	var fp := _get_target_pos()
	var center := Vector2i(int(floor(fp.x / chunk_size)), int(floor(fp.z / chunk_size)))
	if center == _last_center:
		return
	_last_center = center

	var needed: Dictionary = {}
	_pending_coords.clear()
	for dz in range(-view_radius_chunks, view_radius_chunks + 1):
		for dx in range(-view_radius_chunks, view_radius_chunks + 1):
			var c := Vector2i(center.x + dx, center.y + dz)
			needed[c] = true
			if not _active_chunks.has(c):
				_pending_coords.append(c)

	_pending_coords.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(center) < b.distance_squared_to(center)
	)

	var to_free: Array[Vector2i] = []
	for c in _active_chunks.keys():
		if not needed.has(c):
			to_free.append(c)
	for c in to_free:
		var slot: Dictionary = _active_chunks[c]
		_active_chunks.erase(c)
		_reset_slot(slot)
		_free_slots.append(slot)

	for c in _active_chunks.keys():
		var slot: Dictionary = _active_chunks[c]
		var near := absi(c.x - center.x) <= physics_radius_chunks and absi(c.y - center.y) <= physics_radius_chunks
		var body := slot["body"] as StaticBody3D
		body.collision_layer = ground_collision_layer if near else 0
		body.collision_mask = ground_collision_layer if near else 0


func _reset_slot(slot: Dictionary) -> void:
	var root := slot["root"] as Node3D
	root.visible = false
	var body := slot["body"] as StaticBody3D
	body.collision_layer = 0
	body.collision_mask = 0

	var old_poi = slot["poi_node"]
	if is_instance_valid(old_poi):
		_recycle_poi(old_poi as Node3D, String(slot["poi_type"]))
		slot["poi_node"] = null
		slot["poi_type"] = ""

	var food_holder := root.get_node_or_null("Food_Holder")
	if food_holder != null:
		for ch in food_holder.get_children():
			if ch is SimpleItem:
				_recycle_food_item(ch as SimpleItem)

	var wreck_holder := root.get_node_or_null("Wreck_Holder")
	if wreck_holder != null:
		for ch in wreck_holder.get_children():
			if ch is Node3D:
				_recycle_wreck_car(ch as Node3D)


func _build_chunk_in_slot(slot: Dictionary, coord: Vector2i) -> void:
	var root := slot["root"] as Node3D
	var mi := slot["mi"] as MeshInstance3D
	var body := slot["body"] as StaticBody3D
	var cs := slot["cs"] as CollisionShape3D
	var hm := slot["hm"] as HeightMapShape3D
	var poi_holder := slot["poi_holder"] as Node3D

	var origin_x := float(coord.x) * chunk_size
	var origin_z := float(coord.y) * chunk_size
	root.position = Vector3(origin_x, 0.0, origin_z)
	root.visible = true

	var subs := _grid_w - 1
	var step := chunk_size / float(subs)
	var verts: PackedVector3Array = slot["verts"]
	var norms: PackedVector3Array = slot["norms"]
	var cols: PackedColorArray = slot["cols"]
	var heights: PackedFloat32Array = slot["heights"]

	var inv_rw := 1.0 / maxf(road_half_width * 2.0, 1.0)

	for iz in range(_grid_w):
		var lz := float(iz) * step
		var wz := origin_z + lz
		var ro := iz * _grid_w
		for ix in range(_grid_w):
			var lx := float(ix) * step
			var wx := origin_x + lx
			var h: float = _get_height(wx, wz)
			var idx := ro + ix
			heights[idx] = h
			verts[idx] = Vector3(lx, h, lz)

			var s_dist: float = _get_signed_road_dist(wx, wz)
			var r_val := clampf(s_dist * inv_rw * 0.5 + 0.5, 0.0, 1.0)
			cols[idx] = Color(r_val, 0.0, 0.0, 1.0)

	for iz in range(_grid_w):
		var zp := maxi(iz - 1, 0); var zn := mini(iz + 1, subs)
		var dz := float(zn - zp) * step
		var ro := iz * _grid_w
		for ix in range(_grid_w):
			var xp := maxi(ix - 1, 0); var xn := mini(ix + 1, subs)
			var hL := heights[ro + xp]; var hR := heights[ro + xn]
			var hD := heights[zp * _grid_w + ix]; var hU := heights[zn * _grid_w + ix]
			var dx := float(xn - xp) * step
			norms[ro + ix] = Vector3((hL - hR) / dx, 1.0, (hD - hU) / dz).normalized()

	var am := mi.mesh as ArrayMesh
	am.clear_surfaces()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = _base_uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = _base_indices
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	hm.map_data = heights
	cs.position = Vector3(chunk_size * 0.5, 0.0, chunk_size * 0.5)
	cs.scale = Vector3(step, 1.0, step)
	body.collision_layer = ground_collision_layer
	body.collision_mask = ground_collision_layer

	_spawn_chunk_poi(slot, poi_holder, coord, origin_x, origin_z)
	if enable_props:
		_populate_props(root, coord, origin_x, origin_z)
	if enable_food_spawner and food_per_chunk > 0:
		_populate_food_items(root, coord, origin_x, origin_z)
	if enable_wrecked_cars and not wrecked_car_scenes.is_empty():
		_populate_wrecked_cars(root, coord, origin_x, origin_z)


# ==============================================================================
# POIs (Pooled: Petrol Pump, Garage, Junkyard, Old House)
# ==============================================================================
func _spawn_chunk_poi(slot: Dictionary, poi_holder: Node3D, coord: Vector2i, origin_x: float, origin_z: float) -> void:
	if not enable_pois or _wrm == null or not _wrm.has_method("get_roadside_poi"):
		return
	var r_poi: Dictionary = _wrm.call("get_roadside_poi", coord.y)
	if not r_poi.get("valid", false) or int(r_poi.get("owner_cx", -999999)) != coord.x:
		return

	var options: Array[String] = []
	if not petrol_pump_scenes.is_empty(): options.append("petrol_pump")
	if not garage_scenes.is_empty(): options.append("garage")
	if not junkyard_scenes.is_empty(): options.append("junkyard")
	if not old_house_scenes.is_empty(): options.append("old_house")
	if options.is_empty():
		return

	var v_hash := int(r_poi.get("variant_hash", 0))
	var poi_type: String = options[absi(v_hash) % options.size()]
	var poi := _acquire_poi(poi_type, v_hash)
	if poi == null:
		return

	var wp: Vector3 = r_poi["pos"]
	var yaw := float(r_poi["yaw"])
	poi_holder.add_child(poi)
	poi.position = Vector3(wp.x - origin_x, wp.y + poi_y_offset, wp.z - origin_z)
	poi.rotation = Vector3(0.0, yaw, 0.0)
	poi.visible = true
	poi.process_mode = Node.PROCESS_MODE_INHERIT
	slot["poi_node"] = poi
	slot["poi_type"] = poi_type
	poi_spawned.emit(poi_type, poi, wp)


func _acquire_poi(poi_type: String, v_hash: int) -> Node3D:
	if _poi_pool.has(poi_type):
		var bucket: Array = _poi_pool[poi_type]
		while not bucket.is_empty():
			var p = bucket.pop_back()
			if is_instance_valid(p):
				return p as Node3D

	var list: Array[PackedScene] = []
	match poi_type:
		"petrol_pump": list = petrol_pump_scenes
		"garage": list = garage_scenes
		"junkyard": list = junkyard_scenes
		"old_house": list = old_house_scenes
	if list.is_empty():
		return null
	var sc: PackedScene = list[absi(v_hash) % list.size()]
	if sc == null:
		return null
	return sc.instantiate() as Node3D


func _recycle_poi(poi: Node3D, poi_type: String) -> void:
	if poi.get_parent() != null:
		poi.get_parent().remove_child(poi)
	if not _poi_pool.has(poi_type):
		_poi_pool[poi_type] = []
	var bucket: Array = _poi_pool[poi_type]
	if bucket.size() < max_pooled_pois_per_type:
		poi.visible = false
		poi.process_mode = Node.PROCESS_MODE_DISABLED
		bucket.append(poi)
	else:
		poi.queue_free()


# ==============================================================================
# MultiMesh Natural Props (Tree, Cactus, Rock, Grass)
# ==============================================================================
func _populate_props(root: Node3D, coord: Vector2i, origin_x: float, origin_z: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, world_seed + 303))

	_set_prop_batch(root, "TreeBatch", _pick_mesh(tree_meshes, _fb_tree), trees_per_chunk, Vector2(0.85, 1.35), 125.0, origin_x, origin_z, rng)
	_set_prop_batch(root, "CactusBatch", _pick_mesh(cactus_meshes, _fb_cactus), cactus_per_chunk, Vector2(0.80, 1.40), 115.0, origin_x, origin_z, rng)
	_set_prop_batch(root, "RockBatch", _pick_mesh(rock_meshes, _fb_rock), rocks_per_chunk, Vector2(0.75, 1.90), 100.0, origin_x, origin_z, rng)
	_set_prop_batch(root, "GrassBatch", _pick_mesh(grass_meshes, _fb_grass), grass_per_chunk, Vector2(0.75, 1.25), 44.0, origin_x, origin_z, rng)


func _set_prop_batch(root: Node3D, node_name: String, mesh_res: Mesh, count: int, sc_range: Vector2, cull_dist: float, ox: float, oz: float, rng: RandomNumberGenerator) -> void:
	var mmi := root.get_node_or_null(node_name) as MultiMeshInstance3D
	if mesh_res == null or count <= 0:
		if mmi != null: mmi.visible = false
		return

	var tfs: Array[Transform3D] = []
	for _i in range(count):
		var lx := rng.randf_range(3.0, chunk_size - 3.0)
		var lz := rng.randf_range(3.0, chunk_size - 3.0)
		var wx := ox + lx; var wz := oz + lz
		if absf(_get_signed_road_dist(wx, wz)) < (road_half_width + 4.5):
			continue
		if _wrm != null and _wrm.has_method("is_in_poi_zone") and bool(_wrm.call("is_in_poi_zone", wx, wz, 5.0)):
			continue
		var wy: float = _get_height(wx, wz)
		var sc := rng.randf_range(sc_range.x, sc_range.y)
		var b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3.ONE * sc)
		tfs.append(Transform3D(b, Vector3(lx, wy - 0.08, lz)))

	if tfs.is_empty():
		if mmi != null: mmi.visible = false
		return

	if mmi == null:
		mmi = MultiMeshInstance3D.new()
		mmi.name = node_name
		root.add_child(mmi)

	var mm := mmi.multimesh if mmi.multimesh != null else MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh_res
	mm.instance_count = tfs.size()
	for i in range(tfs.size()):
		mm.set_instance_transform(i, tfs[i])
	mmi.multimesh = mm
	mmi.visible = true
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = cull_dist


# ==============================================================================
# Food Item Spawner (Pooled: FOOD_CAN, COCONUT, WILD_FRUIT)
# ==============================================================================
func _populate_food_items(root: Node3D, coord: Vector2i, origin_x: float, origin_z: float) -> void:
	var holder := root.get_node_or_null("Food_Holder") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "Food_Holder"
		root.add_child(holder)

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, world_seed + 909))

	for _i in range(food_per_chunk):
		var lx := rng.randf_range(8.0, chunk_size - 8.0)
		var lz := rng.randf_range(8.0, chunk_size - 8.0)
		var wx := origin_x + lx
		var wz := origin_z + lz

		if absf(_get_signed_road_dist(wx, wz)) < (road_half_width + 2.5):
			continue

		var wy: float = _get_height(wx, wz) + food_y_offset
		var chosen_type: int = FOOD_TYPES[rng.randi() % FOOD_TYPES.size()]
		var item := _acquire_food_item(chosen_type)
		if item == null:
			continue

		holder.add_child(item)
		item.position = Vector3(lx, wy, lz)
		item.rotation = Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)
		item.freeze = true
		item.visible = true
		item.process_mode = Node.PROCESS_MODE_INHERIT


func _acquire_food_item(item_type: int) -> SimpleItem:
	var item: SimpleItem = null
	while not _food_pool.is_empty():
		var candidate = _food_pool.pop_back()
		if is_instance_valid(candidate):
			item = candidate
			break

	if item == null:
		item = SimpleItem.new()
		item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC

	item.item_type = item_type
	return item


func _recycle_food_item(item: SimpleItem) -> void:
	if not is_instance_valid(item):
		return
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	if _food_pool.size() < max_pooled_food:
		item.visible = false
		item.freeze = true
		item.process_mode = Node.PROCESS_MODE_DISABLED
		_food_pool.append(item)
	else:
		item.queue_free()


# ==============================================================================
# Wrecked / Abandoned Cars Spawner (Pooled)
# ==============================================================================
func _populate_wrecked_cars(root: Node3D, coord: Vector2i, origin_x: float, origin_z: float) -> void:
	if coord == Vector2i.ZERO:
		return

	var holder := root.get_node_or_null("Wreck_Holder") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "Wreck_Holder"
		root.add_child(holder)

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, world_seed + 1414))

	if rng.randf() > wrecked_car_spawn_chance:
		return

	var count := rng.randi_range(1, max_wrecks_per_chunk)
	for _i in range(count):
		var lx := rng.randf_range(10.0, chunk_size - 10.0)
		var lz := rng.randf_range(10.0, chunk_size - 10.0)
		var wx := origin_x + lx
		var wz := origin_z + lz

		if absf(_get_signed_road_dist(wx, wz)) < (road_half_width + 6.0):
			continue
		if _wrm != null and _wrm.has_method("is_in_poi_zone") and bool(_wrm.call("is_in_poi_zone", wx, wz, 8.0)):
			continue

		var wy: float = _get_height(wx, wz) + wreck_y_offset
		var wreck := _acquire_wreck_car(rng)
		if wreck == null:
			continue

		holder.add_child(wreck)
		wreck.position = Vector3(lx, wy, lz)
		wreck.rotation = Vector3(
			rng.randf_range(-0.12, 0.12),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.14, 0.14)
		)
		wreck.visible = true
		wreck.process_mode = Node.PROCESS_MODE_INHERIT


func _acquire_wreck_car(rng: RandomNumberGenerator) -> Node3D:
	while not _wreck_pool.is_empty():
		var candidate = _wreck_pool.pop_back()
		if is_instance_valid(candidate):
			return candidate

	var valid: Array[PackedScene] = []
	for sc in wrecked_car_scenes:
		if sc != null:
			valid.append(sc)
	if valid.is_empty():
		return null

	var inst := valid[rng.randi() % valid.size()].instantiate()
	var wreck := inst as Node3D
	if wreck == null:
		return null

	wreck.add_to_group("wrecked_car")
	_optimize_wreck_node(wreck)
	return wreck


func _recycle_wreck_car(wreck: Node3D) -> void:
	if not is_instance_valid(wreck):
		return
	if wreck.get_parent() != null:
		wreck.get_parent().remove_child(wreck)
	if _wreck_pool.size() < max_pooled_wrecks:
		wreck.visible = false
		wreck.process_mode = Node.PROCESS_MODE_DISABLED
		_wreck_pool.append(wreck)
	else:
		wreck.queue_free()


func _optimize_wreck_node(root: Node) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is GeometryInstance3D:
			var gi := n as GeometryInstance3D
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gi.visibility_range_end = wreck_cull_distance
			gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		if n is RigidBody3D:
			(n as RigidBody3D).freeze = true
		for ch in n.get_children():
			stack.append(ch)


# ==============================================================================
# Fused Realistic Desert Terrain + Highway Shader (Crisp Lines, ZERO Reflection)
# ==============================================================================
func _build_fused_terrain_shader() -> void:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_disabled;

uniform vec3 sand_gold : source_color = vec3(0.82, 0.65, 0.43);
uniform vec3 sand_terra : source_color = vec3(0.64, 0.41, 0.25);
uniform vec3 sand_shadow : source_color = vec3(0.49, 0.31, 0.19);
uniform vec3 rock_cliff : source_color = vec3(0.44, 0.28, 0.19);
uniform vec3 asphalt_col : source_color = vec3(0.15, 0.15, 0.16);
uniform vec3 asphalt_worn : source_color = vec3(0.24, 0.23, 0.22);
uniform vec3 line_yellow : source_color = vec3(0.92, 0.70, 0.16);
uniform vec3 line_white : source_color = vec3(0.82, 0.80, 0.74);

varying vec3 v_wp;
varying vec3 v_wn;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_wp = wp.xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 xz = v_wp.xz;

	// 1. Multi-layer desert dunes + wind ripples + fine sand grain
	float macro = vnoise(xz * 0.015);
	float mid = vnoise(xz * 0.08);
	float grain = vnoise(xz * 0.85);
	float ripples = sin(xz.x * 0.85 + xz.y * 0.30 + mid * 4.0) * 0.5 + 0.5;

	vec3 sand = mix(sand_gold, sand_terra, macro * 0.55 + mid * 0.25);
	sand = mix(sand, sand_shadow, ripples * 0.22);
	sand *= (0.88 + grain * 0.20);

	// 2. Stratified rocky cliff slopes
	float slope = smoothstep(0.12, 0.38, 1.0 - clamp(v_wn.y, 0.0, 1.0));
	float strata = sin(v_wp.y * 1.6 + mid * 2.5) * 0.5 + 0.5;
	vec3 rock = mix(rock_cliff, sand_shadow, strata * 0.42) * (0.86 + grain * 0.22);
	vec3 ground = mix(sand, rock, slope * 0.92);

	// 3. Road mask (crisper shoulder blend)
	float road_u = COLOR.r;
	float dist_c = abs(road_u - 0.5);
	float edge_jitter = (mid - 0.5) * 0.018;
	float road_mask = 1.0 - smoothstep(0.225, 0.265, dist_c + edge_jitter);

	// 4. Weathered asphalt + sharper highway lines
	float wear = vnoise(xz * 0.16);
	vec3 road = mix(asphalt_col, asphalt_worn, wear * 0.50) * (0.88 + grain * 0.20);

	float dash = step(0.48, fract(v_wp.z * 0.09));
	float center_l = smoothstep(0.0085, 0.0035, dist_c) * dash * (0.78 + 0.22 * wear);
	road = mix(road, line_yellow, center_l);

	float edge_l = smoothstep(0.0075, 0.003, abs(dist_c - 0.195)) * (0.72 + 0.28 * wear);
	road = mix(road, line_white, edge_l * 0.85);

	float dust_drift = smoothstep(0.175, 0.245, dist_c) * (0.45 + 0.55 * macro);
	road = mix(road, sand, dust_drift * 0.78);

	ALBEDO = mix(ground, road, road_mask);
	METALLIC = 0.0;
	SPECULAR = 0.0;
	ROUGHNESS = 1.0;
}
"""
	_terrain_mat = ShaderMaterial.new()
	_terrain_mat.shader = sh
	_terrain_mat.set_shader_parameter("sand_gold", sand_gold_color)
	_terrain_mat.set_shader_parameter("sand_terra", sand_terra_color)
	_terrain_mat.set_shader_parameter("rock_cliff", rock_cliff_color)
	_terrain_mat.set_shader_parameter("asphalt_col", road_asphalt_color)
	_terrain_mat.set_shader_parameter("line_yellow", road_line_yellow)
	_terrain_mat.set_shader_parameter("line_white", road_edge_white)


# ==============================================================================
# Math Helpers (Synced with WorldRoadMath autoload)
# ==============================================================================
func _get_height(wx: float, wz: float) -> float:
	if _wrm != null and _wrm.has_method("get_terrain_height"):
		return float(_wrm.call("get_terrain_height", wx, wz))
	return sin(wz * 0.0020) * 10.0


func _get_signed_road_dist(wx: float, wz: float) -> float:
	if _wrm != null and _wrm.has_method("get_signed_road_distance"):
		return float(_wrm.call("get_signed_road_distance", wx, wz))
	var rx := sin(wz * 0.0038) * 95.0
	return wx - rx


func _pick_mesh(arr: Array[Mesh], fallback: Mesh) -> Mesh:
	for m in arr:
		if m != null:
			return m
	return fallback if use_placeholder_if_empty else null


func _simple_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.95
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m


func _build_fallback_meshes() -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22; cm.bottom_radius = 0.28; cm.height = 3.0; cm.radial_segments = 5
	cm.material = _simple_mat(Color(0.24, 0.48, 0.22))
	_fb_cactus = cm

	var tm := CylinderMesh.new()
	tm.top_radius = 1.4; tm.bottom_radius = 0.28; tm.height = 3.8; tm.radial_segments = 5
	tm.material = _simple_mat(Color(0.34, 0.42, 0.22))
	_fb_tree = tm

	var rm := SphereMesh.new()
	rm.radius = 0.85; rm.height = 1.1; rm.radial_segments = 5; rm.rings = 3
	rm.material = _simple_mat(Color(0.58, 0.42, 0.30))
	_fb_rock = rm

	var gm := BoxMesh.new()
	gm.size = Vector3(0.55, 0.45, 0.55)
	gm.material = _simple_mat(Color(0.62, 0.54, 0.30))
	_fb_grass = gm
