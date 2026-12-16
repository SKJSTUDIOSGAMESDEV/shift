extends Node

@export var world_seed: int = 104729

@export_group("Start Flat Floor (Spawn Safe Zone)")
@export var start_flat_radius: float = 110.0
@export var start_flat_blend: float = 140.0
@export var start_floor_height: float = 0.0

@export_group("Highway Curves (Chauda Gumavodar Desert Highway)")
@export var road_half_width: float = 7.4
@export var road_shoulder: float = 10.5
@export var curve_amplitude: float = 115.0
@export_range(0.3, 1.8) var curve_tightness: float = 0.72

@export_group("Highway Utaran-Chadan (DBH Smooth Hills)")
@export var road_hill_amplitude: float = 16.0
@export var road_hill_frequency: float = 0.0022

@export_group("Partial Death Road (Sirf Thoda Sa Death Road)")
@export var enable_bumps_and_pits: bool = false
@export_range(0.05, 0.85, 0.01) var death_road_patch_ratio: float = 0.24
@export var death_patch_frequency: float = 0.0018
@export var road_bump_amplitude: float = 0.20
@export var pothole_depth: float = 0.26
@export var pothole_frequency: float = 0.22
@export_range(0.05, 0.70) var pothole_rarity: float = 0.26
@export var desert_ubad_khabad: float = 1.65
@export var desert_pit_depth: float = 2.8
@export var desert_pit_frequency: float = 0.028
@export_range(0.1, 0.75) var desert_pit_rarity: float = 0.36

@export_group("Open-World Desert Plains (Drivable)")
@export var plains_blend_width: float = 38.0
@export var plains_amplitude: float = 3.2

@export_group("Distant Flat-Topped Mesas (Door ke Pahad)")
@export var mesa_start_distance: float = 95.0
@export var mesa_fade_width: float = 75.0
@export var mesa_height: float = 18.0
@export var mesa_rarity: float = 0.24

@export_group("Endless Natural Open World Terrain")
@export var enable_natural_hills: bool = true
@export var terrain_hill_amplitude: float = 30.0
@export var terrain_mountain_amplitude: float = 62.0
@export var terrain_ridge_amplitude: float = 34.0
@export var terrain_detail_amplitude: float = 3.8
@export var terrain_road_flat_width: float = 23.0
@export var terrain_hill_full_width: float = 115.0
@export var terrain_mountain_start: float = 190.0
@export var terrain_mountain_blend: float = 180.0

@export_group("Solar Night Bollards (Inspector Night Setup)")
@export var enable_solar_lights: bool = false
@export var solar_light_spacing: float = 340.0
@export var solar_light_edge_offset: float = 1.8
@export_range(0, 2, 1) var max_active_solar_lights: int = 2
@export var solar_light_range: float = 16.0
@export var solar_light_energy: float = 2.2
@export var solar_light_color: Color = Color(1.0, 0.78, 0.46)
@export_range(0.0, 24.0, 0.5) var night_start_hour: float = 19.0
@export_range(0.0, 24.0, 0.5) var night_end_hour: float = 6.0

# LiveWorldGenerator se auto-sync hone wale settings
var chunk_size: float = 140.0
var roadside_loot_interval: int = 0
var poi_road_side_offset: float = 22.0
var poi_flat_radius: float = 18.0
var poi_blend_width: float = 16.0
var offroad_poi_chance: float = 0.0

var _road_noise := FastNoiseLite.new()
var _hill_noise := FastNoiseLite.new()
var _plains_noise := FastNoiseLite.new()
var _mesa_noise := FastNoiseLite.new()
var _road_pit_noise := FastNoiseLite.new()
var _death_patch_noise := FastNoiseLite.new()
var _rough_noise := FastNoiseLite.new()
var _pit_noise := FastNoiseLite.new()
var _macro_terrain_noise := FastNoiseLite.new()
var _mountain_terrain_noise := FastNoiseLite.new()
var _ridge_terrain_noise := FastNoiseLite.new()
var _detail_terrain_noise := FastNoiseLite.new()

var _origin_road_x: float = 0.0
var _origin_road_y: float = 0.0

var _roadside_poi_cache: Dictionary = {}
var _offroad_poi_cache: Dictionary = {}

# Solar night bollards (cached lookup, zero per-frame recursive scan)
var _solar_nodes: Array[Node3D] = []
var _solar_lights: Array[OmniLight3D] = []
var _solar_bulb_mats: Array[StandardMaterial3D] = []
var _solar_timer: float = 0.0
var _solar_post_mesh: CylinderMesh = null
var _solar_head_mesh: BoxMesh = null
var _solar_post_mat: StandardMaterial3D = null
var _day_night_node: Node = null
var _day_night_searched: bool = false
var _last_solar_idx: int = -999999
var _last_solar_night: bool = false


func _ready() -> void:
	set_world_seed(world_seed)


func set_seed(new_seed: int) -> void:
	set_world_seed(new_seed)


func configure_world(
	p_chunk_size: float,
	p_roadside_interval: int,
	p_poi_road_offset: float,
	p_poi_flat_radius: float,
	p_offroad_poi_chance: float,
	p_start_flat_radius: float = -1.0,
	p_start_flat_blend: float = -1.0,
	p_start_floor_height: float = 0.0
) -> void:
	chunk_size = p_chunk_size
	roadside_loot_interval = p_roadside_interval
	poi_road_side_offset = p_poi_road_offset
	poi_flat_radius = p_poi_flat_radius
	offroad_poi_chance = p_offroad_poi_chance
	if p_start_flat_radius >= 0.0:
		start_flat_radius = p_start_flat_radius
	if p_start_flat_blend >= 0.0:
		start_flat_blend = p_start_flat_blend
	if p_start_flat_radius >= 0.0:
		start_floor_height = p_start_floor_height

	_roadside_poi_cache.clear()
	_offroad_poi_cache.clear()


func set_world_seed(new_seed: int) -> void:
	world_seed = new_seed
	_roadside_poi_cache.clear()
	_offroad_poi_cache.clear()
	_last_solar_idx = -999999

	_road_noise.seed = world_seed
	_road_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_noise.frequency = 0.0026 * curve_tightness
	_road_noise.fractal_octaves = 2

	_hill_noise.seed = world_seed + 3571
	_hill_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hill_noise.frequency = road_hill_frequency * 0.65
	_hill_noise.fractal_octaves = 2

	_plains_noise.seed = world_seed + 7919
	_plains_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_plains_noise.frequency = 0.0045
	_plains_noise.fractal_octaves = 2

	_mesa_noise.seed = world_seed + 15485
	_mesa_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mesa_noise.frequency = 0.0022
	_mesa_noise.fractal_octaves = 2

	_road_pit_noise.seed = world_seed + 22473
	_road_pit_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_pit_noise.frequency = pothole_frequency
	_road_pit_noise.fractal_octaves = 2

	_death_patch_noise.seed = world_seed + 58109
	_death_patch_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_death_patch_noise.frequency = death_patch_frequency
	_death_patch_noise.fractal_octaves = 1

	_rough_noise.seed = world_seed + 31337
	_rough_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_rough_noise.frequency = 0.022
	_rough_noise.fractal_octaves = 2

	_pit_noise.seed = world_seed + 44917
	_pit_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_pit_noise.frequency = desert_pit_frequency
	_pit_noise.fractal_octaves = 1

	_macro_terrain_noise.seed = world_seed + 61001
	_macro_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_macro_terrain_noise.frequency = 0.00165
	_macro_terrain_noise.fractal_octaves = 3
	_macro_terrain_noise.fractal_lacunarity = 2.0
	_macro_terrain_noise.fractal_gain = 0.48

	_mountain_terrain_noise.seed = world_seed + 61013
	_mountain_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mountain_terrain_noise.frequency = 0.0034
	_mountain_terrain_noise.fractal_octaves = 2
	_mountain_terrain_noise.fractal_lacunarity = 2.1
	_mountain_terrain_noise.fractal_gain = 0.52

	_ridge_terrain_noise.seed = world_seed + 61027
	_ridge_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_ridge_terrain_noise.frequency = 0.0052
	_ridge_terrain_noise.fractal_octaves = 2
	_ridge_terrain_noise.fractal_lacunarity = 2.0
	_ridge_terrain_noise.fractal_gain = 0.5

	_detail_terrain_noise.seed = world_seed + 61031
	_detail_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_detail_terrain_noise.frequency = 0.018
	_detail_terrain_noise.fractal_octaves = 1

	_origin_road_x = _raw_road_x(0.0)
	_origin_road_y = _raw_road_y(0.0)


func _get_start_blend(radial_dist: float) -> float:
	if start_flat_radius <= 0.0:
		return 1.0
	return smoothstep(start_flat_radius, start_flat_radius + maxf(start_flat_blend, 1.0), radial_dist)


func get_death_road_factor(_wz: float) -> float:
	return 0.0


func get_cliff_side(wz: float) -> float:
	return 1.0 if sin(wz * 0.0028 + float(world_seed % 17)) >= 0.0 else -1.0


func get_road_pothole_depth(_wx: float, _wz: float) -> float:
	return 0.0


func _raw_road_x(wz: float) -> float:
	var f: float = curve_tightness
	var big_bend: float = sin(wz * 0.0040 * f) * curve_amplitude
	var s_bend: float = sin(wz * 0.0098 * f + 0.85) * (curve_amplitude * 0.36)
	var rand_bend: float = _road_noise.get_noise_1d(wz) * (curve_amplitude * 0.85)
	return big_bend + s_bend + rand_bend


func _raw_road_y(wz: float) -> float:
	var f: float = road_hill_frequency
	var big_hill: float = sin(wz * f) * road_hill_amplitude
	var rand_hill: float = _hill_noise.get_noise_1d(wz) * (road_hill_amplitude * 0.85)
	var gentle_roll: float = sin(wz * (f * 1.45) + 1.2) * (road_hill_amplitude * 0.14)
	var y: float = big_hill + rand_hill + gentle_roll

	var death_f: float = get_death_road_factor(wz)
	if death_f > 0.01:
		var washboard: float = sin(wz * 0.42) * (road_bump_amplitude * 0.35) + cos(wz * 0.95 + 0.7) * (road_bump_amplitude * 0.22)
		var n1: float = _road_pit_noise.get_noise_1d(wz)
		var n2: float = _road_pit_noise.get_noise_1d(wz * 2.15 + 311.0)
		var pit1: float = smoothstep(pothole_rarity, pothole_rarity + 0.24, n1)
		var pit2: float = smoothstep(pothole_rarity + 0.05, pothole_rarity + 0.28, n2)
		var small_potholes: float = maxf(pit1, pit2 * 0.82) * pothole_depth
		y += (washboard + (n1 * road_bump_amplitude * 0.43) - small_potholes) * death_f

	return y


func get_road_x(_wz: float) -> float:
	return 0.0


func get_road_y(_wz: float) -> float:
	return start_floor_height


func get_road_point(wz: float) -> Vector3:
	return Vector3(get_road_x(wz), get_road_y(wz), wz)


func get_road_tangent(wz: float) -> Vector3:
	var p1 := get_road_point(wz - 1.5)
	var p2 := get_road_point(wz + 1.5)
	return (p2 - p1).normalized()


func get_road_right(wz: float) -> Vector3:
	var t := get_road_tangent(wz)
	return Vector3(t.z, 0.0, -t.x).normalized()


func _get_perp_road_info(wx: float, _wz: float) -> Vector2:
	return Vector2(absf(wx), 0.0)


func world_to_chunk(wx: float, wz: float) -> Vector2i:
	var half: float = chunk_size * 0.5
	return Vector2i(
		floori((wx + half) / chunk_size),
		floori((wz + half) / chunk_size)
	)


func get_road_chunk_x(cz: int) -> int:
	var center_z: float = float(cz) * chunk_size
	var half: float = chunk_size * 0.5
	return floori((get_road_x(center_z) + half) / chunk_size)


func _hash_int(a: int, b: int) -> int:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (world_seed * 83492791)
	h = ((h >> 16) ^ h) * 0x45d9f3b
	h = (h >> 16) ^ h
	return absi(h)


func get_roadside_poi(cz: int) -> Dictionary:
	if _roadside_poi_cache.has(cz):
		return _roadside_poi_cache[cz]

	var data := { "valid": false }
	var pz: float = float(cz) * chunk_size
	var outside_start: bool = absf(pz) > (start_flat_radius + 30.0)

	if roadside_loot_interval > 0 and cz != 0 and outside_start and (absi(cz) % roadside_loot_interval == 0):
		var h: int = _hash_int(cz, 9137)
		var side: float = -1.0 if (h % 2 == 0) else 1.0

		var road_pt: Vector3 = get_road_point(pz)
		var right_v: Vector3 = get_road_right(pz)
		var offset_dist: float = road_half_width + poi_road_side_offset
		var poi_pos: Vector3 = road_pt + right_v * (side * offset_dist)
		poi_pos.y = road_pt.y

		var to_road: Vector3 = -right_v * side
		var yaw: float = atan2(-to_road.x, -to_road.z)
		var half: float = chunk_size * 0.5
		var owner_cx: int = floori((poi_pos.x + half) / chunk_size)

		data = {
			"valid": true,
			"pos": poi_pos,
			"yaw": yaw,
			"owner_cx": owner_cx,
			"variant_hash": h >> 3,
			"flat_radius": poi_flat_radius
		}

	if _roadside_poi_cache.size() > 2000:
		_roadside_poi_cache.clear()
	_roadside_poi_cache[cz] = data
	return data


func get_offroad_poi(cx: int, cz: int) -> Dictionary:
	var key := Vector2i(cx, cz)
	if _offroad_poi_cache.has(key):
		return _offroad_poi_cache[key]

	var data := { "valid": false }
	if offroad_poi_chance > 0.0 and not (cx == 0 and cz == 0):
		var center_x: float = float(cx) * chunk_size
		var center_z: float = float(cz) * chunk_size
		if Vector2(center_x, center_z).length() > (start_flat_radius + 35.0):
			var dist_from_road: float = _get_perp_road_info(center_x, center_z).x
			var safe_road_gap: float = road_half_width + road_shoulder + poi_road_side_offset + poi_flat_radius + 18.0

			if dist_from_road > safe_road_gap:
				var h: int = _hash_int(cx, cz)
				var chance_roll: float = float(h % 1000) / 1000.0
				if chance_roll < offroad_poi_chance:
					if _mesa_noise.get_noise_2d(center_x, center_z) < mesa_rarity:
						var base_y: float = _get_base_terrain_height(center_x, center_z)
						var yaw: float = float((h >> 4) % 360) * (PI / 180.0)
						data = {
							"valid": true,
							"pos": Vector3(center_x, base_y, center_z),
							"yaw": yaw,
							"variant_hash": h >> 8,
							"flat_radius": poi_flat_radius
						}

	if _offroad_poi_cache.size() > 3000:
		_offroad_poi_cache.clear()
	_offroad_poi_cache[key] = data
	return data


func _get_base_terrain_height(wx: float, wz: float) -> float:
	var info: Vector2 = _get_perp_road_info(wx, wz)
	var dist: float = info.x
	var road_z: float = info.y
	var road_y: float = _raw_road_y(road_z) - _origin_road_y
	var h: float = road_y

	if enable_bumps_and_pits and dist > (road_half_width + 0.6):
		var death_f: float = get_death_road_factor(road_z)
		var edge_t: float = smoothstep(road_half_width + 0.6, road_half_width + 3.2, dist)
		var offroad_t: float = smoothstep(road_half_width + 2.5, road_half_width + road_shoulder + 12.0, dist)
		if death_f > 0.01:
			var edge_pothole: float = smoothstep(0.15, 0.55, _road_pit_noise.get_noise_2d(wx * 1.4, wz * 1.4)) * (pothole_depth * 1.25)
			h -= edge_pothole * edge_t * (1.0 - offroad_t) * death_f
		var rough_h: float = _rough_noise.get_noise_2d(wx, wz) * desert_ubad_khabad
		var pit_raw: float = _pit_noise.get_noise_2d(wx, wz)
		var pit_mask: float = smoothstep(desert_pit_rarity, desert_pit_rarity + 0.34, pit_raw)
		h += (rough_h - pit_mask * desert_pit_depth) * offroad_t

	if enable_natural_hills:
		var hill_t: float = smoothstep(terrain_road_flat_width, terrain_hill_full_width, dist)
		var macro_n: float = _macro_terrain_noise.get_noise_2d(wx, wz)
		var mid_n: float = _mountain_terrain_noise.get_noise_2d(wx, wz)
		var ridge_n: float = _ridge_terrain_noise.get_noise_2d(wx, wz)
		var detail_n: float = _detail_terrain_noise.get_noise_2d(wx, wz)

		var rolling_hills: float = macro_n * terrain_hill_amplitude
		rolling_hills += mid_n * (terrain_hill_amplitude * 0.34)
		rolling_hills += detail_n * terrain_detail_amplitude

		var ridge_shape: float = 1.0 - absf(ridge_n)
		ridge_shape = pow(clampf(ridge_shape, 0.0, 1.0), 2.15)
		var mountain_mask: float = smoothstep(terrain_mountain_start, terrain_mountain_start + terrain_mountain_blend, dist)
		var mountain_mass: float = maxf(0.0, mid_n + macro_n * 0.42 + 0.12)
		var mountain_height: float = mountain_mass * terrain_mountain_amplitude + ridge_shape * terrain_ridge_amplitude
		var natural_height: float = rolling_hills + mountain_height * mountain_mask
		h += natural_height * hill_t
	else:
		var plains_t: float = smoothstep(road_half_width + road_shoulder, road_half_width + road_shoulder + plains_blend_width, dist)
		h += _plains_noise.get_noise_2d(wx, wz) * plains_amplitude * plains_t

	var st: float = _get_start_blend(Vector2(wx, wz).length())
	return lerpf(start_floor_height, h, st)


func get_terrain_height(_wx: float, _wz: float) -> float:
	return start_floor_height


func get_terrain_normal(_wx: float, _wz: float) -> Vector3:
	return Vector3.UP


func is_on_road(wx: float, _wz: float, extra_margin: float = 3.0) -> bool:
	return absf(wx) <= road_half_width + extra_margin


func is_in_poi_zone(wx: float, wz: float, extra_margin: float = 4.0) -> bool:
	var coord: Vector2i = world_to_chunk(wx, wz)

	var r_poi: Dictionary = get_roadside_poi(coord.y)
	if r_poi.valid:
		var p: Vector3 = r_poi.pos
		if Vector2(wx - p.x, wz - p.z).length() <= (r_poi.flat_radius + extra_margin):
			return true

	var o_poi: Dictionary = get_offroad_poi(coord.x, coord.y)
	if o_poi.valid:
		var p2: Vector3 = o_poi.pos
		if Vector2(wx - p2.x, wz - p2.z).length() <= (o_poi.flat_radius + extra_margin):
			return true

	return false


# ==========================================
# SOLAR NIGHT BOLLARDS (CACHED, ZERO RECURSIVE SCANS)
# ==========================================
func _init_solar_assets() -> void:
	if _solar_post_mesh != null:
		return
	_solar_post_mesh = CylinderMesh.new()
	_solar_post_mesh.top_radius = 0.06
	_solar_post_mesh.bottom_radius = 0.08
	_solar_post_mesh.height = 1.15
	_solar_post_mesh.radial_segments = 6

	_solar_head_mesh = BoxMesh.new()
	_solar_head_mesh.size = Vector3(0.26, 0.10, 0.20)

	_solar_post_mat = StandardMaterial3D.new()
	_solar_post_mat.albedo_color = Color(0.20, 0.21, 0.23)
	_solar_post_mat.roughness = 0.85


func _ensure_solar_slots() -> void:
	if _solar_nodes.size() >= 2:
		return
	_init_solar_assets()
	for i in range(2):
		var root := Node3D.new()
		root.name = "SolarBollard_%d" % i
		root.visible = false
		add_child(root)

		var post := MeshInstance3D.new()
		post.mesh = _solar_post_mesh
		post.material_override = _solar_post_mat
		post.position = Vector3(0.0, 0.575, 0.0)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(post)

		var bulb_mat := StandardMaterial3D.new()
		bulb_mat.albedo_color = Color(0.95, 0.88, 0.72)
		bulb_mat.emission_enabled = true
		bulb_mat.emission = solar_light_color
		bulb_mat.emission_energy_multiplier = 0.0

		var head := MeshInstance3D.new()
		head.mesh = _solar_head_mesh
		head.material_override = bulb_mat
		head.position = Vector3(0.0, 1.18, 0.0)
		head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(head)

		var omni := OmniLight3D.new()
		omni.position = Vector3(0.0, 1.45, 0.0)
		omni.light_color = solar_light_color
		omni.light_energy = solar_light_energy
		omni.omni_range = solar_light_range
		omni.shadow_enabled = false
		omni.visible = false
		root.add_child(omni)

		_solar_nodes.append(root)
		_solar_lights.append(omni)
		_solar_bulb_mats.append(bulb_mat)


func _process(delta: float) -> void:
	if not enable_solar_lights or max_active_solar_lights <= 0:
		return
	_solar_timer -= delta
	if _solar_timer > 0.0:
		return
	_solar_timer = 1.0
	_ensure_solar_slots()

	var tracker := _get_tracker_node()
	var focus_z: float = tracker.global_position.z if is_instance_valid(tracker) else 0.0
	var night_now := _check_is_night()
	var spacing := maxf(solar_light_spacing, 80.0)
	var base_idx := maxi(1, int(round(focus_z / spacing)))

	if base_idx == _last_solar_idx and night_now == _last_solar_night:
		return
	_last_solar_idx = base_idx
	_last_solar_night = night_now

	for i in range(2):
		var node := _solar_nodes[i]
		var omni := _solar_lights[i]
		var mat := _solar_bulb_mats[i]
		var active := i < max_active_solar_lights
		if not active:
			node.visible = false
			omni.visible = false
			continue

		var idx := base_idx + i
		var wz := float(idx) * spacing
		var side := -1.0 if (idx % 2 == 0) else 1.0
		var road_pt := get_road_point(wz)
		var right_v := get_road_right(wz)
		var pos := road_pt + right_v * (side * (road_half_width + solar_light_edge_offset))
		pos.y = get_terrain_height(pos.x, pos.z)

		node.global_position = pos
		node.visible = true
		mat.emission = solar_light_color
		mat.emission_energy_multiplier = 2.8 if night_now else 0.0
		omni.light_color = solar_light_color
		omni.light_energy = solar_light_energy
		omni.omni_range = solar_light_range
		omni.visible = night_now


func _get_tracker_node() -> Node3D:
	var tree := get_tree()
	if tree == null:
		return null
	var p := tree.get_first_node_in_group("P") as Node3D
	if is_instance_valid(p):
		return p
	return tree.get_first_node_in_group("vehicle") as Node3D


func _find_day_night_cached() -> Node:
	if is_instance_valid(_day_night_node):
		return _day_night_node
	if _day_night_searched:
		return null
	_day_night_searched = true
	var root := get_tree().current_scene if get_tree() != null else null
	if root == null:
		return null
	var queue: Array[Node] = [root]
	var head := 0
	while head < queue.size():
		var n := queue[head]
		head += 1
		if n.has_method("is_night") or "time_of_day" in n:
			_day_night_node = n
			return n
		for ch in n.get_children():
			queue.append(ch)
	return null


func _check_is_night() -> bool:
	var dn := _find_day_night_cached()
	if is_instance_valid(dn):
		if dn.has_method("is_night"):
			return bool(dn.call("is_night"))
		if "time_of_day" in dn:
			var tod := float(dn.get("time_of_day"))
			if night_start_hour > night_end_hour:
				return tod >= night_start_hour or tod < night_end_hour
			return tod >= night_start_hour and tod < night_end_hour
	return false
