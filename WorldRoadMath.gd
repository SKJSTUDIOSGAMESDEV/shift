extends Node

# ==============================================================================
# WorldRoadMath.gd (v6 - Pure Math & Detection Autoload: /root/WorldRoadMath)
# Zero Physics | Zero Nodes | Zero _process() | Pre-built Chunk Friendly
# ==============================================================================

@export var world_seed: int = 104729

@export_group("Start Flat Floor (Spawn Safe Zone)")
@export var start_flat_radius: float = 110.0
@export var start_flat_blend: float = 120.0
@export var start_floor_height: float = 0.0

@export_group("Highway Curves (DBH Sweeping Desert Highway)")
@export var road_half_width: float = 11.5
@export var road_shoulder: float = 15.0
@export var curve_amplitude: float = 115.0
@export_range(0.3, 1.8) var curve_tightness: float = 0.72

@export_group("Highway Utaran-Chadan (DBH Smooth Hills)")
@export var road_hill_amplitude: float = 14.0
@export var road_hill_frequency: float = 0.0020

@export_group("Open-World Desert Plains (Drivable Dunes)")
@export var plains_blend_width: float = 36.0
@export var plains_amplitude: float = 3.6

@export_group("Distant Flat-Topped Mesas (DBH Red Rock Plateaus)")
@export var enable_mesas: bool = true
@export var mesa_start_distance: float = 95.0
@export var mesa_fade_width: float = 70.0
@export var mesa_height: float = 28.0
@export_range(0.05, 0.65) var mesa_rarity: float = 0.24

@export_group("Endless Natural Desert Hills")
@export var enable_natural_hills: bool = true
@export var terrain_hill_amplitude: float = 20.0
@export var terrain_mountain_amplitude: float = 42.0
@export var terrain_ridge_amplitude: float = 20.0
@export var terrain_detail_amplitude: float = 1.8
@export var terrain_road_flat_width: float = 28.0
@export var terrain_hill_full_width: float = 108.0
@export var terrain_mountain_start: float = 175.0
@export var terrain_mountain_blend: float = 160.0

var chunk_size: float = 128.0
var roadside_loot_interval: int = 3
var poi_road_side_offset: float = 24.0
var poi_flat_radius: float = 20.0
var poi_blend_width: float = 16.0
var offroad_poi_chance: float = 0.10

const MAX_ROADSIDE_CACHE: int = 128
const MAX_OFFROAD_CACHE: int = 256

var _road_noise := FastNoiseLite.new()
var _hill_noise := FastNoiseLite.new()
var _plains_noise := FastNoiseLite.new()
var _mesa_noise := FastNoiseLite.new()
var _macro_terrain_noise := FastNoiseLite.new()
var _mountain_terrain_noise := FastNoiseLite.new()
var _ridge_terrain_noise := FastNoiseLite.new()

var _origin_road_x: float = 0.0
var _origin_road_y: float = 0.0

var _roadside_poi_cache: Dictionary = {}
var _offroad_poi_cache: Dictionary = {}


func _ready() -> void:
	set_world_seed(world_seed)
	set_process(false)
	set_physics_process(false)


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

	_road_noise.seed = world_seed
	_road_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_noise.frequency = 0.0024 * curve_tightness
	_road_noise.fractal_octaves = 1

	_hill_noise.seed = world_seed + 3571
	_hill_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hill_noise.frequency = road_hill_frequency * 0.65
	_hill_noise.fractal_octaves = 1

	_plains_noise.seed = world_seed + 7919
	_plains_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_plains_noise.frequency = 0.0045
	_plains_noise.fractal_octaves = 1

	_mesa_noise.seed = world_seed + 15485
	_mesa_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mesa_noise.frequency = 0.0022
	_mesa_noise.fractal_octaves = 1

	_macro_terrain_noise.seed = world_seed + 61001
	_macro_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_macro_terrain_noise.frequency = 0.00165
	_macro_terrain_noise.fractal_octaves = 2
	_macro_terrain_noise.fractal_lacunarity = 2.0
	_macro_terrain_noise.fractal_gain = 0.48

	_mountain_terrain_noise.seed = world_seed + 61013
	_mountain_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mountain_terrain_noise.frequency = 0.0034
	_mountain_terrain_noise.fractal_octaves = 1

	_ridge_terrain_noise.seed = world_seed + 61027
	_ridge_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_ridge_terrain_noise.frequency = 0.0052
	_ridge_terrain_noise.fractal_octaves = 1

	_origin_road_x = _raw_road_x(0.0)
	_origin_road_y = _raw_road_y(0.0)


func _trim_cache(cache: Dictionary, max_size: int) -> void:
	if cache.size() < max_size:
		return
	var to_remove := max_size >> 1
	var keys := cache.keys()
	for i in range(mini(to_remove, keys.size())):
		cache.erase(keys[i])


func _get_start_blend(radial_dist: float) -> float:
	if start_flat_radius <= 0.0:
		return 1.0
	return smoothstep(start_flat_radius, start_flat_radius + maxf(start_flat_blend, 1.0), radial_dist)


func get_cliff_side(wz: float) -> float:
	return 1.0 if sin(wz * 0.0028 + float(world_seed % 17)) >= 0.0 else -1.0


func _raw_road_x(wz: float) -> float:
	var f: float = curve_tightness
	var big_bend: float = sin(wz * 0.0038 * f) * curve_amplitude
	var s_bend: float = sin(wz * 0.0092 * f + 0.85) * (curve_amplitude * 0.34)
	var rand_bend: float = _road_noise.get_noise_1d(wz) * (curve_amplitude * 0.78)
	return big_bend + s_bend + rand_bend


func _raw_road_y(wz: float) -> float:
	var f: float = road_hill_frequency
	var big_hill: float = sin(wz * f) * road_hill_amplitude
	var rand_hill: float = _hill_noise.get_noise_1d(wz) * (road_hill_amplitude * 0.78)
	return big_hill + rand_hill


func get_road_x(wz: float) -> float:
	var st := _get_start_blend(absf(wz))
	return (_raw_road_x(wz) - _origin_road_x) * st


func get_road_y(wz: float) -> float:
	var st := _get_start_blend(absf(wz))
	return lerpf(start_floor_height, start_floor_height + (_raw_road_y(wz) - _origin_road_y), st)


func get_road_point(wz: float) -> Vector3:
	return Vector3(get_road_x(wz), get_road_y(wz), wz)


func get_road_tangent(wz: float) -> Vector3:
	var p1 := get_road_point(wz - 2.0)
	var p2 := get_road_point(wz + 2.0)
	return (p2 - p1).normalized()


func get_road_right(wz: float) -> Vector3:
	var t := get_road_tangent(wz)
	return Vector3(t.z, 0.0, -t.x).normalized()


func _get_perp_road_info(wx: float, wz: float) -> Vector2:
	var best_z := wz
	var best_d2 := INF
	for step_i in range(-4, 5):
		var cz := wz + float(step_i) * 18.0
		var rx := get_road_x(cz)
		var dx := wx - rx
		var dz := wz - cz
		var d2 := dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best_z = cz
	var rx0 := get_road_x(best_z)
	var dx0 := wx - rx0
	var slope := (get_road_x(best_z + 2.0) - get_road_x(best_z - 2.0)) * 0.25
	var denom := 1.0 + slope * slope
	var closest_z := clampf(best_z + (dx0 * slope) / denom, best_z - 24.0, best_z + 24.0)
	var rx1 := get_road_x(closest_z)
	var dx1 := wx - rx1
	var dz1 := wz - closest_z
	return Vector2(sqrt(dx1 * dx1 + dz1 * dz1), closest_z)


func world_to_chunk(wx: float, wz: float) -> Vector2i:
	return Vector2i(
		int(floor(wx / chunk_size)),
		int(floor(wz / chunk_size))
	)


func get_road_chunk_x(cz: int) -> int:
	var center_z: float = (float(cz) + 0.5) * chunk_size
	return int(floor(get_road_x(center_z) / chunk_size))


func _hash_int(a: int, b: int) -> int:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (world_seed * 83492791)
	h = ((h >> 16) ^ h) * 0x45d9f3b
	h = (h >> 16) ^ h
	return absi(h)


func get_roadside_poi(cz: int) -> Dictionary:
	if roadside_loot_interval <= 0:
		return { "valid": false }
	if _roadside_poi_cache.has(cz):
		return _roadside_poi_cache[cz]

	var data := { "valid": false }
	var pz: float = (float(cz) + 0.5) * chunk_size
	if cz != 0 and absf(pz) > (start_flat_radius + 25.0) and (absi(cz) % roadside_loot_interval == 0):
		var h: int = _hash_int(cz, 9137)
		var side: float = -1.0 if (h % 2 == 0) else 1.0

		var road_pt: Vector3 = get_road_point(pz)
		var right_v: Vector3 = get_road_right(pz)
		var offset_dist: float = road_half_width + poi_road_side_offset
		var poi_pos: Vector3 = road_pt + right_v * (side * offset_dist)
		poi_pos.y = road_pt.y

		var to_road: Vector3 = -right_v * side
		var yaw: float = atan2(to_road.x, to_road.z)
		var owner_cx: int = int(floor(poi_pos.x / chunk_size))

		data = {
			"valid": true,
			"pos": poi_pos,
			"yaw": yaw,
			"owner_cx": owner_cx,
			"owner_cz": cz,
			"side": side,
			"variant_hash": h >> 3,
			"flat_radius": poi_flat_radius
		}

	_trim_cache(_roadside_poi_cache, MAX_ROADSIDE_CACHE)
	_roadside_poi_cache[cz] = data
	return data


func get_offroad_poi(cx: int, cz: int) -> Dictionary:
	if offroad_poi_chance <= 0.0:
		return { "valid": false }
	var key := Vector2i(cx, cz)
	if _offroad_poi_cache.has(key):
		return _offroad_poi_cache[key]

	var data := { "valid": false }
	if not (cx == 0 and cz == 0):
		var center_x: float = (float(cx) + 0.5) * chunk_size
		var center_z: float = (float(cz) + 0.5) * chunk_size
		if (center_x * center_x + center_z * center_z) > pow(start_flat_radius + 40.0, 2.0):
			var dist_from_road: float = _get_perp_road_info(center_x, center_z).x
			var safe_road_gap: float = road_half_width + road_shoulder + poi_road_side_offset + poi_flat_radius + 16.0
			if dist_from_road > safe_road_gap:
				var h: int = _hash_int(cx, cz)
				if (float(h % 1000) / 1000.0) < offroad_poi_chance:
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

	_trim_cache(_offroad_poi_cache, MAX_OFFROAD_CACHE)
	_offroad_poi_cache[key] = data
	return data


func _get_base_terrain_height(wx: float, wz: float) -> float:
	var info: Vector2 = _get_perp_road_info(wx, wz)
	var dist: float = info.x
	var road_z: float = info.y
	var h: float = get_road_y(road_z)

	var road_lock_width := road_half_width + 4.5
	if dist <= road_lock_width:
		var road_exact_y := get_road_y(wz)
		var edge_t := smoothstep(road_half_width + 0.5, road_lock_width, dist)
		return lerpf(road_exact_y, h, edge_t)

	if enable_natural_hills:
		if dist > terrain_road_flat_width:
			var hill_t: float = smoothstep(terrain_road_flat_width, terrain_hill_full_width, dist)
			var macro_n: float = _macro_terrain_noise.get_noise_2d(wx, wz)
			var natural_height: float = macro_n * terrain_hill_amplitude

			if dist > terrain_mountain_start:
				var mid_n: float = _mountain_terrain_noise.get_noise_2d(wx, wz)
				var ridge_n: float = _ridge_terrain_noise.get_noise_2d(wx, wz)
				var ridge_shape: float = 1.0 - absf(ridge_n)
				ridge_shape *= ridge_shape
				var mountain_mask: float = smoothstep(terrain_mountain_start, terrain_mountain_start + terrain_mountain_blend, dist)
				var mountain_mass: float = maxf(0.0, mid_n + macro_n * 0.42 + 0.12)
				natural_height += (mountain_mass * terrain_mountain_amplitude + ridge_shape * terrain_ridge_amplitude) * mountain_mask

			h += natural_height * hill_t
	else:
		var plains_t: float = smoothstep(road_half_width + road_shoulder, road_half_width + road_shoulder + plains_blend_width, dist)
		if plains_t > 0.001:
			h += _plains_noise.get_noise_2d(wx, wz) * plains_amplitude * plains_t

	if enable_mesas and dist > mesa_start_distance:
		var mn: float = _mesa_noise.get_noise_2d(wx, wz)
		if mn > mesa_rarity:
			var mesa_dist_t: float = smoothstep(mesa_start_distance, mesa_start_distance + mesa_fade_width, dist)
			var plateau: float = smoothstep(mesa_rarity, mesa_rarity + 0.18, mn)
			h += plateau * mesa_height * mesa_dist_t

	var st: float = _get_start_blend(sqrt(wx * wx + wz * wz))
	var road_blend := 1.0 - smoothstep(road_half_width, road_half_width + 5.0, dist)
	var eff_st := maxf(st, road_blend)
	return lerpf(start_floor_height, h, eff_st)


func get_terrain_height(wx: float, wz: float) -> float:
	var h: float = _get_base_terrain_height(wx, wz)
	var blend_w: float = maxf(poi_blend_width, 4.0)
	var coord: Vector2i = world_to_chunk(wx, wz)

	if roadside_loot_interval > 0:
		for dz in range(-1, 2):
			var r_poi: Dictionary = get_roadside_poi(coord.y + dz)
			if r_poi.valid:
				var p: Vector3 = r_poi.pos
				var fr: float = float(r_poi.flat_radius)
				var max_r: float = fr + blend_w
				var dx: float = wx - p.x
				var dz_d: float = wz - p.z
				var d2: float = dx * dx + dz_d * dz_d
				if d2 < max_r * max_r:
					var t: float = 1.0 - smoothstep(fr, max_r, sqrt(d2))
					h = lerpf(h, p.y, t)

	if offroad_poi_chance > 0.0:
		for dz2 in range(-1, 2):
			for dx2 in range(-1, 2):
				var o_poi: Dictionary = get_offroad_poi(coord.x + dx2, coord.y + dz2)
				if o_poi.valid:
					var p2: Vector3 = o_poi.pos
					var fr2: float = float(o_poi.flat_radius)
					var max_r2: float = fr2 + blend_w
					var dx_o: float = wx - p2.x
					var dz_o: float = wz - p2.z
					var d2_o: float = dx_o * dx_o + dz_o * dz_o
					if d2_o < max_r2 * max_r2:
						var t2: float = 1.0 - smoothstep(fr2, max_r2, sqrt(d2_o))
						h = lerpf(h, p2.y, t2)

	return h


func get_terrain_normal(wx: float, wz: float) -> Vector3:
	var eps := 1.5
	var hL := get_terrain_height(wx - eps, wz)
	var hR := get_terrain_height(wx + eps, wz)
	var hD := get_terrain_height(wx, wz - eps)
	var hU := get_terrain_height(wx, wz + eps)
	return Vector3(hL - hR, 2.0 * eps, hD - hU).normalized()


func get_signed_road_distance(wx: float, wz: float) -> float:
	var info := _get_perp_road_info(wx, wz)
	var closest_z := info.y
	var rx := get_road_x(closest_z)
	var right_v := get_road_right(closest_z)
	var delta := Vector3(wx - rx, 0.0, wz - closest_z)
	var sign_v := 1.0 if delta.dot(right_v) >= 0.0 else -1.0
	return info.x * sign_v


func is_on_road(wx: float, wz: float, extra_margin: float = 3.0) -> bool:
	var info := _get_perp_road_info(wx, wz)
	return info.x <= (road_half_width + extra_margin)


func is_in_poi_zone(wx: float, wz: float, extra_margin: float = 4.0) -> bool:
	var coord: Vector2i = world_to_chunk(wx, wz)

	if roadside_loot_interval > 0:
		for dz in range(-1, 2):
			var r_poi: Dictionary = get_roadside_poi(coord.y + dz)
			if r_poi.valid:
				var p: Vector3 = r_poi.pos
				var lim: float = float(r_poi.flat_radius) + extra_margin
				var dx: float = wx - p.x
				var dz_d: float = wz - p.z
				if (dx * dx + dz_d * dz_d) <= (lim * lim):
					return true

	if offroad_poi_chance > 0.0:
		for dz2 in range(-1, 2):
			for dx2 in range(-1, 2):
				var o_poi: Dictionary = get_offroad_poi(coord.x + dx2, coord.y + dz2)
				if o_poi.valid:
					var p2: Vector3 = o_poi.pos
					var lim2: float = float(o_poi.flat_radius) + extra_margin
					var dx_o: float = wx - p2.x
					var dz_o: float = wz - p2.z
					if (dx_o * dx_o + dz_o * dz_o) <= (lim2 * lim2):
						return true

	return false
