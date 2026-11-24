@tool
class_name RetroSpudVehicle
extends Node3D
## Drives the moving parts of a Retro Spud vehicle: doors, hood, trunk / tailgate, sliding doors, pop-up lamps,
## steering, wheel spin, the light groups, the rim style and the paint colour. The joint data (kind, axis, limits) is stored in each joint node of
## the GLB and read here on _ready. Nothing in this script is required: the joints are plain Node3Ds.

## 0 = closed, 1 = fully open.
@export_range(0.0, 1.0) var doors := 0.0: set = _set_doors
@export_range(0.0, 1.0) var hood := 0.0: set = _set_hood
@export_range(0.0, 1.0) var trunk := 0.0: set = _set_trunk
@export_range(0.0, 1.0) var popup_lamps := 0.0: set = _set_popup
## Front wheel angle in degrees, positive = right.
@export_range(-45.0, 45.0) var steer := 0.0: set = _set_steer
## Wheel roll in degrees. roll(metres) advances it from a travelled distance.
@export var wheel_angle := 0.0: set = _set_wheel
## Emission strength of a light group that is switched on.
@export var light_energy := 1.6
## Rim style ("mag5", "wire", "steelie" ...; see rim_styles()). Empty = the wheels the model comes with.
## Needs Rims/<Name>_Rims.glb next to the vehicle's GLB (or set rims_scene).
@export var rims := "": set = _set_rims
## Main body colour, a name from RetroSpudPaints ("red", "navy", "cream" ...). Empty = the colour it comes in.
## Needs Paint/<Name>_Paint.png next to the vehicle's GLB (or set paint_mask).
@export var paint := "": set = _set_paint
## Second colour (roof, stripes, two-tone lower body) on vehicles that have one.
@export var paint2 := "": set = _set_paint2
## Optional: the rims library scene and the paint mask, when they are not in Rims/ and Paint/ beside the GLB.
@export var rims_scene: PackedScene
@export var paint_mask: Texture2D

var info := {}                          # {name, paint, paint2, rims: [...], rim_map: {wheel joint: source joint}}
var _stock := {}                        # wheel node -> its original Mesh
var _atlas: Texture2D
var _painted: Texture2D
static var _rim_cache := {}             # rims scene path -> {node name: Mesh}
static var _paint_cache := {}           # "<atlas id>|main|second" -> ImageTexture

func _set_rims(v): rims = v; if not joints.is_empty(): _apply_rims()
var _hold := false
func _set_paint(v): paint = v; if not joints.is_empty() and not _hold: _apply_paint()
func _set_paint2(v): paint2 = v; if not joints.is_empty() and not _hold: _apply_paint()

var joints: Array[Dictionary] = []      # {node, name, kind, axis, open, min, max, out, travel, radius, ratio, rest}
var lights := {}                        # group -> Array of [MeshInstance3D, surface index, material]

func _set_doors(v): doors = v; apply()
func _set_hood(v): hood = v; apply()
func _set_trunk(v): trunk = v; apply()
func _set_popup(v): popup_lamps = v; apply()
func _set_steer(v): steer = v; apply()
func _set_wheel(v): wheel_angle = v; apply()

func _ready() -> void:
	collect()
	apply()
	if rims != "": _apply_rims()
	if paint != "" or paint2 != "": _apply_paint()

## Rim styles this vehicle has.
func rim_styles() -> Array:
	return info.get("rims", [])

## Switch the rim style; "" = the original wheels.
func set_rims(style: String) -> void:
	if joints.is_empty(): collect()
	rims = style

## Repaint the body; "" = the colour the model comes in. The second colour is used by two-tone vehicles only.
func set_paint(main: String, second: String = "") -> void:
	if joints.is_empty(): collect()
	_hold = true; paint2 = second; paint = main; _hold = false
	_apply_paint()

func _base_dir() -> String:
	return scene_file_path.get_base_dir() if scene_file_path != "" else ""

func _vehicle_name() -> String:
	return String(info.get("name", scene_file_path.get_file().get_basename() if scene_file_path != "" else String(name)))

func _rim_meshes() -> Dictionary:
	var ps := rims_scene
	var key := ""
	if ps == null:
		key = _base_dir().path_join("Rims/%s_Rims.glb" % _vehicle_name())
		if _rim_cache.has(key): return _rim_cache[key]
		if not ResourceLoader.exists(key): return {}
		ps = load(key)
	else:
		key = ps.resource_path
		if _rim_cache.has(key): return _rim_cache[key]
	var out := {}
	var root := ps.instantiate()
	var stack := [root]
	while stack:
		var n = stack.pop_back()
		if n is MeshInstance3D and n.mesh:
			for i in n.mesh.get_surface_count():
				var m = n.mesh.surface_get_material(i)
				if m is BaseMaterial3D: m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			out[String(n.name)] = n.mesh
		stack.append_array(n.get_children())
	root.free()
	_rim_cache[key] = out
	return out

func _apply_rims() -> void:
	var map: Dictionary = info.get("rim_map", {})
	var lib := _rim_meshes() if rims != "" else {}
	for j in joints:
		if not map.has(j.name) or not (j.node is MeshInstance3D): continue
		var node: MeshInstance3D = j.node
		if not _stock.has(node): _stock[node] = node.mesh
		var want: Mesh = lib.get("%s__%s" % [map[j.name], rims], null) if rims != "" else null
		var mesh: Mesh = want if want != null else _stock[node]
		if node.mesh != mesh:
			for i in node.get_surface_override_material_count(): node.set_surface_override_material(i, null)
			node.mesh = mesh
	_apply_paint()

func _mask_image() -> Image:
	var t := paint_mask
	if t == null:
		var p := _base_dir().path_join("Paint/%s_Paint.png" % _vehicle_name())
		if not ResourceLoader.exists(p): return null
		t = load(p)
	var im := t.get_image()
	if im == null: return null
	if im.is_compressed(): im.decompress()
	im.clear_mipmaps()
	im.convert(Image.FORMAT_L8)
	return im

func _own(k: String) -> String:
	var v = info.get(k)
	return "" if v == null else String(v)

func _find_atlas() -> Texture2D:
	for j in joints:
		if j.kind == "body" and j.node is MeshInstance3D and j.node.mesh:
			var m = j.node.mesh.surface_get_material(0)
			if m is BaseMaterial3D: return m.albedo_texture
	return null

func _apply_paint() -> void:
	if _atlas == null: _atlas = _find_atlas()
	if _atlas == null: return
	var own_a := _own("paint"); var own_b := _own("paint2")
	var a: String = paint if paint != "" else own_a
	var b: String = paint2 if paint2 != "" and own_b != "" else own_b      # no second colour on single-colour vehicles
	var tex: Texture2D = _atlas
	if (a != own_a or b != own_b) and RetroSpudPaints.RAMPS.has(a):
		var key := "%d|%s|%s" % [_atlas.get_instance_id(), a, b]
		if not _paint_cache.has(key):
			var mask := _mask_image()
			var im := _atlas.get_image()
			if mask != null and im != null:
				if im.is_compressed(): im.decompress()
				im.clear_mipmaps()
				im.convert(Image.FORMAT_RGBA8)
				if mask.get_size() == im.get_size():
					var px := im.get_data(); var mk := mask.get_data()
					var ra: Array = RetroSpudPaints.RAMPS[a]
					var rb = RetroSpudPaints.RAMPS.get(b, null)
					for i in mk.size():
						var k := (mk[i] + 12) / 25           # 1..5 main ramp, 6..10 second ramp
						if k == 0: continue
						var ramp = ra if k <= 5 else rb
						if ramp == null: continue
						var c: Color = ramp[(k - 1) % 5]
						px[i * 4] = c.r8; px[i * 4 + 1] = c.g8; px[i * 4 + 2] = c.b8
					_paint_cache[key] = ImageTexture.create_from_image(Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, px))
		tex = _paint_cache.get(key, _atlas)
	_painted = tex if tex != _atlas else null
	var stack := [self]
	while stack:
		var n = stack.pop_back()
		stack.append_array(n.get_children())
		if not (n is MeshInstance3D and n.mesh): continue
		for i in n.mesh.get_surface_count():
			var base = n.mesh.surface_get_material(i)
			if not (base is BaseMaterial3D) or base.albedo_texture != _atlas: continue
			var ov = n.get_surface_override_material(i)
			if ov == null:
				if tex == _atlas: continue
				ov = base.duplicate(); n.set_surface_override_material(i, ov)
			ov.albedo_texture = tex

## The repainted texture in use (null while the vehicle wears its own colour).
func painted_texture() -> Texture2D:
	return _painted

## Finds the joints and the light materials below this node. Called on _ready; call it again after changing children.
func collect() -> void:
	joints.clear(); lights.clear(); info = {}
	_walk(self)


func _walk(n: Node) -> void:
	if n is Node3D:
		var ex = n.get_meta("extras", {})
		if info.is_empty() and ex is Dictionary and ex.has("vehicle"): info = ex["vehicle"]
		if ex is Dictionary and ex.has("kind"):
			var a = ex.get("axis", [0, 1, 0]); var o = ex.get("out", [0, 0, 0])
			joints.append({"node": n, "name": String(n.name), "kind": ex["kind"],
				"axis": Vector3(a[0], a[1], a[2]).normalized(), "open": float(ex.get("open", ex.get("max", 60.0)) if ex.get("open", ex.get("max")) != null else 60.0),
				"min": ex.get("min"), "max": ex.get("max"), "out": Vector3(o[0], o[1], o[2]),
				"travel": float(ex.get("travel", 0.0)), "radius": float(ex.get("radius_m", 0.33)),
				"ratio": float(ex.get("ratio", 16.0)), "rest": n.transform})
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m = n.get_active_material(i)
			if m and "_Light_" in m.resource_name:
				var g = m.resource_name.get_slice("_Light_", 1)
				var own = m.duplicate()            # per vehicle, so one car's lights do not switch every copy on
				n.set_surface_override_material(i, own)
				if not lights.has(g): lights[g] = []
				lights[g].append(own)
				_light(own, false)
	for c in n.get_children():
		_walk(c)

## Advance the wheel roll for a distance travelled along the ground (metres, negative = reverse).
func roll(metres: float) -> void:
	var r := 0.33
	for j in joints:
		if j.kind == "spin" and j.name.begins_with("wheel_"):
			r = j.radius; break
	wheel_angle += rad_to_deg(metres / r)

## Switch a light group ("head", "tail", "brake", "turn_l", "turn_r", "reverse" ...) on or off.
func set_light(group: String, on: bool) -> void:
	for m in lights.get(group, []):
		_light(m, on)

func light_groups() -> Array:
	return lights.keys()

func _light(m: Material, on: bool) -> void:
	if m is BaseMaterial3D:
		m.emission_enabled = true
		m.emission = Color.WHITE
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_energy_multiplier = light_energy if on else 0.0

## Pose one named joint: 0..1 of its open angle / travel ("hinge_boom_upper", "hinge_ram", "hinge_locker_l" ...).
func set_joint(joint_name: String, amount: float) -> void:
	for j in joints:
		if j.name == joint_name: _pose(j, amount)

## Turn one named joint by an angle in degrees about its axis (spinners, drums, the crane's slewing ring).
func set_joint_angle(joint_name: String, degrees: float) -> void:
	for j in joints:
		if j.name == joint_name: _turn(j, degrees)

func apply() -> void:
	for j in joints:
		if not is_instance_valid(j.node): continue
		match j.kind:
			"hinge", "slide":
				var a := _amount(j.name)
				if a >= 0.0: _pose(j, a)
			"popup": _pose(j, popup_lamps)
			"steer": _turn(j, clampf(-steer, float(j.min) if j.min != null else -45.0, float(j.max) if j.max != null else 45.0))
			"spin":
				if j.name.begins_with("wheel_"): _turn(j, wheel_angle)
			"steer_wheel": _turn(j, steer * j.ratio)

func _amount(n: String) -> float:
	if n.begins_with("hinge_door"): return doors
	if n == "hinge_hood": return hood
	if n.begins_with("hinge_trunk"): return trunk
	return -1.0                                  # work equipment: left alone, pose it with set_joint()

func _turn(j: Dictionary, degrees: float) -> void:
	var t: Transform3D = j.rest
	j.node.transform = Transform3D(t.basis * Basis(j.axis, deg_to_rad(degrees)), t.origin)

func _pose(j: Dictionary, amount: float) -> void:
	amount = clampf(amount, 0.0, 1.0)
	if j.kind == "slide":                        # steps out sideways, then runs along the body
		var a := clampf(amount / 0.12, 0.0, 1.0); var b := clampf((amount - 0.12) / 0.88, 0.0, 1.0)
		var t: Transform3D = j.rest
		j.node.transform = Transform3D(t.basis, t.origin + t.basis * (j.out * a + j.axis * (j.travel * b)))
	else:
		_turn(j, j.open * amount)
