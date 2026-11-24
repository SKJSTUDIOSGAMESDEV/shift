extends RigidBody3D
class_name SimplePart
enum PartType {
	WHEEL,
	DOOR_FL,
	DOOR_FR,
	DOOR_RL,
	DOOR_RR,
	DOOR_SLIDE,
	BUMPER_F,
	BUMPER_R,
	FRONT_FASCIA,
	ARCH_FLARES,
	WINDSHIELD,
	STEERING,
	TAILLIGHTS,
	ENGINE,
	BATTERY,
	FUEL_TANK,
	DETAILS, 
	GLASS_WS,
	INTERIOR, 
	WHEEL_FL,
	 WHEEL_FR,
	 WHEEL_RL,
	 WHEEL_RR,
	 WS_FRAME,
	WHEELHOUSE,
	Hood,
	Trunk,  
	car_door_L,
	car_door_R,
	
}

@export var part_type: PartType = PartType.WHEEL
@export var part_name: String = ""          # Khali chhod doge toh dropdown se khud naam le lega
@export_range(0.0, 100.0) var condition: float = 100.0
@export var is_door: bool = false
@export var door_open_angle: float = 75.0

var is_mounted: bool = false
var current_slot: PartSlot = null
var is_open: bool = false


func _ready() -> void:
	if part_name.strip_edges() == "":
		part_name = str(PartType.keys()[part_type]).replace("_", " ").capitalize()



func hold_in_hand(hand_node: Node3D, offset: Vector3 = Vector3.ZERO) -> void:
	is_mounted = false
	current_slot = null
	is_open = false
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	collision_layer = 0
	collision_mask = 0
	top_level = false
	reparent(hand_node, false)
	transform = Transform3D(Basis.IDENTITY, offset)


func attach_to(slot: PartSlot) -> void:
	is_mounted = true
	current_slot = slot
	is_open = false
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true
	collision_layer = 8 # Layer 4: sirf Player RayCast hit karega
	collision_mask = 0
	top_level = false
	reparent(slot, false)
	transform = Transform3D.IDENTITY


func detach(world_root: Node, impulse: Vector3 = Vector3.ZERO) -> void:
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
	if impulse.length_squared() > 0.001:
		apply_central_impulse(impulse)


func toggle_door() -> void:
	if not is_door or not is_mounted:
		return
	is_open = not is_open
	var target_y := deg_to_rad(door_open_angle) if is_open else 0.0
	create_tween().tween_property(self, "rotation:y", target_y, 0.3)


func repair(amount: float) -> void:
	condition = clampf(condition + amount, 0.0, 100.0)


func take_damage(amount: float) -> void:
	condition = clampf(condition - amount, 0.0, 100.0)


func get_inspect_info() -> Dictionary:
	var pct := int(round(condition))
	var col := Color(0.25, 1.0, 0.35)
	if pct <= 0:
		col = Color(1.0, 0.25, 0.25)
	elif pct < 45:
		col = Color(1.0, 0.85, 0.2)
	var status := "BROKEN" if pct <= 0 else ("%d%%" % pct)
	return {
		"text": "%s (%s)" % [part_name, status],
		"color": col
	}
