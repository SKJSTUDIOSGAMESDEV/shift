extends SimplePart
class_name DBHPart

@export var part_data: VehiclePartData

var _hinge_pivot: Marker3D = null
var _closed_rot: Vector3 = Vector3.ZERO

func _ready() -> void:
	if part_data != null:
		if part_data.display_name.strip_edges() != "":
			part_name = part_data.display_name
		elif part_data.part_id.strip_edges() != "":
			part_name = part_data.part_id
		is_door = part_data.is_openable
		door_open_angle = part_data.open_angle_deg
	super._ready()
	_closed_rot = rotation
	_hinge_pivot = get_node_or_null("Hinge")


# Drive Beyond Horizons style smooth attach with snap sound/tween
func attach_to_dbh_slot(slot: DBHPartSlot) -> void:
	is_mounted = true
	current_slot = slot
	is_open = false
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true
	collision_layer = 8 # Layer 4: Player RayCast interact ke liye[span_12](start_span)[span_12](end_span)
	collision_mask = 0
	top_level = false

	var start_global := global_transform
	reparent(slot, true)
	global_transform = start_global

	# Smooth snap into slot (Drive Beyond Horizons feel)
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "transform", Transform3D.IDENTITY, 0.16)
	tw.tween_callback(func(): _closed_rot = rotation)


# Detach karke world mein girana (halka bounce impulse ke saath)
func detach_from_dbh_slot(world_root: Node, impulse: Vector3 = Vector3.ZERO) -> void:
	is_mounted = false
	current_slot = null
	is_open = false
	top_level = false
	reparent(world_root, true)
	collision_layer = 1
	collision_mask = 1
	freeze = false
	sleeping = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	var pop := impulse if impulse.length_squared() > 0.01 else Vector3(randf_range(-1.2, 1.2), 1.8, randf_range(-1.2, 1.2))
	apply_central_impulse(pop)


# Door / Bonnet / Trunk kholna aur band karna
func toggle_door() -> void:
	if not is_mounted or part_data == null or not part_data.is_openable:
		return
	is_open = not is_open
	var target_rad := deg_to_rad(part_data.open_angle_deg) if is_open else 0.0
	var axis := part_data.hinge_axis.normalized()
	if axis.length_squared() < 0.01:
		axis = Vector3.UP

	var target_basis := Basis.from_euler(_closed_rot) * Basis(axis, target_rad)
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(self, "basis", target_basis, 0.28)
