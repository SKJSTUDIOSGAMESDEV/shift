extends Resource
class_name VehiclePartData

@export var part_id: String = ""            # Exact mesh ka naam (e.g. "Hood", "Door_FL", "V8_Engine")
@export var display_name: String = ""       # UI par dikhne wala naam
@export var slot_category: String = ""      # Kis slot mein lagega (auto-match with part_id)
@export var max_condition: float = 100.0
@export var is_openable: bool = false       # Door / Bonnet / Diggi ke liye
@export var open_angle_deg: float = 70.0
@export var hinge_axis: Vector3 = Vector3.UP # Door ke liye Y, Bonnet/Diggi ke liye X
@export var attach_impulse_resist: float = 18.0 # Kitne crash force par toot kar girega
