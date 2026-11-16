extends Node

@export var world_seed: int = 104729

@export_group("Highway Curves (Zyada Ghumavdaar)")
@export var road_half_width: float = 5.2          # ~10.4m chauda desert highway
@export var road_shoulder: float = 8.5            # Road ke dono taraf flat dirt shoulder
@export var curve_amplitude: float = 95.0         # Mod kitna door left/right jayega (80 = medium, 110 = extreme)
@export_range(0.5, 1.8) var curve_tightness: float = 1.1  # Jitna badhayenge, utne jaldi aur sharp S-bends aayenge

@export_group("Highway Utaran-Chadan (Hills)")
@export var road_hill_amplitude: float = 14.0     # Chadhayi/utrayi ki unchai
@export var road_hill_frequency: float = 0.0095   # Kitni jaldi utaran-chadan aayega

@export_group("Open-World Desert Plains (Drivable)")
@export var plains_blend_width: float = 32.0
@export var plains_amplitude: float = 3.5

@export_group("Distant Flat-Topped Mesas (Door ke Pahad)")
@export var mesa_start_distance: float = 85.0
@export var mesa_fade_width: float = 75.0
@export var mesa_height: float = 16.0
@export var mesa_rarity: float = 0.24

# LiveWorldGenerator se auto-sync hone wale settings
var chunk_size: float = 140.0
var roadside_loot_interval: int = 4
var poi_road_side_offset: float = 22.0
var poi_flat_radius: float = 18.0
var poi_blend_width: float = 16.0
var offroad_poi_chance: float = 0.22

var _road_noise := FastNoiseLite.new()
var _hill_noise := FastNoiseLite.new()
var _plains_noise := FastNoiseLite.new()
var _mesa_noise := FastNoiseLite.new()

var _origin_road_x: float = 0.0
var _origin_road_y: float = 0.0

var _roadside_poi_cache: Dictionary = {}
var _offroad_poi_cache: Dictionary = {}

func _ready() -> void:
	set_world_seed(world_seed)

func configure_world(
	p_chunk_size: float,
	p_roadside_interval: int,
	p_poi_road_offset: float,
	p_poi_flat_radius: float,
	p_offroad_poi_chance: float
) -> void:
	chunk_size = p_chunk_size
	roadside_loot_interval = p_roadside_interval
	poi_road_side_offset = p_poi_road_offset
	poi_flat_radius = p_poi_flat_radius
	offroad_poi_chance = p_offroad_poi_chance
	_roadside_poi_cache.clear()
	_offroad_poi_cache.clear()

func set_world_seed(new_seed: int) -> void:
	world_seed = new_seed
	_roadside_poi_cache.clear()
	_offroad_poi_cache.clear()

	# Fast desert canyon/highway turns
	_road_noise.seed = world_seed
	_road_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_noise.frequency = 0.0036 * curve_tightness
	_road_noise.fractal_octaves = 2

	_hill_noise.seed = world_seed + 3571
	_hill_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hill_noise.frequency = road_hill_frequency * 0.55
	_hill_noise.fractal_octaves = 2

	_plains_noise.seed = world_seed + 7919
	_plains_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_plains_noise.frequency = 0.0052
	_plains_noise.fractal_octaves = 2

	_mesa_noise.seed = world_seed + 15485
	_mesa_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mesa_noise.frequency = 0.0022
	_mesa_noise.fractal_octaves = 2

	_origin_road_x = 0.0
	_origin_road_y = 0.0
	_origin_road_x = _raw_road_x(0.0)
	_origin_road_y = _raw_road_y(0.0)

func _raw_road_x(wz: float) -> float:
	var f: float = curve_tightness
	# 1. Bade sweeping curves
	var big_bend: float = sin(wz * 0.0052 * f) * curve_amplitude
	# 2. Lagatar aane wale tight S-bends (steering bar-bar ghumani padegi)
	var s_bend: float = sin(wz * 0.0145 * f + 0.85) * (curve_amplitude * 0.45)
	# 3. Unpredictable sharp desert turns
	var rand_bend: float = _road_noise.get_noise_1d(wz) * (curve_amplitude * 1.25)
	return big_bend + s_bend + rand_bend

func _raw_road_y(wz: float) -> float:
	var f: float = road_hill_frequency
	var big_hill: float = sin(wz * f) * road_hill_amplitude
	var rand_hill: float = _hill_noise.get_noise_1d(wz) * (road_hill_amplitude * 0.85)
	var mid_roll: float = sin(wz * (f * 2.1) + 1.2) * (road_hill_amplitude * 0.28)
	return big_hill + rand_hill + mid_roll

func get_road_x(wz: float) -> float:
	return _raw_road_x(wz) - _origin_road_x

func get_road_y(wz: float) -> float:
	return _raw_road_y(wz) - _origin_road_y

func get_road_point(wz: float) -> Vector3:
	return Vector3(get_road_x(wz), get_road_y(wz), wz)

func get_road_tangent(wz: float) -> Vector3:
	var p1 := get_road_point(wz - 1.5)
	var p2 := get_road_point(wz + 1.5)
	return (p2 - p1).normalized()

func get_road_right(wz: float) -> Vector3:
	var t := get_road_tangent(wz)
	return Vector3(t.z, 0.0, -t.x).normalized()

# Sharp mod par road se exact 90-degree (perpendicular) doori nikalne ke liye
func _get_perp_road_info(wx: float, wz: float) -> Vector2:
	var rx: float = get_road_x(wz)
	var dx: float = wx - rx
	var m: float = (get_road_x(wz + 1.5) - get_road_x(wz - 1.5)) / 3.0
	var inv_len_sq: float = 1.0 / (1.0 + m * m)
	var perp_dist: float = absf(dx) * sqrt(inv_len_sq)
	var proj_z: float = wz + clampf(dx * m * inv_len_sq, -28.0, 28.0)
	return Vector2(perp_dist, proj_z)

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

# ==========================================
# DETERMINISTIC POI DATA (ROADSIDE + OFF-ROAD)
# ==========================================
func get_roadside_poi(cz: int) -> Dictionary:
	if _roadside_poi_cache.has(cz):
		return _roadside_poi_cache[cz]

	var data := { "valid": false }
	if roadside_loot_interval > 0 and cz != 0 and (absi(cz) % roadside_loot_interval == 0):
		var pz: float = float(cz) * chunk_size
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

# ==========================================
# 3-ZONE OPEN-WORLD DESERT TERRAIN HEIGHT
# ==========================================
func _get_base_terrain_height(wx: float, wz: float) -> float:
	var info: Vector2 = _get_perp_road_info(wx, wz)
	var dist: float = info.x
	var ry: float = get_road_y(info.y)
	var flat_limit: float = road_half_width + road_shoulder

	# Zone 1: Sharp curve par bhi poori chaudai mein flat shoulder rahega
	if dist <= flat_limit:
		return ry

	# Zone 2: Wide open drivable desert plains
	var plains_t: float = smoothstep(flat_limit, flat_limit + plains_blend_width, dist)
	var soft_dune: float = _plains_noise.get_noise_2d(wx, wz) * plains_amplitude
	var h: float = ry + (soft_dune * plains_t)

	# Zone 3: Distant flat-topped desert mesas (road se 85m+ door)
	if dist > mesa_start_distance:
		var mesa_mask: float = smoothstep(mesa_start_distance, mesa_start_distance + mesa_fade_width, dist)
		var raw_m: float = _mesa_noise.get_noise_2d(wx, wz)
		var plateau: float = smoothstep(mesa_rarity, mesa_rarity + 0.24, raw_m)
		var top_detail: float = _plains_noise.get_noise_2d(wx * 1.8, wz * 1.8) * 1.2
		h += (plateau * mesa_height + plateau * top_detail) * mesa_mask

	return h

func get_terrain_height(wx: float, wz: float) -> float:
	var h: float = _get_base_terrain_height(wx, wz)
	var coord: Vector2i = world_to_chunk(wx, wz)

	var r_poi: Dictionary = get_roadside_poi(coord.y)
	if r_poi.valid:
		var p: Vector3 = r_poi.pos
		var d: float = Vector2(wx - p.x, wz - p.z).length()
		var fr: float = r_poi.flat_radius
		if d < fr + poi_blend_width:
			if d <= fr:
				return p.y
			var bt: float = smoothstep(fr, fr + poi_blend_width, d)
			h = lerpf(p.y, h, bt)

	var o_poi: Dictionary = get_offroad_poi(coord.x, coord.y)
	if o_poi.valid:
		var p2: Vector3 = o_poi.pos
		var d2: float = Vector2(wx - p2.x, wz - p2.z).length()
		var fr2: float = o_poi.flat_radius
		if d2 < fr2 + poi_blend_width:
			if d2 <= fr2:
				return p2.y
			var bt2: float = smoothstep(fr2, fr2 + poi_blend_width, d2)
			h = lerpf(p2.y, h, bt2)

	return h

func get_terrain_normal(wx: float, wz: float) -> Vector3:
	const EPS: float = 2.0
	var hl: float = get_terrain_height(wx - EPS, wz)
	var hr: float = get_terrain_height(wx + EPS, wz)
	var hd: float = get_terrain_height(wx, wz - EPS)
	var hu: float = get_terrain_height(wx, wz + EPS)
	return Vector3(hl - hr, 2.0 * EPS, hd - hu).normalized()

func is_on_road(wx: float, wz: float, extra_margin: float = 3.0) -> bool:
	return _get_perp_road_info(wx, wz).x <= (road_half_width + extra_margin)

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
