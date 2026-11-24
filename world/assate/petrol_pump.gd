extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if DesertDayNight.current_hour < 5.8 or DesertDayNight.current_hour >= 18.8:
		$LightmapGI/OmniLight3D.hide()
		$LightmapGI/OmniLight3D2.hide()
	else:
		$LightmapGI/OmniLight3D.show()
		$LightmapGI/OmniLight3D2.show()
