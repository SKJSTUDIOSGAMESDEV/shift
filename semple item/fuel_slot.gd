@tool
extends Node3D
class_name FluidSlot

signal fluid_changed(current_val: float, max_val: float)
signal item_mounted_changed(item: SimpleItem)

enum SlotType {
	FUEL_CAP,            # Petrol bharne ka cap (Fuel Can)
	ENGINE_OIL_CAP,      # Engine oil dalne ka cap (Engine Oil)
	RADIATOR_WATER_CAP,  # Radiator mein pani dalne ka cap (Water Bottle)
	ITEM_RACK            # Side ya diggi rack par spare Fuel Can / Water Bottle tangne ke liye
}

@export_group("Fluid & Rack Settings")
@export var slot_type: SlotType = SlotType.FUEL_CAP:
	set(v):
		slot_type = v
		if is_inside_tree():
			_apply_default_capacity()
			if auto_build_visuals:
				_build_visuals()

@export var rack_accepted_item: SimpleItem.ItemType = SimpleItem.ItemType.FUEL_CAN
@export var custom_label: String = ""               # Khali chhodoge toh khud naam le lega
@export var pour_step_liters: float = 5.0           # 1 click mein kitna liter dalega
@export var tank_capacity: float = 100.0            # Fuel: 100L, Oil: 5L, Water: 10L
@export var auto_build_visuals: bool = true         # 3D cap / rack bracket + raycast collider khud banayega

var mounted_item: SimpleItem = null:
	set(v):
		mounted_item = v
		if is_instance_valid(_ring_mesh):
			_ring_mesh.visible = (mounted_item == null)

var is_cap_open: bool = false
var _cap_pivot: Node3D = null
var _ring_mesh: MeshInstance3D = null
var _ignore_item_id: int = -1
var _ignore_until_ms: int = 0


func _ready() -> void:
	add_to_group("fluid_slot")
	add_to_group("part_slot") # SimpleItem.gd ke saath automatic compatibility ke liye

	_apply_default_capacity()
	if auto_build_visuals:
		_build_visuals()

	if Engine.is_editor_hint():
		return

	# Agar editor mein pehle se koi SimpleItem iske andar rakha ho toh auto-mount karo
	if slot_type == SlotType.ITEM_RACK:
		for ch in get_children():
			if ch is SimpleItem:
				mount_item(ch)
				break


func _apply_default_capacity() -> void:
	if slot_type == SlotType.ENGINE_OIL_CAP and tank_capacity == 100.0:
		tank_capacity = 5.0
	elif slot_type == SlotType.RADIATOR_WATER_CAP and tank_capacity == 100.0:
		tank_capacity = 10.0


func get_display_name() -> String:
	if custom_label.strip_edges() != "":
		return custom_label
	match slot_type:
		SlotType.FUEL_CAP: return "Fuel Tank Cap"
		SlotType.ENGINE_OIL_CAP: return "Engine Oil Cap"
		SlotType.RADIATOR_WATER_CAP: return "Radiator Water Cap"
		SlotType.ITEM_RACK:
			return str(SimpleItem.ItemType.keys()[rack_accepted_item]).replace("_", " ").capitalize() + " Rack"
	return "Fluid Slot"


# ==========================================
# 1. CROSSHAIR INSPECT INFO
# ==========================================

func get_inspect_info() -> Dictionary:
	if slot_type == SlotType.ITEM_RACK:
		if is_instance_valid(mounted_item):
			return mounted_item.get_inspect_info()
		return {
			"text": "[RACK] %s" % get_display_name(),
			"color": Color(0.35, 0.88, 1.0)
		}

	var info := _read_vehicle_fluid()
	var cur: float = info["cur"]
	var mx: float = info["max"]
	var ratio := cur / maxf(mx, 0.01)

	var col := Color(0.25, 1.0, 0.35)
	if ratio <= 0.15:
		col = Color(1.0, 0.25, 0.25)
	elif ratio < 0.45:
		col = Color(1.0, 0.85, 0.2)

	return {
		"text": "%s (%.1f / %.0f L)" % [get_display_name(), cur, mx],
		"color": col
	}


# ==========================================
# 2. MAIN INTERACT / POUR / MOUNT LOGIC
# ==========================================

# Player ke USE / HAND button dabane par call karein:
func interact(held_node: Node = null, _user: Node = null) -> Dictionary:
	if slot_type == SlotType.ITEM_RACK:
		return _interact_rack(held_node)
	return _interact_cap(held_node)


func _interact_cap(held_node: Node) -> Dictionary:
	# Haath khali ho toh cap open/close hoga
	if not (held_node is SimpleItem):
		set_cap_open(not is_cap_open)
		return {
			"ok": true,
			"msg": "%s %s" % [get_display_name(), "Opened" if is_cap_open else "Closed"]
		}

	var item := held_node as SimpleItem
	var expected := SimpleItem.ItemType.FUEL_CAN
	if slot_type == SlotType.ENGINE_OIL_CAP:
		expected = SimpleItem.ItemType.ENGINE_OIL
	elif slot_type == SlotType.RADIATOR_WATER_CAP:
		expected = SimpleItem.ItemType.WATER_BOTTLE

	if item.item_type != expected:
		return { "ok": false, "msg": "Wrong fluid for %s!" % get_display_name() }

	if item.current_amount <= 0.01:
		return { "ok": false, "msg": "%s is EMPTY!" % item.item_name }

	var info := _read_vehicle_fluid()
	var cur: float = info["cur"]
	var mx: float = info["max"]
	if cur >= mx - 0.05:
		return { "ok": false, "msg": "%s is FULL!" % get_display_name() }

	if not is_cap_open:
		set_cap_open(true)

	var pour_amt := minf(pour_step_liters, minf(item.current_amount, mx - cur))
	var new_val := cur + pour_amt
	_write_vehicle_fluid(info["prop"], new_val, mx)
	item.current_amount = maxf(0.0, item.current_amount - pour_amt)
	fluid_changed.emit(new_val, mx)

	if item.current_amount <= 0.01 and item.destroy_when_empty:
		item.queue_free()

	return {
		"ok": true,
		"msg": "+%.1fL %s (%.1f / %.0fL)" % [pour_amt, get_display_name(), new_val, mx]
	}


func _interact_rack(held_node: Node) -> Dictionary:
	# 1. Rack khali hai aur haath mein sahi Can/Bottle hai -> Mount karo
	if not is_instance_valid(mounted_item):
		if not (held_node is SimpleItem):
			return { "ok": false, "msg": "Hold %s to mount" % get_display_name() }
		var ok := mount_item(held_node as SimpleItem)
		return {
			"ok": ok,
			"msg": ("Mounted %s" % (held_node as SimpleItem).item_name) if ok else ("Only %s fits here" % get_display_name())
		}

	# 2. Rack par Can/Bottle lagi hai aur haath khali hai -> Utar kar haath mein lo
	if held_node == null:
		var removed := unmount_item(get_tree().current_scene)
		return {
			"ok": removed != null,
			"detached": removed,
			"msg": ("Took %s" % removed.item_name) if removed != null else ""
		}

	return { "ok": false, "msg": "Rack occupied" }


func mount_item(item: SimpleItem) -> bool:
	if slot_type != SlotType.ITEM_RACK or mounted_item != null or not is_instance_valid(item):
		return false
	if item.item_type != rack_accepted_item:
		return false
	if item.get_instance_id() == _ignore_item_id and Time.get_ticks_msec() < _ignore_until_ms:
		return false

	mounted_item = item
	item.attach_to(self)
	item_mounted_changed.emit(item)
	return true


func unmount_item(world_root: Node, impulse: Vector3 = Vector3.ZERO) -> SimpleItem:
	if not is_instance_valid(mounted_item):
		mounted_item = null
		return null
	var it := mounted_item
	mounted_item = null
	_ignore_item_id = it.get_instance_id()
	_ignore_until_ms = Time.get_ticks_msec() + 1400
	it.detach(world_root, impulse)
	item_mounted_changed.emit(null)
	return it


func set_cap_open(open_state: bool) -> void:
	is_cap_open = open_state
	if is_instance_valid(_cap_pivot):
		var target_pos := Vector3(0.0, 0.085, -0.045) if is_cap_open else Vector3(0.0, 0.032, 0.0)
		var target_rot := deg_to_rad(-65.0) if is_cap_open else 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_cap_pivot, "position", target_pos, 0.22)
		tw.tween_property(_cap_pivot, "rotation:x", target_rot, 0.22)


# ==========================================
# 3. VEHICLE FLUID READ / WRITE SYNC
# ==========================================

func _find_parent_vehicle() -> Node:
	var cur: Node = get_parent()
	var hops := 0
	while cur != null and hops < 6:
		if cur is VehicleBody3D or cur.is_in_group("vehicle"):
			return cur
		cur = cur.get_parent()
		hops += 1
	return get_parent()


func _read_vehicle_fluid() -> Dictionary:
	var veh := _find_parent_vehicle()
	var cur_keys: Array[String] = []
	var max_keys: Array[String] = []

	match slot_type:
		SlotType.FUEL_CAP:
			cur_keys = ["fuel", "current_fuel", "gas", "tank_fuel"]
			max_keys = ["max_fuel", "fuel_capacity", "max_gas"]
		SlotType.ENGINE_OIL_CAP:
			cur_keys = ["oil", "engine_oil", "current_oil"]
			max_keys = ["max_oil", "oil_capacity"]
		SlotType.RADIATOR_WATER_CAP:
			cur_keys = ["water", "coolant", "radiator_water", "radiator"]
			max_keys = ["max_water", "max_coolant", "water_capacity"]

	var mx := tank_capacity
	if is_instance_valid(veh):
		for mk in max_keys:
			if mk in veh:
				mx = float(veh.get(mk))
				break
		for ck in cur_keys:
			if ck in veh:
				return { "prop": ck, "cur": float(veh.get(ck)), "max": mx }

		# Fallback meta agar vehicle script mein abhi oil/water variable nahi banaya ho
		var meta_k := "_fluid_%s" % cur_keys[0]
		if veh.has_meta(meta_k):
			return { "prop": cur_keys[0], "cur": float(veh.get_meta(meta_k)), "max": mx }
		return { "prop": cur_keys[0], "cur": mx * 0.5, "max": mx }

	return { "prop": cur_keys[0], "cur": 0.0, "max": mx }


func _write_vehicle_fluid(prop: String, val: float, mx: float) -> void:
	var veh := _find_parent_vehicle()
	if not is_instance_valid(veh):
		return
	var clamped := clampf(val, 0.0, mx)
	if prop in veh:
		veh.set(prop, clamped)
	else:
		veh.set_meta("_fluid_%s" % prop, clamped)


# ==========================================
# 4. PROCEDURAL 3D CAP & RACK VISUALS + COLLIDER
# ==========================================

func _make_mat(col: Color, rough: float = 0.45, metal: float = 0.4, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _build_visuals() -> void:
	var old := get_node_or_null("AutoFluidVisual")
	if old != null:
		old.free()

	_cap_pivot = null
	_ring_mesh = null

	var root := Node3D.new()
	root.name = "AutoFluidVisual"
	add_child(root)

	var radius := 0.24 if slot_type == SlotType.ITEM_RACK else 0.16

	# Layer 4 (8) Colliders (Area3D + StaticBody3D) taaki Player RayCast hamesha hit kare
	var area := Area3D.new()
	area.collision_layer = 8
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	area.set_meta("_part_slot", self)
	area.set_meta("_fluid_slot", self)
	root.add_child(area)

	var a_col := CollisionShape3D.new()
	var a_sph := SphereShape3D.new()
	a_sph.radius = radius
	a_col.shape = a_sph
	area.add_child(a_col)

	var sb := StaticBody3D.new()
	sb.collision_layer = 8
	sb.collision_mask = 0
	sb.set_meta("_part_slot", self)
	sb.set_meta("_fluid_slot", self)
	root.add_child(sb)

	var sb_col := CollisionShape3D.new()
	var sb_sph := SphereShape3D.new()
	sb_sph.radius = radius
	sb_col.shape = sb_sph
	sb.add_child(sb_col)

	if slot_type == SlotType.ITEM_RACK:
		# Metal Bracket Base + Translucent Green Indicator Ring
		var base_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.32, 0.02, 0.20)
		base_mi.mesh = bm
		base_mi.material_override = _make_mat(Color(0.18, 0.19, 0.21), 0.55, 0.7)
		base_mi.position = Vector3(0.0, -0.18, 0.0)
		root.add_child(base_mi)

		_ring_mesh = MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.16
		cyl.bottom_radius = 0.16
		cyl.height = 0.012
		cyl.radial_segments = 16
		_ring_mesh.mesh = cyl
		_ring_mesh.material_override = _make_mat(Color(0.20, 0.95, 0.45), 0.5, 0.0, 0.48)
		_ring_mesh.visible = (mounted_item == null)
		root.add_child(_ring_mesh)
		return

	# Filler Neck Pipe
	var neck := MeshInstance3D.new()
	var nc := CylinderMesh.new()
	nc.top_radius = 0.036
	nc.bottom_radius = 0.042
	nc.height = 0.045
	nc.radial_segments = 12
	neck.mesh = nc
	neck.material_override = _make_mat(Color(0.16, 0.17, 0.19), 0.5, 0.7)
	neck.position = Vector3(0.0, 0.015, 0.0)
	root.add_child(neck)

	# Screw Cap Pivot (Opens & closes smoothly)
	_cap_pivot = Node3D.new()
	_cap_pivot.name = "CapPivot"
	_cap_pivot.position = Vector3(0.0, 0.032, 0.0)
	root.add_child(_cap_pivot)

	var cap_col := Color(0.82, 0.16, 0.14) # Red = Fuel Cap
	if slot_type == SlotType.ENGINE_OIL_CAP:
		cap_col = Color(0.92, 0.70, 0.12)  # Gold = Engine Oil Cap
	elif slot_type == SlotType.RADIATOR_WATER_CAP:
		cap_col = Color(0.22, 0.62, 0.92)  # Blue/Chrome = Radiator Water Cap

	var cap_mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.045
	cm.height = 0.024
	cm.radial_segments = 14
	cap_mi.mesh = cm
	cap_mi.material_override = _make_mat(cap_col, 0.42, 0.35)
	_cap_pivot.add_child(cap_mi)

	var grip := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.075, 0.014, 0.014)
	grip.mesh = gm
	grip.material_override = _make_mat(cap_col.darkened(0.25), 0.5, 0.3)
	grip.position = Vector3(0.0, 0.014, 0.0)
	_cap_pivot.add_child(grip)
