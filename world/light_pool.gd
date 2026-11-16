extends MultiMeshInstance3D
class_name LiveRoadsidePoles

@export_group("Pole Placement")
@export var pole_spacing: float = 32.0            # Har 32m par 1 electric pole
@export var shoulder_extra_offset: float = 3.2    # Road edge se itne meter side mein
@export var pole_side: int = 1                    # 1 = Right side, -1 = Left side
@export var poles_ahead: int = 10                 # Aage ~320m tak poles dikhenge
@export var poles_behind: int = 5                 # Peeche ~160m tak poles rahenge
@export var sink_into_ground: float = 0.25
@export var mesh_fix_rotation_deg: Vector3 = Vector3.ZERO
@export var pole_scale: float = 1.0

@export_group("Nearby Collision Pool (Zero Lag)")
@export var enable_collision: bool = true
@export var pole_radius: float = 0.25
@export var pole_height: float = 7.5
@export var active_colliders: int = 4             # Sirf 4 sabse kareebi poles solid rahenge
@export var update_interval: float = 0.2

var _target_node: Node3D = null
var _last_center_idx: int = -999999
var _timer: float = 0.0
var _pole_positions: PackedVector3Array = PackedVector3Array()
var _pole_count: int = 0

var _static_body: StaticBody3D = null
var _col_owners: PackedInt32Array = PackedInt32Array()

const _HIDE_TF := Transform3D(Basis(Vector3(0.0001, 0, 0), Vector3(0, 0.0001, 0), Vector3(0, 0, 0.0001)), Vector3(0.0, -500.0, 0.0))

func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 500.0

	if multimesh == null:
		return

	var total_slots: int = poles_ahead + poles_behind + 1
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.instance_count = total_slots
	_pole_positions.resize(total_slots)

	if enable_collision:
		_init_collider_pool()

	_find_target()
	_refresh_poles(true)

func _init_collider_pool() -> void:
	_static_body = StaticBody3D.new()
	_static_body.name = "NearbyPolePhysics"
	add_child(_static_body)

	var cyl := CylinderShape3D.new()
	cyl.radius = pole_radius
	cyl.height = pole_height

	_col_owners.resize(active_colliders)
	for i in active_colliders:
		var oid: int = _static_body.create_shape_owner(_static_body)
		_static_body.shape_owner_add_shape(oid, cyl)
		_static_body.shape_owner_set_disabled(oid, true)
		_col_owners[i] = oid

func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = update_interval

	if not is_instance_valid(_target_node):
		_find_target()
		if not is_instance_valid(_target_node):
			return

	_refresh_poles(false)

func _find_target() -> void:
	_target_node = get_tree().get_first_node_in_group("P") as Node3D
	if not is_instance_valid(_target_node):
		_target_node = get_tree().get_first_node_in_group("vehicle") as Node3D

func _refresh_poles(force_rebuild: bool) -> void:
	if multimesh == null:
		return

	var tpos: Vector3 = _target_node.global_position if is_instance_valid(_target_node) else Vector3.ZERO
	var center_idx: int = floori(tpos.z / pole_spacing)

	if force_rebuild or center_idx != _last_center_idx:
		_last_center_idx = center_idx
		_rebuild_multimesh(center_idx)

	if enable_collision and is_instance_valid(_static_body):
		_update_nearest_colliders(tpos)

func _rebuild_multimesh(center_idx: int) -> void:
	var start_idx: int = center_idx - poles_behind
	var end_idx: int = center_idx + poles_ahead
	var side_sign: float = 1.0 if pole_side >= 0 else -1.0
	var offset_dist: float = WorldRoadMath.road_half_width + shoulder_extra_offset

	var fix_basis := Basis.from_euler(Vector3(
		deg_to_rad(mesh_fix_rotation_deg.x),
		deg_to_rad(mesh_fix_rotation_deg.y),
		deg_to_rad(mesh_fix_rotation_deg.z)
	)) * Basis.from_scale(Vector3.ONE * pole_scale)

	var slot: int = 0
	_pole_count = 0

	for idx in range(start_idx, end_idx + 1):
		var wz: float = float(idx) * pole_spacing
		var road_p: Vector3 = WorldRoadMath.get_road_point(wz)
		var right_v: Vector3 = WorldRoadMath.get_road_right(wz)
		var tangent: Vector3 = WorldRoadMath.get_road_tangent(wz)

		var px: float = road_p.x + right_v.x * (side_sign * offset_dist)
		var pz: float = road_p.z + right_v.z * (side_sign * offset_dist)

		# Petrol Pump / House zone mein khamba mat lagao
		if WorldRoadMath.is_in_poi_zone(px, pz, 2.5):
			multimesh.set_instance_transform(slot, _HIDE_TF)
			slot += 1
			continue

		var py: float = WorldRoadMath.get_terrain_height(px, pz) - sink_into_ground
		var yaw: float = atan2(tangent.x, tangent.z)
		var basis: Basis = Basis(Vector3.UP, yaw) * fix_basis
		var world_pos := Vector3(px, py, pz)

		multimesh.set_instance_transform(slot, Transform3D(basis, to_local(world_pos)))
		_pole_positions[_pole_count] = world_pos
		_pole_count += 1
		slot += 1

func _update_nearest_colliders(target_pos: Vector3) -> void:
	var used_indices: Array[int] = []

	for c in _col_owners.size():
		var best_i: int = -1
		var best_d2: float = 45.0 * 45.0 # 45m ke andar wale poles par hi collision

		for i in _pole_count:
			if i in used_indices:
				continue
			var d2: float = _pole_positions[i].distance_squared_to(target_pos)
			if d2 < best_d2:
				best_d2 = d2
				best_i = i

		var oid: int = _col_owners[c]
		if best_i == -1:
			_static_body.shape_owner_set_disabled(oid, true)
		else:
			used_indices.append(best_i)
			var p: Vector3 = _pole_positions[best_i]
			var col_pos: Vector3 = to_local(Vector3(p.x, p.y + (pole_height * 0.5), p.z))
			_static_body.shape_owner_set_transform(oid, Transform3D(Basis.IDENTITY, col_pos))
			_static_body.shape_owner_set_disabled(oid, false)
