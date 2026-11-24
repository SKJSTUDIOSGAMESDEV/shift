@tool
extends EditorScenePostImport
## Import script for the Retro Spud vehicle GLBs: keeps the pixel-art textures sharp (nearest filtering on every
## material) and puts the RetroSpudVehicle rig script on the scene root.
## Use it for one file (Import dock > Import Script > Path) or for the whole project
## (Project Settings > Import Defaults > Scene > Import Script > Path).

func _post_import(scene: Node) -> Object:
	_fix(scene)
	if get_source_file().get_file().get_basename().ends_with("_Rims"):
		return scene                             # a rims library: meshes only, no rig
	if scene is Node3D and scene.get_script() == null:
		scene.set_script(load("res://addons/retro_spud_vehicles/vehicle_rig.gd"))
	return scene

func _fix(n: Node) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m = n.mesh.surface_get_material(i)
			if m is BaseMaterial3D:
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				if "_Light_" in m.resource_name:
					m.emission_enabled = true
					m.emission_energy_multiplier = 0.0
	for c in n.get_children():
		_fix(c)
