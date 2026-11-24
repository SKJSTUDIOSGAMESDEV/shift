extends Node

@export var world_seed: int = 104729

@export_group("Start Flat Floor (Spawn Safe Zone)")
@export var start_flat_radius: float = 110.0          # Starting area bilkul flat floor (m)
@export var start_flat_blend: float = 140.0           # Flat floor se hills tak smooth transition (m)
@export var start_floor_height: float = 0.0

@export_group("Highway Curves (Smooth Desert Highway)")
@export var road_half_width: float = 5.2              # ~10.4m chauda desert highway
@export var road_shoulder: float = 8.5                # Road ke dono taraf flat dirt shoulder
@export var curve_amplitude: float = 85.0             # Mod kitna door left/right jayega
@export_range(0.3, 1.8) var curve_tightness: float = 0.65

@export_group("Highway Utaran-Chadan (DBH Smooth Hills)")
@export var road_hill_amplitude: float = 16.0         # Hills ki unchai
@export var road_hill_frequency: float = 0.0024       # Kam value = hills door-door aur smooth aayenge

@export_group("Indian Death Road Potholes & Off-Road Gadhe")
@export var enable_bumps_and_pits: bool = true
@export var road_bump_amplitude: float = 0.24         # Poore road par tooti sadak ka ubad-khabad
@export var pothole_depth: float = 0.26               # Chhote gadhon ki gehrai (0.20 - 0.35 best for Van)
@export var pothole_frequency: float = 0.22           # High = har kuch meter par chhote gadhe
@export_range(0.05, 0.70) var pothole_rarity: float = 0.26  # Kam = zyada gadhe (death road feel)
@export var desert_ubad_khabad: float = 1.85          # Off-road desert ka uneven bumpy feel
@export var desert_pit_depth: float = 3.2             # Off-road desert ke gehre gadhe (craters)
@export var desert_pit_frequency: float = 0.028       # Gadhon ka size (0.02 = bade, 0.04 = chhote)
@export_range(0.1, 0.75) var desert_pit_rarity: float = 0.36 # Kam = desert mein zyada gadhe

@export_group("Open-World Desert Plains (Drivable)")
@export var plains_blend_width: float = 34.0
@export var plains_amplitude: float = 3.2

@export_group("Distant Flat-Topped Mesas (Door ke Pahad)")
@export var mesa_start_distance: float = 85.0
@export var mesa_fade_width: float = 75.0
@export var mesa_height: float = 16.0
@export var mesa_rarity: float = 0.24

@export_group("Inbuilt Roadside Street Lights (Optimized)")
@export var enable_roadside_lights: bool = true
@export var light_pole_spacing: float = 220.0         # Bahut door-door ek-ek pole (meters)
@export var light_pole_edge_offset: float = 1.35      # Road ke kinare se bahar ki doori
@export var max_active_night_lights: int = 2          # Mobile GPU lock: sirf sabse paas wale 2 poles light denge
@export var light_range: float = 28.0
@export var light_energy: float = 3.4
@export var light_color: Color = Color(1.0, 0.76, 0.42) # Realistic warm highway streetlight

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
var _road_pit_noise := FastNoiseLite.new()
var _rough_noise := FastNoiseLite.new()
var _pit_noise := FastNoiseLite.new()

var _origin_road_x: float = 0.0
var _origin_road_y: float = 0.0

var _roadside_poi_cache: Dictionary = {}
var _offroad_poi_cache: Dictionary = {}

# Inbuilt Light Pole Pool & Shared Meshes (Zero memory leak, fast mobile batching)
var _light_poles: Dictionary = {}                     # { pole_idx: Dictionary }
var _pole_mesh: CylinderMesh = null
var _arm_mesh: BoxMesh = null
var _head_mesh: BoxMesh = null
var _bulb_mesh: BoxMesh = null
var _pole_shape: CylinderShape3D = null
var _pole_mat: StandardMaterial3D = null
var _bulb_mat: StandardMaterial3D = null
var _light_update_timer: float = 0.0
var _day_night_node: Node = null
var _sun_node: DirectionalLight3D = null


func _ready() -> void:
	set_world_seed(world_seed)
	if enable_roadside_lights:
		_init_shared_light_assets()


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
	_clear_all_light_poles()


func set_world_seed(new_seed: int) -> void:
	world_seed = new_seed
	_roadside_poi_cache.clear()
	_offroad_poi_cache.clear()
	_clear_all_light_poles()

	_road_noise.seed = world_seed
	_road_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_noise.frequency = 0.0026 * curve_tightness
	_road_noise.fractal_octaves = 2

	# Long-wavelength smooth hills (DBH style)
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

	# Indian Death Road small potholes & broken tarmac noise
	_road_pit_noise.seed = world_seed + 22473
	_road_pit_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_road_pit_noise.frequency = pothole_frequency
	_road_pit_noise.fractal_octaves = 2

	# Desert off-road ubad-khabad bumps
	_rough_noise.seed = world_seed + 31337
	_rough_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_rough_noise.frequency = 0.022
	_rough_noise.fractal_octaves = 2

	# Desert craters / gadhe
	_pit_noise.seed = world_seed + 44917
	_pit_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_pit_noise.frequency = desert_pit_frequency
	_pit_noise.fractal_octaves = 1

	_origin_road_x = 0.0
	_origin_road_y = 0.0
	_origin_road_x = _raw_road_x(0.0)
	_origin_road_y = _raw_road_y(0.0)


func _get_start_blend(radial_dist: float) -> float:
	if start_flat_radius <= 0.0:
		return 1.0
	return smoothstep(start_flat_radius, start_flat_radius + maxf(start_flat_blend, 1.0), radial_dist)


func _raw_road_x(wz: float) -> float:
	var f: float = curve_tightness
	var big_bend: float = sin(wz * 0.0042 * f) * curve_amplitude
	var s_bend: float = sin(wz * 0.0105 * f + 0.85) * (curve_amplitude * 0.32)
	var rand_bend: float = _road_noise.get_noise_1d(wz) * (curve_amplitude * 0.95)
	return big_bend + s_bend + rand_bend


func _raw_road_y(wz: float) -> float:
	var f: float = road_hill_frequency
	var big_hill: float = sin(wz * f) * road_hill_amplitude
	var rand_hill: float = _hill_noise.get_noise_1d(wz) * (road_hill_amplitude * 0.85)
	var gentle_roll: float = sin(wz * (f * 1.45) + 1.2) * (road_hill_amplitude * 0.14)
	var y: float = big_hill + rand_hill + gentle_roll

	# Indian Death Road: poore road par chhote-chhote lagataar gadhe + broken asphalt bumps
	if enable_bumps_and_pits:
		# 1. Broken road surface micro-undulations (suspension constant rattle)
		var washboard: float = sin(wz * 0.42) * (road_bump_amplitude * 0.35) + cos(wz * 0.95 + 0.7) * (road_bump_amplitude * 0.22)

		# 2. Chhote-chhote potholes (2 overlapping noise layers taaki har kuch meter par gadhe aayein)
		var n1: float = _road_pit_noise.get_noise_1d(wz)
		var n2: float = _road_pit_noise.get_noise_1d(wz * 2.15 + 311.0)

		var pit1: float = smoothstep(pothole_rarity, pothole_rarity + 0.24, n1)
		var pit2: float = smoothstep(pothole_rarity + 0.05, pothole_rarity + 0.28, n2)
		var small_potholes: float = maxf(pit1, pit2 * 0.82) * pothole_depth

		y += washboard + (n1 * road_bump_amplitude * 0.43) - small_potholes

	return y


func get_road_x(wz: float) -> float:
	var raw_x: float = _raw_road_x(wz) - _origin_road_x
	if start_flat_radius > 0.0:
		var t: float = smoothstep(start_flat_radius * 0.5, start_flat_radius + maxf(start_flat_blend * 0.6, 1.0), absf(wz))
		return raw_x * t
	return raw_x


func get_road_y(wz: float) -> float:
	var rx: float = get_road_x(wz)
	var raw_y: float = _raw_road_y(wz) - _origin_road_y
	var st: float = _get_start_blend(Vector2(rx, wz).length())
	return lerpf(start_floor_height, raw_y, st)


func get_road_point(wz: float) -> Vector3:
	return Vector3(get_road_x(wz), get_road_y(wz), wz)


func get_road_tangent(wz: float) -> Vector3:
	var p1 := get_road_point(wz - 1.5)
	var p2 := get_road_point(wz + 1.5)
	return (p2 - p1).normalized()


func get_road_right(wz: float) -> Vector3:
	var t := get_road_tangent(wz)
	return Vector3(t.z, 0.0, -t.x).normalized()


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


# ==========================================
# 3-ZONE OPEN-WORLD DESERT TERRAIN + UBAD-KHABAD & GADHE
# ==========================================

func _get_base_terrain_height(wx: float, wz: float) -> float:
	var info: Vector2 = _get_perp_road_info(wx, wz)
	var dist: float = info.x
	var ry_raw: float = _raw_road_y(info.y) - _origin_road_y
	var flat_limit: float = road_half_width + road_shoulder
	var h: float = ry_raw

	# Road ke toote kinare (broken edge) + off-road desert gadhe
	if enable_bumps_and_pits and dist > (road_half_width + 0.6):
		# Road ke bilkul kinare (edge) par chhote broken-road drops
		var edge_t: float = smoothstep(road_half_width + 0.6, road_half_width + 3.2, dist)
		var offroad_t: float = smoothstep(road_half_width + 2.5, flat_limit + 12.0, dist)

		var edge_pothole: float = smoothstep(0.15, 0.55, _road_pit_noise.get_noise_2d(wx * 1.4, wz * 1.4)) * (pothole_depth * 1.35)
		h -= edge_pothole * edge_t * (1.0 - offroad_t)

		# 1. Ubad-khabad bumpy ground
		var rough_h: float = _rough_noise.get_noise_2d(wx, wz) * desert_ubad_khabad

		# 2. Bowl-shaped desert gadhe / craters (neeche dhasne wale)
		var pit_raw: float = _pit_noise.get_noise_2d(wx, wz)
		var pit_mask: float = smoothstep(desert_pit_rarity, desert_pit_rarity + 0.34, pit_raw)
		var pit_drop: float = pit_mask * desert_pit_depth

		h += (rough_h - pit_drop) * offroad_t

	# Zone 2: Wide open drivable desert plains
	if dist > flat_limit:
		var plains_t: float = smoothstep(flat_limit, flat_limit + plains_blend_width, dist)
		var soft_dune: float = _plains_noise.get_noise_2d(wx, wz) * plains_amplitude
		h += soft_dune * plains_t

		# Zone 3: Distant flat-topped desert mesas (road se 85m+ door)
		if dist > mesa_start_distance:
			var mesa_mask: float = smoothstep(mesa_start_distance, mesa_start_distance + mesa_fade_width, dist)
			var raw_m: float = _mesa_noise.get_noise_2d(wx, wz)
			var plateau: float = smoothstep(mesa_rarity, mesa_rarity + 0.24, raw_m)
			var top_detail: float = _plains_noise.get_noise_2d(wx * 1.8, wz * 1.8) * 1.2
			h += (plateau * mesa_height + plateau * top_detail) * mesa_mask

	# Start flat zone blend (Spawn area bilkul flat aur safe rahega)
	var st: float = _get_start_blend(Vector2(wx, wz).length())
	return lerpf(start_floor_height, h, st)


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


# ==========================================
# INBUILT ROADSIDE LIGHT POLES (NIGHT-ONLY + MOBILE OPTIMIZED)
# ==========================================

func _init_shared_light_assets() -> void:
	if _pole_mesh != null:
		return

	_pole_mesh = CylinderMesh.new()
	_pole_mesh.top_radius = 0.065
	_pole_mesh.bottom_radius = 0.11
	_pole_mesh.height = 6.8
	_pole_mesh.radial_segments = 6 # Ultra low-poly for mobile FPS

	_arm_mesh = BoxMesh.new()
	_arm_mesh.size = Vector3(1.65, 0.07, 0.07)

	_head_mesh = BoxMesh.new()
	_head_mesh.size = Vector3(0.46, 0.11, 0.22)

	_bulb_mesh = BoxMesh.new()
	_bulb_mesh.size = Vector3(0.36, 0.04, 0.15)

	_pole_shape = CylinderShape3D.new()
	_pole_shape.radius = 0.12
	_pole_shape.height = 6.8

	_pole_mat = StandardMaterial3D.new()
	_pole_mat.albedo_color = Color(0.24, 0.25, 0.27)
	_pole_mat.roughness = 0.78
	_pole_mat.metallic = 0.45

	_bulb_mat = StandardMaterial3D.new()
	_bulb_mat.albedo_color = Color(0.95, 0.88, 0.75)
	_bulb_mat.emission_enabled = true
	_bulb_mat.emission = light_color
	_bulb_mat.emission_energy_multiplier = 0.0


func _clear_all_light_poles() -> void:
	for idx in _light_poles.keys():
		var entry: Dictionary = _light_poles[idx]
		var root_node = entry.get("root")
		if is_instance_valid(root_node):
			root_node.queue_free()
	_light_poles.clear()


func _process(delta: float) -> void:
	if not enable_roadside_lights or light_pole_spacing < 20.0:
		return

	# 4 Hz update: near-zero CPU cost while streaming poles smoothly
	_light_update_timer -= delta
	if _light_update_timer > 0.0:
		return
	_light_update_timer = 0.25

	if _pole_mesh == null:
		_init_shared_light_assets()

	var tracker := _get_tracker_node()
	var focus_z: float = tracker.global_position.z if is_instance_valid(tracker) else 0.0
	var focus_pos: Vector3 = tracker.global_position if is_instance_valid(tracker) else Vector3.ZERO

	var min_idx: int = floori((focus_z - 150.0) / light_pole_spacing)
	var max_idx: int = ceili((focus_z + 320.0) / light_pole_spacing)

	# 1. Door peeche chhoote poles delete karo
	for idx in _light_poles.keys():
		if idx < min_idx or idx > max_idx:
			var old_root = _light_poles[idx].get("root")
			if is_instance_valid(old_root):
				old_root.queue_free()
			_light_poles.erase(idx)

	# 2. Aage wale poles spawn karo (start flat safe zone ke bahar)
	for idx in range(min_idx, max_idx + 1):
		if idx == 0 or _light_poles.has(idx):
			continue
		var wz: float = float(idx) * light_pole_spacing
		if absf(wz) <= (start_flat_radius + 25.0):
			continue
		_light_poles[idx] = _spawn_light_pole(idx, wz)

	# 3. Night check + Light Pooling (sirf sabse paas wale poles ki SpotLight ON hogi)
	var night_now := _check_is_night()
	if _bulb_mat != null:
		_bulb_mat.emission = light_color
		_bulb_mat.emission_energy_multiplier = 3.2 if night_now else 0.0

	var nearest_list: Array[Dictionary] = []
	for idx in _light_poles.keys():
		var entry: Dictionary = _light_poles[idx]
		var spot: SpotLight3D = entry.get("spot") as SpotLight3D
		if not is_instance_valid(spot):
			continue
		if not night_now:
			spot.visible = false
			continue
		var root_n: Node3D = entry.get("root") as Node3D
		var d_sq: float = root_n.global_position.distance_squared_to(focus_pos)
		if d_sq <= (190.0 * 190.0):
			nearest_list.append({ "d_sq": d_sq, "spot": spot })
		else:
			spot.visible = false

	if night_now and not nearest_list.is_empty():
		nearest_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["d_sq"]) < float(b["d_sq"])
		)
		for i in range(nearest_list.size()):
			var sp: SpotLight3D = nearest_list[i]["spot"] as SpotLight3D
			sp.light_color = light_color
			sp.light_energy = light_energy
			sp.spot_range = light_range
			sp.visible = (i < max_active_night_lights)


func _spawn_light_pole(pole_idx: int, wz: float) -> Dictionary:
	var h: int = _hash_int(pole_idx, 5501)
	var side: float = -1.0 if (h % 2 == 0) else 1.0

	var road_pt: Vector3 = get_road_point(wz)
	var right_v: Vector3 = get_road_right(wz)
	var offset: float = road_half_width + light_pole_edge_offset
	var pole_pos: Vector3 = road_pt + right_v * (side * offset)
	pole_pos.y = get_terrain_height(pole_pos.x, pole_pos.z)

	# Agar is jagah POI building hai toh pole ko 28m aage shift kar do
	if is_in_poi_zone(pole_pos.x, pole_pos.z, 6.0):
		wz += 28.0
		road_pt = get_road_point(wz)
		right_v = get_road_right(wz)
		pole_pos = road_pt + right_v * (side * offset)
		pole_pos.y = get_terrain_height(pole_pos.x, pole_pos.z)

	var root := Node3D.new()
	root.name = "RoadLightPole_%d" % pole_idx
	add_child(root)
	root.global_position = pole_pos

	# Arm ko road ke andar ki taraf point karo (-side * right_v)
	var inward_dir: Vector3 = (-right_v * side).normalized()
	var yaw: float = atan2(inward_dir.z, inward_dir.x)
	root.rotation = Vector3(0.0, -yaw, 0.0)

	# 1. Vertical Pole Mesh
	var pole_mi := MeshInstance3D.new()
	pole_mi.mesh = _pole_mesh
	pole_mi.material_override = _pole_mat
	pole_mi.position = Vector3(0.0, 3.3, 0.0)
	pole_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pole_mi)

	# 2. Overhang Arm (+X local direction points onto road)
	var arm_mi := MeshInstance3D.new()
	arm_mi.mesh = _arm_mesh
	arm_mi.material_override = _pole_mat
	arm_mi.position = Vector3(0.78, 6.62, 0.0)
	arm_mi.rotation_degrees = Vector3(0.0, 0.0, 8.0)
	arm_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(arm_mi)

	# 3. Lamp Head + Glowing Bulb
	var head_mi := MeshInstance3D.new()
	head_mi.mesh = _head_mesh
	head_mi.material_override = _pole_mat
	head_mi.position = Vector3(1.52, 6.72, 0.0)
	head_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(head_mi)

	var bulb_mi := MeshInstance3D.new()
	bulb_mi.mesh = _bulb_mesh
	bulb_mi.material_override = _bulb_mat
	bulb_mi.position = Vector3(1.52, 6.65, 0.0)
	bulb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bulb_mi)

	# 4. Physical Pole Collider
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = _pole_shape
	cs.position = Vector3(0.0, 3.3, 0.0)
	sb.add_child(cs)
	root.add_child(sb)

	# 5. Shadowless Mobile-Friendly SpotLight3D (sirf raat mein paas aane par ON hoga)
	var spot := SpotLight3D.new()
	spot.position = Vector3(1.52, 6.55, 0.0)
	spot.rotation_degrees = Vector3(-84.0, -90.0, 0.0) # Road surface ki taraf neeche shine karega
	spot.light_color = light_color
	spot.light_energy = light_energy
	spot.spot_range = light_range
	spot.spot_angle = 58.0
	spot.spot_attenuation = 1.35
	spot.shadow_enabled = false
	spot.visible = false
	root.add_child(spot)

	return {
		"root": root,
		"spot": spot
	}


func _get_tracker_node() -> Node3D:
	var tree := get_tree()
	if tree == null:
		return null
	var p := tree.get_first_node_in_group("P") as Node3D
	if is_instance_valid(p):
		return p
	return tree.get_first_node_in_group("vehicle") as Node3D


func _check_is_night() -> bool:
	var root := get_tree().current_scene if get_tree() != null else null
	if root == null:
		return false

	if not is_instance_valid(_day_night_node):
		for ch in root.find_children("*", "Node", true, false):
			if ch.has_method("is_night"):
				_day_night_node = ch
				break

	if is_instance_valid(_day_night_node):
		return bool(_day_night_node.call("is_night"))

	if not is_instance_valid(_sun_node):
		_sun_node = root.find_child("*DirectionalLight3D*", true, false) as DirectionalLight3D

	if is_instance_valid(_sun_node):
		return _sun_node.light_energy < 0.35

	return false
