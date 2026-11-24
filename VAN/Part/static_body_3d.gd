extends StaticBody3D




func _physics_process(_delta: float) -> void:
	constant_linear_velocity = get_parent().linear_velocity
	constant_angular_velocity = get_parent().angular_velocity
