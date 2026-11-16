extends Node3D
class_name PartSlot

signal part_changed
@export var accepted_type: SimplePart.PartType = SimplePart.PartType.WHEEL

@export var ghost_mesh: Node3D
@export var snap_offset: Vector3 = Vector3.ZERO

var mounted_part: SimplePart = null
var _ignore_part_id: int = -1
var _ignore_until_ms: int = 0


func _ready() -> void:
	add_to_group("part_slots")
	if ghost_mesh:
		ghost_mesh.visible = false

	for child in get_children():
		if child is SimplePart:
			attach(child)
			break


func get_snap_position() -> Vector3:
	return to_global(snap_offset)


func can_attach(part: SimplePart) -> bool:
	if mounted_part != null or not is_instance_valid(part):
		return false
	if part.get_instance_id() == _ignore_part_id and Time.get_ticks_msec() < _ignore_until_ms:
		return false
	return part.part_type == accepted_type


func set_ghost_visible(show_ghost: bool) -> void:
	if ghost_mesh:
		ghost_mesh.visible = show_ghost and mounted_part == null


func attach(part: SimplePart) -> bool:
	if not can_attach(part):
		return false
	mounted_part = part
	set_ghost_visible(false)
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
	p.detach(world_root, impulse)
	part_changed.emit()
	return p
