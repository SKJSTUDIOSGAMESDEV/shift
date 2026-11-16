@tool
extends MultiMeshInstance3D
class_name chunk_asset_spowner

@export var populate_now: bool = false:
	set(value):
		if value:
			_populate_upright()
		populate_now = false

@export_group("Area & Density")
@export var prop_count: int = 80
@export var area_size: float = 112.0

@export_group("Live Open-World Mode")
@export var live_poi_margin: float = 4.0                        # Petrol Pump / House se itne meter door rahenge props
@export var max_slope_deg: float = 38.0                         # Zyada khadi pahadi par tree/cactus spawn nahi hoga
@export var align_to_ground_normal: bool = false                # Rocks par ON, Trees/Cactus par OFF (seedhe khade rahenge)
@export var live_seed_offset: int = 0                           # Automatic set hota hai per spawner type

@export_group("Auto Road Avoid")
@export var auto_avoid_road: bool = true
@export var road_margin: float = 3.5                            # Road edge se itne meter bahar tak props nahi aayenge
@export var road_collision_layer: int = 0
@export var road_name_keywords: PackedStringArray = PackedStringArray(["road", "highway", "asphalt", "street", "bridge"])

@export_group("Upright & Scale Fix")
@export var mesh_fix_rotation_deg: Vector3 = Vector3(0.0, 0.0, 0.0)
@export var min_scale: float = 0.85
@export var max_scale: float = 1.25
@export var sink_into_ground: float = 0.05

@export_group("Solid Collision (Trees & Rocks)")
@export var enable_collision: bool = true                       # Solid Trees/Rocks par ON, Grass/Cactus par OFF
@export var auto_simplified_convex: bool = true                 # ON = Mesh se khud Simplified Convex shape banayega
@export var collision_shape: Shape3D                            # Sirf tab use hoga jab Auto Simplified Convex OFF ho
@export var shape_offset: Vector3 = Vector3(0.0, 1.0, 0.0)
@export var active_radius: float = 24.0
@export var max_active_colliders: int = 16
@export var update_interval: float = 0.2

@export_group("Breakable Mode (Cactus & Small Props)")
@export var is_breakable: bool = false                          # Cactus/Bushes par ON karo
@export var smash_radius: float = 2.3                           # Van se itne meter andar aate hi tootega
@export var min_smash_speed: float = 2.0                        # Van kam se kam itni speed (m/s) par ho
@export var fly_off_on_smash: bool = true                       # ON = uchhal kar girega, OFF = seedha gayab
@export var debris_pool_size: int = 5                           # Ek saath max 5 udte hue props
@export var debris_lifetime: float = 0.75
@export var smash_cam_bump: float = 0.16                        # Takrane par Van camera ka halka jhatka

@export_group("Smash Sound & Dust (Mobile Optimized)")
@export var smash_sound: AudioStream
@export var smash_volume_db: float = -4.0
@export var enable_dust: bool = true
@export var dust_color: Color = Color(0.76, 0.64, 0.45)
@export var dust_puffs_per_smash: int = 4
@export var dust_pool_size: int = 12
@export var dust_lifetime: float = 0.48

# --- Shared Static Caches ---
static var _shared_dust_mesh: SphereMesh
static var _convex_cache: Dictionary = {}

# --- Solid Pool Cache ---
var _static_body: StaticBody3D = null
var _slot_owners: PackedInt32Array = PackedInt32Array()
var _slot_inst: PackedInt32Array = PackedInt32Array()
var _slot_dist_sq: PackedFloat32Array = PackedFloat32Array()

# --- Instance & Breakable Cache ---
var _inst_positions: PackedVector3Array = PackedVector3Array()
var _inst_transforms: Array[Transform3D] = []
var _inst_full_transforms: Array[Transform3D] = []
var _broken_flags: PackedByteArray = PackedByteArray()
var _inst_count: int = 0
var _use_full_tf: bool = false
var _live_chunk_mode: bool = false
var _rng := RandomNumberGenerator.new()

# --- Reusable Flying Debris Pool ---
var _debris_nodes: Array[MeshInstance3D] = []
var _debris_vel: PackedVector3Array = PackedVector3Array()
var _debris_rot: PackedVector3Array = PackedVector3Array()
var _debris_life: PackedFloat32Array = PackedFloat32Array()
var _debris_base_scale: PackedVector3Array = PackedVector3Array()
var _has_active_debris: bool = false

# --- Reusable Dust & Audio Pool ---
var _dust_nodes: Array[MeshInstance3D] = []
var _dust_vel: PackedVector3Array = PackedVector3Array()
var _dust_life: PackedFloat32Array = PackedFloat32Array()
var _dust_max_scale: PackedFloat32Array = PackedFloat32Array()
var _dust_cursor: int = 0
var _has_active_dust: bool = false

var _sfx_players: Array[AudioStreamPlayer3D] = []
var _sfx_cursor: int = 0
var _last_sfx_ms: int = 0

var _target_node: Node3D = null
var _update_timer: float = 0.0
var _last_target_pos: Vector3 = Vector3(1e9, 1e9, 1e9)
var _has_active_slots: bool = false

const _HIDE_TRANSFORM := Transform3D(Basis(Vector3(0.0001, 0, 0), Vector3(0, 0.0001, 0), Vector3(0, 0, 0.0001)), Vector3(0.0, -500.0, 0.0))

const _MARGIN_DIRS: Array[Vector2] = [
	Vector2(1.0, 0.0), Vector2(-1.0, 0.0),
	Vector2(0.0, 1.0), Vector2(0.0, -1.0),
	Vector2(0.707, 0.707), Vector2(-0.707, 0.707),
	Vector2(0.707, -0.707), Vector2(-0.707, -0.707)
]

# LiveWorldGenerator call karta hai jab pooled chunk banata hai
func setup_live_instance(live_area_size: float, seed_off: int) -> void:
	_live_chunk_mode = true
	area_size = live_area_size
	live_seed_offset += seed_off

func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return

	# Agar ye LiveWorldGenerator ke seedha neeche template ke roop mein rakha hai to isse dormant rakho
	if not _live_chunk_mode and get_parent() is LiveWorldGenerator:
		visible = false
		set_physics_process(false)
		return

	if _live_chunk_mode:
		_prepare_live_multimesh()
		if enable_collision or is_breakable:
			_init_runtime_pools()
		set_physics_process(false)
		return

	if not enable_collision and not is_breakable:
		set_physics_process(false)
		return

	_init_runtime_pools()
	set_physics_process(_inst_count > 0)

func _prepare_live_multimesh() -> void:
	if multimesh == null:
		return
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.instance_count = maxi(prop_count, 0)
	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i, _HIDE_TRANSFORM)

# ==========================================
# LIVE ZERO-RAYCAST RECYCLER (FAST MOBILE)
# ==========================================
func populate_live_chunk(cx: int, cz: int) -> void:
	if multimesh == null or multimesh.mesh == null or prop_count <= 0:
		return

	# Purane chunk ka active state reset karo (bina queue_free ke)
	if _has_active_slots:
		_disable_all_slots()
	_reset_fx_pools()

	var chunk_origin: Vector3 = global_position
	var half: float = area_size * 0.5
	var min_normal_y: float = cos(deg_to_rad(max_slope_deg))

	var fix_basis := Basis.from_euler(Vector3(
		deg_to_rad(mesh_fix_rotation_deg.x),
		deg_to_rad(mesh_fix_rotation_deg.y),
		deg_to_rad(mesh_fix_rotation_deg.z)
	))

	# Deterministic seed (same chunk par wapas aane par same Cactus/Rocks rahenge)
	var s_val: int = (cx * 73856093) ^ (cz * 19349663) ^ (WorldRoadMath.world_seed * 83492791) ^ (live_seed_offset * 2654435761)
	_rng.seed = absi(s_val)

	var placed: int = 0
	var attempts: int = 0
	var max_attempts: int = prop_count * 4
	var need_cache: bool = enable_collision or is_breakable

	while placed < prop_count and attempts < max_attempts:
		attempts += 1
		var lx: float = _rng.randf_range(-half, half)
		var lz: float = _rng.randf_range(-half, half)
		var wx: float = chunk_origin.x + lx
		var wz: float = chunk_origin.z + lz

		# 1. Highway + shoulder avoid (instant math)
		if auto_avoid_road and WorldRoadMath.is_on_road(wx, wz, road_margin):
			continue

		# 2. Petrol Pump / House / Off-road POI avoid
		if WorldRoadMath.is_in_poi_zone(wx, wz, live_poi_margin):
			continue

		# 3. Steep hill slope check
		var n: Vector3 = WorldRoadMath.get_terrain_normal(wx, wz)
		if n.y < min_normal_y:
			continue

		var wy: float = WorldRoadMath.get_terrain_height(wx, wz)
		var local_pos := Vector3(lx, wy - chunk_origin.y - sink_into_ground, lz)

		var spin_basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU))
		var sc: float = _rng.randf_range(min_scale, max_scale)
		var final_basis: Basis = spin_basis * fix_basis * Basis.from_scale(Vector3(sc, sc, sc))

		if align_to_ground_normal:
			var tilt_q := Quaternion(Vector3.UP, n)
			final_basis = Basis(tilt_q) * final_basis

		var tf := Transform3D(final_basis, local_pos)
		multimesh.set_instance_transform(placed, tf)

		if need_cache:
			var pos_c: Vector3 = tf.origin if _use_full_tf else (tf.origin + (shape_offset * sc))
			_inst_positions[placed] = pos_c
			_inst_transforms[placed] = tf if _use_full_tf else Transform3D(Basis.from_scale(Vector3.ONE * sc), pos_c)
			_inst_full_transforms[placed] = tf
			if is_breakable:
				_broken_flags[placed] = 0

		placed += 1

	# Bache hue slots hide kar do
	for i in range(placed, multimesh.instance_count):
		multimesh.set_instance_transform(i, _HIDE_TRANSFORM)

	_inst_count = placed
	_last_target_pos = Vector3(1e9, 1e9, 1e9)
	_update_timer = 0.0
	if need_cache:
		set_physics_process(_inst_count > 0)

func _reset_fx_pools() -> void:
	if _has_active_debris:
		for s in _debris_nodes.size():
			_debris_life[s] = 0.0
			_debris_nodes[s].visible = false
		_has_active_debris = false

	if _has_active_dust:
		for s in _dust_nodes.size():
			_dust_life[s] = 0.0
			_dust_nodes[s].visible = false
		_has_active_dust = false

func _init_runtime_pools() -> void:
	if is_instance_valid(_static_body):
		_static_body.queue_free()
		_static_body = null
	for d in _debris_nodes:
		if is_instance_valid(d): d.queue_free()
	_debris_nodes.clear()
	for p in _dust_nodes:
		if is_instance_valid(p): p.queue_free()
	_dust_nodes.clear()
	for a in _sfx_players:
		if is_instance_valid(a): a.queue_free()
	_sfx_players.clear()

	_inst_positions.clear()
	_inst_transforms.clear()
	_inst_full_transforms.clear()
	_broken_flags.clear()
	_inst_count = 0
	_use_full_tf = false

	if multimesh == null or multimesh.instance_count <= 0:
		return

	var count: int = multimesh.visible_instance_count
	if count < 0:
		count = multimesh.instance_count

	# Auto Simplified Convex Shape generation (1 baar per mesh, cached)
	var active_shape: Shape3D = collision_shape
	if not is_breakable and auto_simplified_convex and multimesh.mesh != null:
		var generated: Shape3D = null
		if _convex_cache.has(multimesh.mesh):
			generated = _convex_cache[multimesh.mesh]
		else:
			generated = multimesh.mesh.create_convex_shape(true, true)
			if generated != null:
				_convex_cache[multimesh.mesh] = generated
		if generated != null:
			active_shape = generated
			_use_full_tf = true

	if _live_chunk_mode:
		# Live mode mein max prop_count ke liye buffers pehle se pre-allocate karo
		_inst_positions.resize(count)
		_inst_transforms.resize(count)
		_inst_full_transforms.resize(count)
		_inst_count = 0
	else:
		for i in count:
			var t: Transform3D = multimesh.get_instance_transform(i)
			var s: float = t.basis.x.length()
			if s < 0.01:
				continue
			var pos: Vector3 = t.origin if _use_full_tf else (t.origin + (shape_offset * s))
			_inst_positions.append(pos)
			_inst_transforms.append(t if _use_full_tf else Transform3D(Basis.from_scale(Vector3.ONE * s), pos))
			_inst_full_transforms.append(t)

		_inst_count = _inst_positions.size()
		if _inst_count == 0:
			return

	var cap: int = count if _live_chunk_mode else _inst_count

	if is_breakable:
		_broken_flags.resize(cap)
		_broken_flags.fill(0)

		# 1. Flying Debris Pool
		if fly_off_on_smash and multimesh.mesh != null:
			var psize: int = maxi(debris_pool_size, 1)
			_debris_vel.resize(psize)
			_debris_rot.resize(psize)
			_debris_life.resize(psize)
			_debris_base_scale.resize(psize)
			for s in psize:
				var m := MeshInstance3D.new()
				m.mesh = multimesh.mesh
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				m.visible = false
				add_child(m)
				_debris_nodes.append(m)
				_debris_life[s] = 0.0
		_has_active_debris = false

		# 2. Zero-Overdraw Dust Puff Pool
		if enable_dust:
			if _shared_dust_mesh == null:
				_shared_dust_mesh = SphereMesh.new()
				_shared_dust_mesh.radius = 0.24
				_shared_dust_mesh.height = 0.48
				_shared_dust_mesh.radial_segments = 6
				_shared_dust_mesh.rings = 3

			var dmat := StandardMaterial3D.new()
			dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dmat.albedo_color = dust_color

			var dsize: int = maxi(dust_pool_size, 4)
			_dust_vel.resize(dsize)
			_dust_life.resize(dsize)
			_dust_max_scale.resize(dsize)
			for s in dsize:
				var puff := MeshInstance3D.new()
				puff.mesh = _shared_dust_mesh
				puff.material_override = dmat
				puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				puff.visible = false
				add_child(puff)
				_dust_nodes.append(puff)
				_dust_life[s] = 0.0
		_dust_cursor = 0
		_has_active_dust = false

		# 3. 2-Slot Reusable 3D Audio Pool
		if smash_sound != null:
			for _i in 2:
				var ap := AudioStreamPlayer3D.new()
				ap.stream = smash_sound
				ap.volume_db = smash_volume_db
				ap.max_distance = 35.0
				ap.unit_size = 6.0
				add_child(ap)
				_sfx_players.append(ap)
		_sfx_cursor = 0
		_last_sfx_ms = 0

		_update_timer = randf_range(0.0, 0.05)
		return

	# Solid Mode (Trees / Rocks)
	if active_shape == null:
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.45
		cyl.height = 3.0
		active_shape = cyl

	_static_body = StaticBody3D.new()
	_static_body.name = "NearbyMultiMeshPhysics"
	add_child(_static_body)

	var pool_size: int = mini(max_active_colliders, cap)
	_slot_owners.resize(pool_size)
	_slot_inst.resize(pool_size)
	_slot_dist_sq.resize(pool_size)

	for s in pool_size:
		var oid: int = _static_body.create_shape_owner(_static_body)
		_static_body.shape_owner_add_shape(oid, active_shape)
		_static_body.shape_owner_set_disabled(oid, true)
		_slot_owners[s] = oid
		_slot_inst[s] = -1
		_slot_dist_sq[s] = INF

	_has_active_slots = false
	_last_target_pos = Vector3(1e9, 1e9, 1e9)
	_update_timer = randf_range(0.0, update_interval)

func _physics_process(delta: float) -> void:
	if _has_active_debris:
		_update_debris(delta)
	if _has_active_dust:
		_update_dust(delta)

	_update_timer -= delta
	if _update_timer > 0.0:
		return

	if not is_instance_valid(_target_node):
		_target_node = get_tree().get_first_node_in_group("P") as Node3D
		if not is_instance_valid(_target_node):
			_target_node = get_viewport().get_camera_3d()
		if not is_instance_valid(_target_node):
			_update_timer = 0.25
			return

	# --- MODE 1: BREAKABLE CACTUS / BUSHES ---
	if is_breakable:
		var van: Node = _target_node.get_parent()
		if van == null or not van.is_in_group("vehicle") or not (van is RigidBody3D):
			_update_timer = 0.25
			return

		var van_body: RigidBody3D = van as RigidBody3D
		var van_vel: Vector3 = van_body.linear_velocity
		if van_vel.length_squared() < (min_smash_speed * min_smash_speed):
			_update_timer = 0.15
			return

		var local_van: Vector3 = to_local(van_body.global_position)
		var chunk_limit: float = (area_size * 0.5) + smash_radius + 8.0
		if absf(local_van.x) > chunk_limit or absf(local_van.z) > chunk_limit:
			_update_timer = 0.25
			return

		_update_timer = 0.05
		_check_breakable_hits(local_van, van_body, van_vel)
		return

	# --- MODE 2: SOLID NEARBY COLLISION (TREES / ROCKS) ---
	_update_timer = update_interval
	var target_global: Vector3 = _target_node.global_position
	if target_global.distance_squared_to(_last_target_pos) < 2.25:
		return
	_last_target_pos = target_global

	var local_target: Vector3 = to_local(target_global)
	var solid_limit: float = (area_size * 0.5) + active_radius + 6.0
	if absf(local_target.x) > solid_limit or absf(local_target.z) > solid_limit:
		if _has_active_slots:
			_disable_all_slots()
		return

	_refresh_nearby_slots(local_target)

# ==========================================
# BREAKABLE SMASH + SOUND + DUST PUFFS
# ==========================================
func _check_breakable_hits(local_van: Vector3, van_body: RigidBody3D, van_vel: Vector3) -> void:
	var r2: float = smash_radius * smash_radius
	var hit_any: bool = false
	var last_hit_pos: Vector3 = Vector3.ZERO

	for i in _inst_count:
		if _broken_flags[i] == 1:
			continue
		var p: Vector3 = _inst_positions[i]
		var dx: float = p.x - local_van.x
		var dz: float = p.z - local_van.z
		if (dx * dx + dz * dz) > r2:
			continue
		if absf(p.y - local_van.y) > 3.5:
			continue

		_broken_flags[i] = 1
		multimesh.set_instance_transform(i, _HIDE_TRANSFORM)
		hit_any = true
		last_hit_pos = p

		if fly_off_on_smash and not _debris_nodes.is_empty():
			_launch_debris(i, local_van, van_vel)
		if enable_dust and not _dust_nodes.is_empty():
			_spawn_dust(p, van_vel)

	if hit_any:
		_play_smash_sound(last_hit_pos)
		if smash_cam_bump > 0.0 and "cam_trauma" in van_body:
			van_body.cam_trauma = minf(van_body.cam_trauma + smash_cam_bump, 1.0)

func _play_smash_sound(local_pos: Vector3) -> void:
	if _sfx_players.is_empty():
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_sfx_ms < 75:
		return
	_last_sfx_ms = now

	var ap: AudioStreamPlayer3D = _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	ap.position = local_pos
	ap.pitch_scale = randf_range(0.85, 1.18)
	ap.play()

func _spawn_dust(local_pos: Vector3, van_vel: Vector3) -> void:
	var count: int = mini(dust_puffs_per_smash, _dust_nodes.size())
	var local_vel: Vector3 = (global_transform.basis.inverse() * van_vel) * 0.25

	for _k in count:
		var slot: int = _dust_cursor
		_dust_cursor = (_dust_cursor + 1) % _dust_nodes.size()

		var puff: MeshInstance3D = _dust_nodes[slot]
		puff.position = local_pos + Vector3(randf_range(-0.35, 0.35), randf_range(-0.1, 0.4), randf_range(-0.35, 0.35))
		puff.scale = Vector3.ONE * 0.25
		puff.visible = true

		_dust_max_scale[slot] = randf_range(0.9, 1.75)
		_dust_vel[slot] = local_vel + Vector3(randf_range(-2.2, 2.2), randf_range(1.2, 2.8), randf_range(-2.2, 2.2))
		_dust_life[slot] = dust_lifetime * randf_range(0.8, 1.15)
	_has_active_dust = true

func _update_dust(delta: float) -> void:
	var any_alive: bool = false
	var drag: float = maxf(1.0 - 3.5 * delta, 0.0)

	for s in _dust_nodes.size():
		var life: float = _dust_life[s]
		if life <= 0.0:
			continue
		life -= delta
		_dust_life[s] = life
		var puff: MeshInstance3D = _dust_nodes[s]
		if life <= 0.0:
			puff.visible = false
			continue

		any_alive = true
		var v: Vector3 = _dust_vel[s] * drag
		v.y += 0.4 * delta
		_dust_vel[s] = v
		puff.position += v * delta

		var t: float = clampf(life / dust_lifetime, 0.0, 1.0)
		var sz: float = maxf(sin(t * PI) * _dust_max_scale[s], 0.02)
		puff.scale = Vector3(sz, sz, sz)

	_has_active_dust = any_alive

func _launch_debris(inst_idx: int, local_van: Vector3, van_vel: Vector3) -> void:
	var slot: int = 0
	var lowest_life: float = INF
	for s in _debris_nodes.size():
		if _debris_life[s] <= 0.0:
			slot = s
			break
		if _debris_life[s] < lowest_life:
			lowest_life = _debris_life[s]
			slot = s

	var m: MeshInstance3D = _debris_nodes[slot]
	m.transform = _inst_full_transforms[inst_idx]
	m.visible = true

	var local_vel: Vector3 = global_transform.basis.inverse() * van_vel
	var away: Vector3 = _inst_positions[inst_idx] - local_van
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.001 else Vector3.RIGHT

	_debris_base_scale[slot] = m.scale
	_debris_vel[slot] = local_vel * 0.85 + away * randf_range(3.0, 5.5) + Vector3(0.0, randf_range(3.2, 5.2), 0.0)
	_debris_rot[slot] = Vector3(randf_range(-8.0, 8.0), randf_range(-5.0, 5.0), randf_range(-8.0, 8.0))
	_debris_life[slot] = debris_lifetime
	_has_active_debris = true

func _update_debris(delta: float) -> void:
	var any_alive: bool = false
	for s in _debris_nodes.size():
		var life: float = _debris_life[s]
		if life <= 0.0:
			continue
		life -= delta
		_debris_life[s] = life
		var m: MeshInstance3D = _debris_nodes[s]
		if life <= 0.0:
			m.visible = false
			continue

		any_alive = true
		var v: Vector3 = _debris_vel[s]
		v.y -= 15.0 * delta
		_debris_vel[s] = v
		m.position += v * delta
		m.rotation += _debris_rot[s] * delta

		if life < 0.25:
			m.scale = _debris_base_scale[s] * maxf(life / 0.25, 0.01)

	_has_active_debris = any_alive

# ==========================================
# SOLID NEARBY COLLISION POOL
# ==========================================
func _disable_all_slots() -> void:
	if not is_instance_valid(_static_body):
		_has_active_slots = false
		return
	for s in _slot_owners.size():
		if _slot_inst[s] != -1:
			_static_body.shape_owner_set_disabled(_slot_owners[s], true)
			_slot_inst[s] = -1
			_slot_dist_sq[s] = INF
	_has_active_slots = false

func _refresh_nearby_slots(local_target: Vector3) -> void:
	var pool_size: int = _slot_owners.size()
	var on_r2: float = active_radius * active_radius
	var off_r2: float = (active_radius + 3.0) * (active_radius + 3.0)
	var any_active: bool = false

	for s in pool_size:
		var idx: int = _slot_inst[s]
		if idx == -1:
			continue
		var d2: float = _inst_positions[idx].distance_squared_to(local_target)
		if d2 > off_r2:
			_static_body.shape_owner_set_disabled(_slot_owners[s], true)
			_slot_inst[s] = -1
			_slot_dist_sq[s] = INF
		else:
			_slot_dist_sq[s] = d2
			any_active = true

	for i in _inst_count:
		var d2: float = _inst_positions[i].distance_squared_to(local_target)
		if d2 > on_r2:
			continue

		var already_active: bool = false
		var best_slot: int = -1
		var farthest_d2: float = d2

		for s in pool_size:
			var cur_idx: int = _slot_inst[s]
			if cur_idx == i:
				already_active = true
				break
			if cur_idx == -1:
				best_slot = s
				farthest_d2 = INF
			elif farthest_d2 < INF and _slot_dist_sq[s] > farthest_d2:
				farthest_d2 = _slot_dist_sq[s]
				best_slot = s

		if already_active or best_slot == -1:
			continue

		_slot_inst[best_slot] = i
		_slot_dist_sq[best_slot] = d2
		var oid: int = _slot_owners[best_slot]
		_static_body.shape_owner_set_transform(oid, _inst_transforms[i])
		_static_body.shape_owner_set_disabled(oid, false)
		any_active = true

	_has_active_slots = any_active

# ==========================================
# EDITOR PROP POPULATOR (MANUAL SCENES KE LIYE)
# ==========================================
func _populate_upright() -> void:
	if multimesh == null or multimesh.mesh == null:
		push_warning("Pehle MultiMesh ke andar apna Mesh (Stone/Cactus/Tree) set karein!")
		return

	var space_state := get_world_3d().direct_space_state
	var half: float = area_size * 0.5
	var blocker_shapes: Array[CollisionShape3D] = _get_no_spawn_shapes()
	var valid_transforms: Array[Transform3D] = []
	var scene_root: Node = owner
	if scene_root == null and Engine.is_editor_hint() and get_tree() != null:
		scene_root = get_tree().edited_scene_root

	var fix_basis := Basis.from_euler(Vector3(
		deg_to_rad(mesh_fix_rotation_deg.x),
		deg_to_rad(mesh_fix_rotation_deg.y),
		deg_to_rad(mesh_fix_rotation_deg.z)
	))

	var attempts: int = 0
	var max_attempts: int = prop_count * 12
	var skipped_road: int = 0

	while valid_transforms.size() < prop_count and attempts < max_attempts:
		attempts += 1
		var rx: float = randf_range(-half, half)
		var rz: float = randf_range(-half, half)

		var from_pos: Vector3 = to_global(Vector3(rx, 80.0, rz))
		var to_pos: Vector3 = to_global(Vector3(rx, -40.0, rz))

		var query := PhysicsRayQueryParameters3D.create(from_pos, to_pos)
		query.collide_with_areas = false
		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			continue

		if auto_avoid_road:
			if _is_road_collider(hit.get("collider"), scene_root) or _is_near_road(space_state, hit.position, scene_root):
				skipped_road += 1
				continue

		if _is_inside_no_spawn(hit.position, blocker_shapes):
			continue

		var local_hit: Vector3 = to_local(hit.position)
		local_hit.y -= sink_into_ground

		var spin_basis := Basis(Vector3.UP, randf_range(0.0, TAU))
		var s: float = randf_range(min_scale, max_scale)
		var final_basis: Basis = spin_basis * fix_basis * Basis.from_scale(Vector3(s, s, s))

		valid_transforms.append(Transform3D(final_basis, local_hit))

	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.instance_count = valid_transforms.size()
	for i in range(valid_transforms.size()):
		multimesh.set_instance_transform(i, valid_transforms[i])

	if not Engine.is_editor_hint() and (enable_collision or is_breakable):
		_init_runtime_pools()
		set_physics_process(_inst_count > 0)

	print("Done! Spawned: ", valid_transforms.size(), " | Road se bache: ", skipped_road, " | Area blockers: ", blocker_shapes.size())

func _is_road_collider(collider: Object, scene_root: Node) -> bool:
	if collider == null or not (collider is Node):
		return false

	if road_collision_layer > 0 and collider is CollisionObject3D:
		var bit: int = 1 << (road_collision_layer - 1)
		if ((collider as CollisionObject3D).collision_layer & bit) != 0:
			return true

	var cur: Node = collider as Node
	while cur != null:
		if cur.is_in_group("road") or cur.is_in_group("no_spawn"):
			return true

		var scr: Variant = cur.get_script()
		if scr is Script:
			var spath: String = (scr as Script).resource_path.to_lower()
			if "road" in spath:
				return true

		if cur == scene_root:
			break

		var cname: String = cur.name.to_lower()
		for kw in road_name_keywords:
			if kw != "" and kw.to_lower() in cname:
				return true

		cur = cur.get_parent()

	return false

func _is_near_road(space_state: PhysicsDirectSpaceState3D, hit_pos: Vector3, scene_root: Node) -> bool:
	if road_margin <= 0.1:
		return false

	var radii: Array[float] = [road_margin]
	if road_margin > 3.5:
		radii.append(road_margin * 0.5)

	for r in radii:
		for dir in _MARGIN_DIRS:
			var ox: float = dir.x * r
			var oz: float = dir.y * r
			var from_p := Vector3(hit_pos.x + ox, hit_pos.y + 20.0, hit_pos.z + oz)
			var to_p := Vector3(hit_pos.x + ox, hit_pos.y - 15.0, hit_pos.z + oz)
			var q := PhysicsRayQueryParameters3D.create(from_p, to_p)
			q.collide_with_areas = false
			var res: Dictionary = space_state.intersect_ray(q)
			if not res.is_empty() and _is_road_collider(res.get("collider"), scene_root):
				return true

	return false

func _get_no_spawn_shapes() -> Array[CollisionShape3D]:
	var result: Array[CollisionShape3D] = []
	var root: Node = owner if owner != null else get_parent()
	if root == null:
		return result

	for node in root.find_children("*", "CollisionShape3D", true, false):
		var cs: CollisionShape3D = node
		if cs.disabled or cs.shape == null:
			continue
		var p: Node = cs.get_parent()
		var is_blocker: bool = cs.is_in_group("no_spawn")
		if not is_blocker and p != null:
			var pname: String = p.name.to_lower()
			if p.is_in_group("no_spawn") or "nospawn" in pname or "no_spawn" in pname:
				is_blocker = true
		if is_blocker:
			result.append(cs)
	return result

func _is_inside_no_spawn(global_point: Vector3, shapes: Array[CollisionShape3D]) -> bool:
	for cs in shapes:
		var local_p: Vector3 = cs.to_local(global_point)
		var s: Shape3D = cs.shape
		if s is BoxShape3D:
			var half: Vector3 = s.size * 0.5
			if absf(local_p.x) <= half.x and absf(local_p.z) <= half.z:
				return true
		elif s is CylinderShape3D or s is SphereShape3D:
			if Vector2(local_p.x, local_p.z).length() <= s.radius:
				return true
	return false
