extends PartSlot
class_name DBHPartSlot

@export var accepted_part_data: VehiclePartData
@export var allow_any_with_same_category: bool = true

func _ready() -> void:
	add_to_group("part_slots")
	if ghost_mesh:
		ghost_mesh.visible = false

	for child in get_children():
		if child is DBHPart:
			attach(child)
			break


func can_attach(part: SimplePart) -> bool:
	if mounted_part != null or not is_instance_valid(part):
		return false
	if part.get_instance_id() == _ignore_part_id and Time.get_ticks_msec() < _ignore_until_ms:
		return false

	# Agar DBHPart hai toh .tres Resource ke part_id / category se match karein
	if part is DBHPart and accepted_part_data != null:
		var incoming := (part as DBHPart).part_data
		if incoming == null:
			return false
		if incoming.part_id == accepted_part_data.part_id:
			return true
		if allow_any_with_same_category and incoming.slot_category != "" and incoming.slot_category == accepted_part_data.slot_category:
			return true
		return false

	return super.can_attach(part)


func attach(part: SimplePart) -> bool:
	if not can_attach(part):
		return false
	mounted_part = part
	set_ghost_visible(false)
	if part is DBHPart:
		(part as DBHPart).attach_to_dbh_slot(self)
	else:
		part.attach_to(self)
	part_changed.emit()
	return true


func detach(world_root: Node, impulse: Vector3 = Vector3.ZERO) -> SimplePart:
	if not is_instance_valid(mounted_part):
		mounted_part = null
		return null
	var p := mounted_part
	mounted_part = null
	_ignore_part_id = p.get_instance_id()
	_ignore_until_ms = Time.get_ticks_msec() + 1500
	if p is DBHPart:
		(p as DBHPart).detach_from_dbh_slot(world_root, impulse)
	else:
		p.detach(world_root, impulse)
	part_changed.emit()
	return p
