extends Node3D
class_name DesertHighwayTrafficAndShops

# ==========================================
# INSPECTOR SLOTS: CUSTOM 3D MODELS (.TSCN)
# ==========================================
@export_group("Custom 3D Vehicle Models (.tscn)")
@export var custom_truck_scenes: Array[PackedScene] = []
@export var custom_car_scenes: Array[PackedScene] = []

@export_group("Custom Junkyard & Garage Parts (.tscn)")
@export var junkyard_part_scenes: Array[PackedScene] = []   # Junkyard ke parts ke .tscn yahan daalein!
@export var garage_part_scenes: Array[PackedScene] = []     # Garage ke parts ke .tscn
@export var custom_petrol_pump_scenes: Array[PackedScene] = []
@export var custom_garage_scenes: Array[PackedScene] = []

@export_group("Junkyard Scrap Part Condition (Low)")
@export var junkyard_min_condition: float = 4.0             # e.g. 4%, 8%, 12%
@export var junkyard_max_condition: float = 18.0
@export var junkyard_parts_count: int = 6

@export_group("5-10 KM Station & Junkyard Spacing")
@export var station_min_km: float = 5.0
@export var station_max_km: float = 10.0
@export var station_road_offset: float = 21.0
@export var fuel_price_per_step: int = 120
@export var fuel_liters_per_step: float = 10.0
@export var full_van_repair_cost: int = 1200

@export_group("Smart AI Highway Traffic (1-3 Min)")
@export var enable_highway_traffic: bool = true
@export var traffic_min_interval_sec: float = 60.0
@export var traffic_max_interval_sec: float = 180.0
@export var min_vehicles_per_wave: int = 1
@export var max_vehicles_per_wave: int = 2
@export_range(0.0, 1.0) var truck_ratio: float = 0.72
@export var traffic_spawn_dist: float = 180.0
@export var traffic_despawn_dist: float = 240.0


# ==========================================
# HELPER: INSTANTIATE REAL .TSCN PART
# ==========================================
static func create_real_part_instance(part_scenes: Array[PackedScene], filter_keyword: String = "", fallback_type: int = 0, fallback_name: String = "Car Part") -> Node3D:
	var chosen_scene: PackedScene = null
	var kw: String = filter_keyword.to_lower()

	if not part_scenes.is_empty():
		var matching: Array[PackedScene] = []
		for sc in part_scenes:
			if sc != null and (kw == "" or sc.resource_path.to_lower().contains(kw)):
				matching.append(sc)
		if not matching.is_empty():
			chosen_scene = matching[randi() % matching.size()]
		else:
			var valid_scenes: Array[PackedScene] = []
			for sc in part_scenes:
				if sc != null:
					valid_scenes.append(sc)
			if not valid_scenes.is_empty():
				chosen_scene = valid_scenes[randi() % valid_scenes.size()]

	if chosen_scene != null:
		var inst: Node = chosen_scene.instantiate()
		if inst is Node3D:
			var n3d: Node3D = inst as Node3D
			if n3d is SimplePart:
				(n3d as SimplePart).is_mounted = false
			return n3d
		elif inst != null:
			inst.queue_free()

	var sp := SimplePart.new()
	sp.name = fallback_name.replace(" ", "_")
	sp.part_type = fallback_type as SimplePart.PartType
	sp.part_name = fallback_name

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.55, 0.45, 0.55)
	mi.mesh = bm
	sp.add_child(mi)

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.55, 0.45, 0.55)
	col.shape = bs
	sp.add_child(col)
	return sp


# ==========================================
# PAID SHOP DISPLAY (PETROL PUMP & GARAGE ITEMS / PARTS)
# ==========================================
class PaidShopDisplay extends StaticBody3D:
	var item_label: String = ""
	var price: int = 250
	var is_part: bool = false
	var item_type: int = 0
	var part_scenes_ref: Array[PackedScene] = []
	var part_keyword: String = ""
	var fallback_part_type: int = 0
	var fallback_part_name: String = ""

	func setup_item(p_label: String, p_price: int, p_itype: int, pos: Vector3) -> void:
		item_label = p_label
		price = p_price
		is_part = false
		item_type = p_itype
		global_position = pos
		add_to_group("fluid_slot")

		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.55, 0.65, 0.55)
		col.shape = box
		add_child(col)

		var preview_it := SimpleItem.new()
		preview_it.item_type = p_itype as SimpleItem.ItemType
		preview_it.freeze = true
		preview_it.collision_layer = 0
		preview_it.collision_mask = 0
		add_child(preview_it)
		preview_it.position = Vector3(0, 0.18, 0)

	func setup_part(p_label: String, p_price: int, p_scenes: Array[PackedScene], p_kw: String, p_ftype: int, pos: Vector3) -> void:
		item_label = p_label
		price = p_price
		is_part = true
		part_scenes_ref = p_scenes
		part_keyword = p_kw
		fallback_part_type = p_ftype
		fallback_part_name = p_label
		global_position = pos
		add_to_group("fluid_slot")

		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.75, 0.75, 0.75)
		col.shape = box
		add_child(col)

		var preview_node: Node3D = DesertHighwayTrafficAndShops.create_real_part_instance(part_scenes_ref, part_keyword, fallback_part_type, fallback_part_name)
		if preview_node is RigidBody3D:
			(preview_node as RigidBody3D).freeze = true
			(preview_node as RigidBody3D).collision_layer = 0
			(preview_node as RigidBody3D).collision_mask = 0
		add_child(preview_node)
		preview_node.position = Vector3(0, 0.25, 0)

	func get_inspect_info() -> Dictionary:
		return {
			"text": "🏷️ %s — Price: ₹%d [Tap USE / GRAB to Buy]" % [item_label, price],
			"color": Color(1.0, 0.85, 0.30)
		}

	func interact(_item_arg = null, user: Node = null) -> Dictionary:
		var p: Node = user if is_instance_valid(user) else get_tree().get_first_node_in_group("P")
		if not is_instance_valid(p):
			return { "msg": "Player not found" }

		var cur_money: int = int(p.get("player_money")) if ("player_money" in p) else 0
		if cur_money < price:
			return { "msg": "❌ Paisa kam hai! (₹%d chahiye, aapke paas ₹%d)" % [price, cur_money] }

		if p.has_method("add_money"):
			p.call("add_money", -price)

		var root: Node = get_tree().current_scene
		if root != null:
			if not is_part:
				var it := SimpleItem.new()
				it.item_type = item_type as SimpleItem.ItemType
				root.add_child(it)
				it.global_position = global_position + Vector3(0, 0.45, 0)
				if p.has_method("pick_up_item"):
					p.call("pick_up_item", it)
			else:
				var real_part: Node3D = DesertHighwayTrafficAndShops.create_real_part_instance(part_scenes_ref, part_keyword, fallback_part_type, fallback_part_name)
				root.add_child(real_part)
				real_part.global_position = global_position + Vector3(0, 0.55, 0)
				if real_part is RigidBody3D:
					var rb: RigidBody3D = real_part as RigidBody3D
					rb.freeze = false
					rb.collision_layer = 1
					rb.collision_mask = 1
				if p.has_method("pick_up_item"):
					p.call("pick_up_item", real_part)

		queue_free()
		return { "msg": "✅ Bought %s (-₹%d)" % [item_label, price] }


# ==========================================
# GARAGE FULL VAN FIX BAY
# ==========================================
class GarageRepairBay extends StaticBody3D:
	var repair_cost: int = 1200
	var _cooldown_ms: int = 0

	func setup(pos: Vector3, p_cost: int = 1200) -> void:
		global_position = pos
		repair_cost = p_cost
		add_to_group("fluid_slot")

		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.2, 2.2, 1.2)
		col.shape = box
		col.position.y = 1.1
		add_child(col)

		var m_blue := StandardMaterial3D.new(); m_blue.albedo_color = Color(0.10, 0.34, 0.68)
		var m_scr := StandardMaterial3D.new(); m_scr.albedo_color = Color(0.15, 0.95, 0.55); m_scr.emission_enabled = true; m_scr.emission = Color(0.15, 0.95, 0.55); m_scr.emission_energy_multiplier = 1.8

		var cab := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.85, 1.85, 0.65)
		cab.mesh = bm; cab.material_override = m_blue; cab.position.y = 0.92; cab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(cab)

		var scr := MeshInstance3D.new(); var sm := BoxMesh.new(); sm.size = Vector3(0.65, 0.42, 0.68)
		scr.mesh = sm; scr.material_override = m_scr; scr.position.y = 1.42; scr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(scr)

		var area := Area3D.new()
		area.collision_layer = 0
		area.collision_mask = 1
		var acol := CollisionShape3D.new()
		var abox := BoxShape3D.new()
		abox.size = Vector3(7.5, 4.0, 10.5)
		acol.shape = abox
		acol.position = Vector3(-2.5, 2.0, 0.0)
		area.add_child(acol)
		add_child(area)
		area.body_entered.connect(_on_van_entered_garage)

	func _on_van_entered_garage(body: Node) -> void:
		if not is_instance_valid(body):
			return
		if body.is_in_group("vehicle") or body is VehicleBody3D:
			var p: Node = get_tree().get_first_node_in_group("P")
			var res: Dictionary = interact(null, p)
			if is_instance_valid(p) and p.has_method("show_toast") and str(res.get("msg", "")) != "":
				p.call("show_toast", str(res.get("msg", "")), Color(0.35, 1.0, 0.55))

	func get_inspect_info() -> Dictionary:
		return {
			"text": "🔧 GARAGE FULL VAN FIX — Complete Repair & Dent Fix (₹%d) [Aim & Tap USE]" % repair_cost,
			"color": Color(0.35, 0.95, 1.0)
		}

	func interact(_item_arg = null, user: Node = null) -> Dictionary:
		var now: int = Time.get_ticks_msec()
		if now < _cooldown_ms:
			return { "msg": "" }
		_cooldown_ms = now + 2500

		var p: Node = user if is_instance_valid(user) else get_tree().get_first_node_in_group("P")
		var target_veh: Node3D = null
		for v in get_tree().get_nodes_in_group("vehicle"):
			if v is Node3D and (v as Node3D).global_position.distance_to(global_position) <= 14.0:
				target_veh = v as Node3D
				break

		if target_veh == null:
			return { "msg": "⚠️ Pehle Van ko Garage ke andar park karein!" }

		var cur_money: int = int(p.get("player_money")) if (is_instance_valid(p) and ("player_money" in p)) else 0
		if cur_money < repair_cost:
			return { "msg": "❌ Full Van Fix ke liye ₹%d chahiye! (Balance: ₹%d)" % [repair_cost, cur_money] }

		if is_instance_valid(p) and p.has_method("add_money"):
			p.call("add_money", -repair_cost)

		for prop in ["health", "hp", "vehicle_hp", "max_health", "engine_health", "body_health"]:
			if prop in target_veh:
				target_veh.set(prop, 100.0 if prop != "hp" else 500)
		if "engine_heat" in target_veh:
			target_veh.set("engine_heat", 35.0)
		for f_prop in ["oil", "engine_oil", "water", "coolant", "radiator_water"]:
			if f_prop in target_veh:
				target_veh.set(f_prop, 100.0)

		if "_body_chassis_condition" in target_veh:
			target_veh.set("_body_chassis_condition", 100.0)
		if target_veh.has_method("_restore_softbody_for_part"):
			target_veh.call("_restore_softbody_for_part", null, 1.0, true)

		for sp_node in target_veh.find_children("*", "SimplePart", true, false):
			var sp: SimplePart = sp_node as SimplePart
			sp.condition = 100.0

		if target_veh.has_method("_refresh_parts"):
			target_veh.call("_refresh_parts")

		return { "msg": "✅ COMPLETE VAN FIXED! Body, Engine & All Parts 100% (-₹%d)" % repair_cost }


# ==========================================
# AAA PETROL PUMP FUEL DISPENSER
# ==========================================
class PaidFuelDispenser extends StaticBody3D:
	var price_per_step: int = 120
	var liters_per_step: float = 10.0

	func setup(pos: Vector3, p_price: int = 120, p_liters: float = 10.0, build_mesh: bool = true) -> void:
		global_position = pos
		price_per_step = p_price
		liters_per_step = p_liters
		add_to_group("fluid_slot")

		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.1, 2.3, 1.1)
		col.shape = box
		col.position.y = 1.15
		add_child(col)

		if build_mesh:
			var m_red := StandardMaterial3D.new(); m_red.albedo_color = Color(0.84, 0.14, 0.12)
			var m_wht := StandardMaterial3D.new(); m_wht.albedo_color = Color(0.92, 0.93, 0.95)
			var m_scr := StandardMaterial3D.new(); m_scr.albedo_color = Color(0.1, 0.95, 0.48); m_scr.emission_enabled = true; m_scr.emission = Color(0.1, 0.9, 0.45); m_scr.emission_energy_multiplier = 2.0

			var body_m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.78, 1.95, 0.56)
			body_m.mesh = bm; body_m.material_override = m_red; body_m.position.y = 1.05; body_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(body_m)

			var top_m := MeshInstance3D.new(); var tm := BoxMesh.new(); tm.size = Vector3(0.82, 0.30, 0.60)
			top_m.mesh = tm; top_m.material_override = m_wht; top_m.position.y = 2.05; top_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(top_m)

			var meter_m := MeshInstance3D.new(); var mm := BoxMesh.new(); mm.size = Vector3(0.58, 0.36, 0.60)
			meter_m.mesh = mm; meter_m.material_override = m_scr; meter_m.position.y = 1.50; meter_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(meter_m)

	func get_inspect_info() -> Dictionary:
		return {
			"text": "⛽ PETROL PUMP — +%.0fL Fuel (₹%d) [Aim & Tap USE]" % [liters_per_step, price_per_step],
			"color": Color(0.35, 1.0, 0.55)
		}

	func interact(_item_arg = null, user: Node = null) -> Dictionary:
		var p: Node = user if is_instance_valid(user) else get_tree().get_first_node_in_group("P")
		if not is_instance_valid(p):
			return { "msg": "Player not found" }

		var cur_money: int = int(p.get("player_money")) if ("player_money" in p) else 0
		if cur_money < price_per_step:
			return { "msg": "❌ Petrol ke liye ₹%d chahiye!" % price_per_step }

		var target_veh: Node3D = null
		for v in get_tree().get_nodes_in_group("vehicle"):
			if v is Node3D and (v as Node3D).global_position.distance_to(global_position) <= 12.0:
				target_veh = v as Node3D
				break

		if target_veh == null:
			return { "msg": "⚠️ Gadi ko Petrol Pump ke paas park karein!" }

		for prop in ["fuel", "current_fuel", "gas", "tank_fuel"]:
			if prop in target_veh:
				var cur_f: float = float(target_veh.get(prop))
				var max_f: float = 100.0
				for mp in ["max_fuel", "fuel_capacity", "max_gas"]:
					if mp in target_veh:
						max_f = float(target_veh.get(mp))
						break
				if cur_f >= max_f - 0.1:
					return { "msg": "⛽ Tank pehle se FULL hai!" }

				if p.has_method("add_money"):
					p.call("add_money", -price_per_step)
				var next_f: float = minf(max_f, cur_f + liters_per_step)
				target_veh.set(prop, next_f)
				return { "msg": "⛽ Filled +%.0fL Petrol (-₹%d) | Tank: %.0f/%.0fL" % [liters_per_step, price_per_step, next_f, max_f] }

		return { "msg": "Vehicle mein fuel tank nahi mila!" }


# ==========================================
# SMART AI HIGHWAY VEHICLE (OPTIMIZED FOR MOBILE FPS)
# ==========================================
class HighwayTrafficVehicle extends RigidBody3D:
	var is_truck: bool = true
	var dir_sign: int = 1
	var base_lane_offset: float = 2.6
	var current_lane_offset: float = 2.6
	var cruise_speed: float = 13.5
	var current_speed: float = 13.5
	var current_z: float = 0.0
	var cargo_dropped: bool = false
	var part_scenes_ref: Array[PackedScene] = []
	var engine_sfx: AudioStreamPlayer3D = null
	var horn_sfx: AudioStreamPlayer3D = null
	var wheels: Array[Node3D] = []
	var headlights: Array[SpotLight3D] = []
	var _ai_scan_timer: float = 0.0
	var _avoid_side: float = 0.0
	var _horn_cd: float = 0.0
	var _lights_on: bool = false

	func setup(p_is_truck: bool, p_dir: int, start_z: float, eng_stream: AudioStream, horn_stream: AudioStream, p_part_scenes: Array[PackedScene], custom_models: Array[PackedScene]) -> void:
		is_truck = p_is_truck
		dir_sign = p_dir
		current_z = start_z
		part_scenes_ref = p_part_scenes
		base_lane_offset = 2.6 if dir_sign > 0 else -2.6
		current_lane_offset = base_lane_offset
		cruise_speed = randf_range(11.5, 15.0) if is_truck else randf_range(16.0, 21.0)
		current_speed = cruise_speed

		add_to_group("traffic_vehicle")
		mass = 3800.0 if is_truck else 1350.0
		contact_monitor = true
		max_contacts_reported = 2
		body_entered.connect(_on_vehicle_collision)

		var wx: float = WorldRoadMath.get_road_x(current_z) + current_lane_offset
		var wy: float = WorldRoadMath.get_road_y(current_z) + 0.95
		global_position = Vector3(wx, wy, current_z)

		var used_custom: bool = false
		if not custom_models.is_empty():
			var sc: PackedScene = custom_models[randi() % custom_models.size()]
			if sc != null:
				var inst: Node = sc.instantiate()
				if inst is Node3D:
					var model_root: Node3D = inst as Node3D
					if model_root is RigidBody3D:
						(model_root as RigidBody3D).freeze = true
						(model_root as RigidBody3D).collision_layer = 0
						(model_root as RigidBody3D).collision_mask = 0
					add_child(model_root)
					for ch in model_root.find_children("*", "Node3D", true, false):
						var nm: String = ch.name.to_lower()
						if nm.contains("wheel") or nm.contains("tyre") or nm.contains("tire"):
							wheels.append(ch as Node3D)
					used_custom = true

		var has_col: bool = false
		for c in get_children():
			if c is CollisionShape3D:
				has_col = true
				break
		if not has_col:
			var col := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(2.35, 2.4, 6.8) if is_truck else Vector3(1.85, 1.35, 4.1)
			col.shape = box
			col.position.y = 1.2 if is_truck else 0.7
			add_child(col)

		if not used_custom:
			_build_fallback_vehicle_mesh()

		var fz: float = -3.4 if is_truck else -2.1
		var sp := SpotLight3D.new()
		sp.position = Vector3(0.0, 1.0, fz)
		sp.light_color = Color(1.0, 0.95, 0.82)
		sp.light_energy = 5.5
		sp.spot_range = 34.0
		sp.spot_angle = 44.0
		sp.shadow_enabled = false
		sp.visible = false
		add_child(sp)
		headlights.append(sp)

		engine_sfx = AudioStreamPlayer3D.new(); engine_sfx.max_distance = 50.0; engine_sfx.stream = eng_stream; add_child(engine_sfx); engine_sfx.play()
		horn_sfx = AudioStreamPlayer3D.new(); horn_sfx.max_distance = 65.0; horn_sfx.stream = horn_stream; add_child(horn_sfx)

	func _mat(c: Color) -> StandardMaterial3D:
		var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.6; return m

	func _build_fallback_vehicle_mesh() -> void:
		var m_blk := _mat(Color(0.10, 0.11, 0.12))
		if is_truck:
			var cab_col: Color = [Color(0.82, 0.28, 0.12), Color(0.16, 0.44, 0.76), Color(0.88, 0.68, 0.16)][randi() % 3]
			var cab := MeshInstance3D.new(); var bm1 := BoxMesh.new(); bm1.size = Vector3(2.25, 2.1, 2.0)
			cab.mesh = bm1; cab.material_override = _mat(cab_col); cab.position = Vector3(0, 1.25, -2.2); cab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(cab)
			var container := MeshInstance3D.new(); var bm2 := BoxMesh.new(); bm2.size = Vector3(2.35, 2.3, 4.6)
			container.mesh = bm2; container.material_override = _mat(Color(0.32, 0.36, 0.42)); container.position = Vector3(0, 1.45, 1.1); container.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(container)
			for wx in [-1.1, 1.1]:
				for wz in [-2.3, 2.3]:
					var wm := MeshInstance3D.new(); var cm := BoxMesh.new(); cm.size = Vector3(0.32, 0.9, 0.9)
					wm.mesh = cm; wm.material_override = m_blk; wm.position = Vector3(wx, 0.48, wz); wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(wm); wheels.append(wm)
		else:
			var car_col: Color = [Color(0.85, 0.86, 0.88), Color(0.72, 0.16, 0.16), Color(0.18, 0.22, 0.28)][randi() % 3]
			var body_m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.8, 0.72, 4.0)
			body_m.mesh = bm; body_m.material_override = _mat(car_col); body_m.position = Vector3(0, 0.62, 0); body_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(body_m)
			for wx in [-0.88, 0.88]:
				for wz in [-1.25, 1.25]:
					var wm := MeshInstance3D.new(); var cm := BoxMesh.new(); cm.size = Vector3(0.24, 0.7, 0.7)
					wm.mesh = cm; wm.material_override = m_blk; wm.position = Vector3(wx, 0.36, wz); wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(wm); wheels.append(wm)

	func _on_vehicle_collision(other: Node) -> void:
		if is_instance_valid(horn_sfx) and not horn_sfx.playing: horn_sfx.play()
		if is_truck and not cargo_dropped and (other is VehicleBody3D or other.is_in_group("vehicle") or other.is_in_group("P")):
			if randf() < 0.78:
				cargo_dropped = true
				call_deferred("_drop_truck_accident_cargo")

	func _drop_truck_accident_cargo() -> void:
		var root: Node = get_tree().current_scene
		if root == null: return
		for i in range(randi_range(2, 3)):
			var offset := Vector3(randf_range(-2.2, 2.2), 1.6, randf_range(-2.5, 2.5))
			if randf() < 0.60:
				var it := SimpleItem.new()
				var pool: Array = [SimpleItem.ItemType.FUEL_CAN, SimpleItem.ItemType.ENGINE_OIL, SimpleItem.ItemType.REPAIR_KIT, SimpleItem.ItemType.FOOD_CAN, SimpleItem.ItemType.WATER_BOTTLE]
				it.item_type = pool[randi() % pool.size()]
				root.add_child(it); it.global_position = global_position + offset
			else:
				var real_sp: Node3D = DesertHighwayTrafficAndShops.create_real_part_instance(part_scenes_ref, "", 0, "Truck Spare Part")
				root.add_child(real_sp); real_sp.global_position = global_position + offset
				if real_sp is RigidBody3D:
					var rb: RigidBody3D = real_sp as RigidBody3D
					rb.freeze = false; rb.collision_layer = 1; rb.collision_mask = 1

	func _scan_ahead_and_decide_overtake() -> void:
		if get_world_3d() == null: return
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var fwd: Vector3 = -global_transform.basis.z; fwd.y = 0.0
		if fwd.length_squared() < 0.01: return
		fwd = fwd.normalized()
		var orig: Vector3 = global_position + Vector3(0.0, 1.0, 0.0) + fwd * (3.8 if is_truck else 2.4)
		var q := PhysicsRayQueryParameters3D.create(orig, orig + fwd * 25.0, 1); q.exclude = [get_rid()]
		var res: Dictionary = space.intersect_ray(q)
		var blocked: bool = false
		if not res.is_empty() and res.get("collider") is Node:
			var nm: String = (res.get("collider") as Node).name.to_lower()
			if not nm.contains("terrain") and not nm.contains("chunk"):
				blocked = true
		if blocked:
			if _horn_cd <= 0.0 and is_instance_valid(horn_sfx) and not horn_sfx.playing:
				horn_sfx.play(); _horn_cd = 4.5
			_avoid_side = -1.0 if base_lane_offset > 0.0 else 1.0
		else:
			_avoid_side = 0.0

	func _physics_process(delta: float) -> void:
		if cargo_dropped: return
		if _horn_cd > 0.0: _horn_cd -= delta
		_ai_scan_timer -= delta
		if _ai_scan_timer <= 0.0:
			_ai_scan_timer = 0.35
			_scan_ahead_and_decide_overtake()
			var is_nt: bool = false
			for sun in get_tree().current_scene.find_children("*", "DirectionalLight3D", true, false):
				var dl: DirectionalLight3D = sun as DirectionalLight3D
				if dl.light_energy < 0.42 or dl.global_transform.basis.z.y < 0.05: is_nt = true; break
			if _lights_on != is_nt:
				_lights_on = is_nt
				for sp in headlights:
					if is_instance_valid(sp): sp.visible = is_nt

		var desired_offset: float = clampf(base_lane_offset + (_avoid_side * 4.4), -5.8, 5.8)
		current_lane_offset = lerpf(current_lane_offset, desired_offset, clampf(delta * 3.8, 0.0, 1.0))
		current_speed = lerpf(current_speed, (cruise_speed * 0.72) if absf(_avoid_side) > 0.1 else cruise_speed, clampf(delta * 3.0, 0.0, 1.0))
		current_z += float(dir_sign) * current_speed * delta

		var road_pt: Vector3 = WorldRoadMath.get_road_point(current_z)
		var right_v: Vector3 = WorldRoadMath.get_road_right(current_z)
		var tangent: Vector3 = WorldRoadMath.get_road_tangent(current_z) * float(dir_sign)
		global_position = global_position.lerp(road_pt + right_v * current_lane_offset + Vector3(0.0, 0.22, 0.0), clampf(delta * 8.0, 0.0, 1.0))
		if tangent.length_squared() > 0.01:
			look_at(global_position + (tangent + right_v * ((desired_offset - current_lane_offset) * 0.15)).normalized(), Vector3.UP)
		for w in wheels:
			if is_instance_valid(w): w.rotate_x(-current_speed * delta * 2.2)


# ==========================================
# MAIN MANAGER: AAA PETROL PUMP, GARAGE & TARPAULIN JUNKYARD
# ==========================================
var _spawned_stations: Dictionary = {}
var _station_z_list: Array[float] = []
var _next_station_z: float = 5200.0
var _active_vehicles: Array[HighwayTrafficVehicle] = []
var _traffic_wave_timer: float = 0.0
var _station_check_timer: float = 0.0
var _eng_wav: AudioStreamWAV = null
var _horn_wav: AudioStreamWAV = null


func _ready() -> void:
	_build_vehicle_audio()
	# First Junkyard at 180m, Petrol Pump at 420m, Garage at 680m so you can test all 3 right away, then every 5-10 KM!
	_station_z_list.append(180.0) # Junkyard (idx % 3 == 2 -> put at 180m by starting index offset)
	_station_z_list.append(420.0)
	_station_z_list.append(680.0)
	_next_station_z = randf_range(station_min_km * 1000.0, station_max_km * 1000.0)
	_station_z_list.append(_next_station_z)
	_traffic_wave_timer = randf_range(traffic_min_interval_sec, traffic_max_interval_sec)

	# Auto-fallback to LiveWorldGenerator's extra_part_scenes if Inspector slots are left empty
	if get_tree() != null and get_tree().current_scene != null:
		for ch in get_tree().current_scene.find_children("*", "Node", true, false):
			if "extra_part_scenes" in ch:
				var arr = ch.get("extra_part_scenes")
				if arr is Array and not arr.is_empty():
					if garage_part_scenes.is_empty():
						for sc in arr:
							if sc is PackedScene: garage_part_scenes.append(sc)
					if junkyard_part_scenes.is_empty():
						for sc in arr:
							if sc is PackedScene: junkyard_part_scenes.append(sc)
					break


func _build_vehicle_audio() -> void:
	var rate: int = 16000 # Optimized sample rate for mobile
	var eng_s := PackedFloat32Array(); eng_s.resize(int(0.8 * rate))
	for i in range(eng_s.size()):
		var t: float = float(i) / float(rate)
		eng_s[i] = (sin(TAU * 52.0 * t) * 0.55 + sin(TAU * 104.0 * t) * 0.25) * 0.45
	_eng_wav = AudioStreamWAV.new(); _eng_wav.format = AudioStreamWAV.FORMAT_16_BITS; _eng_wav.mix_rate = rate; _eng_wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var buf := PackedByteArray(); buf.resize(eng_s.size() * 2)
	for i in range(eng_s.size()): buf.encode_s16(i * 2, int(clampf(eng_s[i], -1.0, 1.0) * 32767.0))
	_eng_wav.data = buf

	var hrn_s := PackedFloat32Array(); hrn_s.resize(int(0.55 * rate))
	for i in range(hrn_s.size()):
		var t: float = float(i) / float(rate)
		hrn_s[i] = (sin(TAU * 185.0 * t) * 0.5 + sin(TAU * 233.0 * t) * 0.4) * sin((t / 0.55) * PI) * 0.7
	_horn_wav = AudioStreamWAV.new(); _horn_wav.format = AudioStreamWAV.FORMAT_16_BITS; _horn_wav.mix_rate = rate
	var hbuf := PackedByteArray(); hbuf.resize(hrn_s.size() * 2)
	for i in range(hrn_s.size()): hbuf.encode_s16(i * 2, int(clampf(hrn_s[i], -1.0, 1.0) * 32767.0))
	_horn_wav.data = hbuf


func _process(delta: float) -> void:
	var tracker: Node3D = _get_tracker()
	if not is_instance_valid(tracker): return
	var pz: float = tracker.global_position.z

	_station_check_timer -= delta
	if _station_check_timer <= 0.0:
		_station_check_timer = 0.65
		while _next_station_z < absf(pz) + 12000.0:
			_next_station_z += randf_range(station_min_km * 1000.0, station_max_km * 1000.0)
			_station_z_list.append(_next_station_z)

		for idx in range(_station_z_list.size()):
			var target_z: float = _station_z_list[idx] * (1.0 if pz >= -50.0 else -1.0)
			var dist_z: float = absf(target_z - pz)
			if dist_z <= 280.0 and not _spawned_stations.has(idx):
				_spawn_service_station_at(idx, target_z)
			elif dist_z > 380.0 and _spawned_stations.has(idx):
				var old_st = _spawned_stations[idx]
				if is_instance_valid(old_st): old_st.queue_free()
				_spawned_stations.erase(idx)

	if enable_highway_traffic:
		for i in range(_active_vehicles.size() - 1, -1, -1):
			var v: HighwayTrafficVehicle = _active_vehicles[i]
			if not is_instance_valid(v): _active_vehicles.remove_at(i)
			elif absf(v.global_position.z - pz) > traffic_despawn_dist:
				v.queue_free(); _active_vehicles.remove_at(i)

		_traffic_wave_timer -= delta
		if _traffic_wave_timer <= 0.0:
			_traffic_wave_timer = randf_range(traffic_min_interval_sec, traffic_max_interval_sec)
			var wave_count: int = randi_range(mini(min_vehicles_per_wave, max_vehicles_per_wave), maxi(min_vehicles_per_wave, max_vehicles_per_wave))
			for w in range(wave_count):
				var dir_s: int = 1 if randf() < 0.5 else -1
				var spawn_z: float = pz + ((traffic_spawn_dist + float(w) * 28.0) if dir_s < 0 else -(traffic_spawn_dist * 0.75 + float(w) * 28.0))
				var is_trk: bool = randf() < truck_ratio
				var veh := HighwayTrafficVehicle.new()
				add_child(veh)
				veh.setup(is_trk, dir_s, spawn_z, _eng_wav, _horn_wav, junkyard_part_scenes, custom_truck_scenes if is_trk else custom_car_scenes)
				_active_vehicles.append(veh)


func _get_tracker() -> Node3D:
	for v in get_tree().get_nodes_in_group("vehicle"):
		if is_instance_valid(v) and ("is_occupied" in v) and v.get("is_occupied") == true:
			return v as Node3D
	return get_tree().get_first_node_in_group("P") as Node3D


func _box_part(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = sz
	mi.mesh = bm; mi.material_override = mat; mi.position = pos; mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _mat(c: Color, rough: float = 0.70, metal: float = 0.20, emit: Color = Color.BLACK, epwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = rough; m.metallic = metal
	if epwr > 0.0:
		m.emission_enabled = true; m.emission = emit; m.emission_energy_multiplier = epwr
	return m


func _spawn_service_station_at(station_idx: int, wz: float) -> void:
	var road_pt: Vector3 = WorldRoadMath.get_road_point(wz)
	var right_v: Vector3 = WorldRoadMath.get_road_right(wz)
	var side: float = 1.0 if (station_idx % 2 == 0) else -1.0
	var station_pos: Vector3 = road_pt + right_v * (side * (WorldRoadMath.road_half_width + station_road_offset))

	var to_road: Vector3 = -right_v * side
	var yaw: float = atan2(-to_road.x, -to_road.z)

	# 5-Point Ground Check so building NEVER sinks into desert sand
	var max_y: float = road_pt.y
	var sample_offsets: Array[Vector2] = [Vector2(0, 0), Vector2(-10, -14), Vector2(10, -14), Vector2(-10, 14), Vector2(10, 14)]
	for off in sample_offsets:
		var ro := Vector2(off.x * cos(yaw) - off.y * sin(yaw), off.x * sin(yaw) + off.y * cos(yaw))
		var sx: float = station_pos.x + ro.x
		var sz: float = station_pos.z + ro.y
		var road_h: float = WorldRoadMath.get_road_y(sz)
		var clamped_h: float = clampf(WorldRoadMath.get_terrain_height(sx, sz), road_h - 3.2, road_h + 3.8)
		if clamped_h > max_y: max_y = clamped_h

	station_pos.y = max_y + 0.12

	var st_root := Node3D.new()
	st_root.name = "AAAServiceComplex_%d" % station_idx
	add_child(st_root)
	st_root.global_position = station_pos
	st_root.rotation.y = yaw

	# Concrete Platform + Drive-up Ramp
	var pad_body := StaticBody3D.new(); pad_body.collision_layer = 1
	var pad_col := CollisionShape3D.new(); var pad_box := BoxShape3D.new(); pad_box.size = Vector3(20.0, 3.0, 28.0)
	pad_col.shape = pad_box; pad_col.position.y = -1.5; pad_body.add_child(pad_col); st_root.add_child(pad_body)
	_box_part(st_root, Vector3(20.0, 3.0, 28.0), Vector3(0, -1.48, 0), _mat(Color(0.24, 0.25, 0.27), 0.9, 0.05))

	var ramp_body := StaticBody3D.new(); ramp_body.collision_layer = 1
	var ramp_col := CollisionShape3D.new(); var ramp_box := BoxShape3D.new(); ramp_box.size = Vector3(6.5, 0.5, 24.0)
	ramp_col.shape = ramp_box; ramp_col.position = Vector3(-12.5, -0.75, 0.0); ramp_col.rotation_degrees = Vector3(0, 0, 14.0)
	ramp_body.add_child(ramp_col); st_root.add_child(ramp_body)
	_box_part(st_root, Vector3(6.5, 0.5, 24.0), Vector3(-12.5, -0.75, 0.0), _mat(Color(0.22, 0.23, 0.25), 0.9, 0.05), Vector3(0, 0, 14.0))

	# idx 0 = Junkyard (180m), idx 1 = Petrol Pump (420m), idx 2 = Garage (680m), then cycles!
	var poi_type: int = station_idx % 3
	if poi_type == 0:
		_build_aaa_junkyard(st_root, station_idx)
	elif poi_type == 1:
		_build_aaa_petrol_pump(st_root, station_idx)
	else:
		_build_aaa_mechanic_garage(st_root, station_idx)

	_spawned_stations[station_idx] = st_root


# ==========================================
# 1. INBUILT AAA JUNKYARD: CHOTA TARPAULIN CANOPY + BEECH ME JUNK KA DHER + AASPAAS LOW-CONDITION .TSCN PARTS
# ==========================================
func _build_aaa_junkyard(root: Node3D, seed_id: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = hash(seed_id * 911)

	# Materials (Tarpaulin Blue/Orange, Bamboo/Iron Poles, Rusted Scrap Heap)
	var m_tarp_blue := _mat(Color(0.12, 0.34, 0.68), 0.85, 0.05)
	var m_tarp_orange := _mat(Color(0.84, 0.38, 0.10), 0.85, 0.05)
	var m_pole := _mat(Color(0.28, 0.22, 0.16), 0.90, 0.15)
	var m_rust_dark := _mat(Color(0.36, 0.19, 0.12), 0.92, 0.35)
	var m_rust_mid := _mat(Color(0.48, 0.27, 0.16), 0.88, 0.40)
	var m_scrap_grey := _mat(Color(0.26, 0.28, 0.31), 0.85, 0.50)
	var m_tyre_blk := _mat(Color(0.09, 0.09, 0.10), 0.95, 0.05)

	# A. 2 Chota Tarpaulin (Tirpal) Canopies (Left & Right side)
	var tarp_centers: Array[Vector3] = [Vector3(-1.5, 0.0, -6.5), Vector3(1.5, 0.0, 6.5)]
	for t_idx in range(tarp_centers.size()):
		var tc: Vector3 = tarp_centers[t_idx]
		var tarp_mat: StandardMaterial3D = m_tarp_blue if t_idx == 0 else m_tarp_orange
		# 4 Corner Poles (Short front, tall back for slanted tirpal look)
		_box_part(root, Vector3(0.14, 2.3, 0.14), tc + Vector3(-2.1, 1.15, -2.2), m_pole)
		_box_part(root, Vector3(0.14, 2.3, 0.14), tc + Vector3(-2.1, 1.15, 2.2), m_pole)
		_box_part(root, Vector3(0.14, 2.8, 0.14), tc + Vector3(2.1, 1.40, -2.2), m_pole)
		_box_part(root, Vector3(0.14, 2.8, 0.14), tc + Vector3(2.1, 1.40, 2.2), m_pole)
		# Slanted Tarpaulin Roof Sheet
		_box_part(root, Vector3(4.6, 0.07, 4.8), tc + Vector3(0.0, 2.55, 0.0), tarp_mat, Vector3(0.0, 0.0, -7.0))

	# B. Beech Mein Bada "Junk Ka Dher" (Central Scrap & Wreckage Pile - Zero extra physics bodies for high FPS!)
	var heap_center := Vector3(1.2, 0.0, 0.0)
	# Base mound of crushed metal & rusted sheets
	_box_part(root, Vector3(4.8, 0.65, 5.2), heap_center + Vector3(0.0, 0.32, 0.0), m_rust_dark, Vector3(2, 14, -3))
	_box_part(root, Vector3(3.6, 0.75, 3.8), heap_center + Vector3(0.3, 0.85, -0.2), m_scrap_grey, Vector3(-5, -22, 6))
	# Crushed car shell on top of junk heap
	_box_part(root, Vector3(1.9, 0.85, 3.4), heap_center + Vector3(-0.2, 1.35, 0.3), m_rust_mid, Vector3(12, 35, -18))
	# Stacked old tyres & scrap drums around heap
	for ty_i in range(4):
		var ang: float = float(ty_i) * 1.55
		var tp := heap_center + Vector3(cos(ang) * 2.4, 0.25 + float(ty_i % 2) * 0.25, sin(ang) * 2.4)
		_box_part(root, Vector3(0.75, 0.35, 0.75), tp, m_tyre_blk, Vector3(rng.randf_range(-10, 10), rng.randf_range(0, 90), rng.randf_range(-10, 10)))

	# C. Junk ke Dher ke Aaspaas aur Tarpaulin ke Neeche Custom .TSCN Parts (Low Condition: 4%, 8%, 12%, etc.)
	var min_c: float = minf(junkyard_min_condition, junkyard_max_condition)
	var max_c: float = maxf(junkyard_min_condition, junkyard_max_condition)
	var spawned_rbs: Array[RigidBody3D] = []

	var spot_offsets: Array[Vector3] = [
		Vector3(-1.5, 0.55, -6.5), # Under Tarpaulin 1
		Vector3(-2.4, 0.55, -5.2), # Near Tarpaulin 1
		Vector3(1.5, 0.55, 6.5),   # Under Tarpaulin 2
		Vector3(2.3, 0.55, 5.0),   # Near Tarpaulin 2
		Vector3(-2.6, 0.55, 0.4),  # Around Junk Heap Left
		Vector3(4.2, 0.55, -0.8),  # Around Junk Heap Right
		Vector3(0.8, 0.55, -3.4),  # Around Junk Heap Front
		Vector3(1.0, 0.55, 3.5)    # Around Junk Heap Back
	]
	spot_offsets.shuffle()

	var count: int = mini(junkyard_parts_count, spot_offsets.size())
	var kws: Array[String] = ["wheel", "door", "hood", "bumper", "engine", "battery", "radiator"]

	for p_i in range(count):
		var kw: String = kws[p_i % kws.size()]
		var part_node: Node3D = DesertHighwayTrafficAndShops.create_real_part_instance(junkyard_part_scenes, kw, 0, "Scrap %s" % kw.capitalize())
		root.add_child(part_node)
		part_node.position = spot_offsets[p_i]
		part_node.rotation = Vector3(0.0, rng.randf() * TAU, 0.0)

		if part_node is SimplePart:
			# Condition set like 4, 8, 12, 15%
			var raw_c: float = rng.randf_range(min_c, max_c)
			(part_node as SimplePart).condition = roundf(raw_c)
			(part_node as SimplePart).is_mounted = false

		if part_node is RigidBody3D:
			var rb: RigidBody3D = part_node as RigidBody3D
			rb.freeze = true
			rb.collision_layer = 1
			rb.collision_mask = 1
			spawned_rbs.append(rb)

	if not spawned_rbs.is_empty():
		_unfreeze_junkyard_parts(spawned_rbs)


func _unfreeze_junkyard_parts(rbs: Array[RigidBody3D]) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	for rb in rbs:
		if is_instance_valid(rb):
			if rb is SimplePart and (rb as SimplePart).is_mounted:
				continue
			rb.freeze = false
			rb.sleeping = false


# ==========================================
# 2. INBUILT AAA PETROL PUMP (WATER BOTTLE, FUEL & KHANE KA SAMAN)
# ==========================================
func _build_aaa_petrol_pump(root: Node3D, _seed_id: int) -> void:
	var m_canopy := _mat(Color(0.84, 0.14, 0.12), 0.35, 0.45)
	var m_trim := _mat(Color(0.98, 0.78, 0.16), 0.3, 0.2, Color(1.0, 0.78, 0.16), 1.4)
	var m_pillar := _mat(Color(0.88, 0.90, 0.92), 0.4, 0.5)
	var m_store := _mat(Color(0.18, 0.22, 0.28), 0.7, 0.2)
	var m_table := _mat(Color(0.36, 0.24, 0.14), 0.8, 0.1)

	_box_part(root, Vector3(10.0, 0.50, 13.0), Vector3(-2.5, 4.5, 0), m_canopy)
	_box_part(root, Vector3(10.2, 0.15, 13.2), Vector3(-2.5, 4.2, 0), m_trim)
	for px in [-6.5, 1.5]:
		for pz in [-5.2, 5.2]:
			_box_part(root, Vector3(0.42, 4.5, 0.42), Vector3(px, 2.25, pz), m_pillar)

	_box_part(root, Vector3(5.0, 3.6, 11.0), Vector3(5.5, 1.8, 0), m_store)
	_box_part(root, Vector3(1.2, 0.85, 9.0), Vector3(2.4, 0.42, 0), m_table)

	for dz in [-2.6, 2.6]:
		var disp := PaidFuelDispenser.new()
		root.add_child(disp)
		disp.setup(root.to_global(Vector3(-2.5, 0.0, dz)), fuel_price_per_step, fuel_liters_per_step, true)

	var pump_goods: Array[Dictionary] = [
		{ "lbl": "Mineral Water Bottle (5L)", "price": 250, "type": SimpleItem.ItemType.WATER_BOTTLE },
		{ "lbl": "Fuel Can (20L Petrol)", "price": 950, "type": SimpleItem.ItemType.FUEL_CAN },
		{ "lbl": "Large Fuel Drum (60L)", "price": 2400, "type": SimpleItem.ItemType.LARGE_FUEL_CAN },
		{ "lbl": "Canned Survival Food", "price": 320, "type": SimpleItem.ItemType.FOOD_CAN },
		{ "lbl": "Fresh Desert Coconut", "price": 280, "type": SimpleItem.ItemType.COCONUT }
	]
	for i in range(pump_goods.size()):
		var pick: Dictionary = pump_goods[i]
		var d_it := PaidShopDisplay.new()
		root.add_child(d_it)
		d_it.setup_item(pick["lbl"], int(pick["price"]), pick["type"], root.to_global(Vector3(2.4, 0.88, -3.6 + float(i) * 1.8)))


# ==========================================
# 3. INBUILT AAA MECHANIC GARAGE (COMPLETE VAN FIX + REPAIR KIT, OIL, WATER)
# ==========================================
func _build_aaa_mechanic_garage(root: Node3D, _seed_id: int) -> void:
	var m_wall := _mat(Color(0.20, 0.25, 0.32), 0.75, 0.3)
	var m_roof := _mat(Color(0.14, 0.17, 0.22), 0.6, 0.5)
	var m_stripe := _mat(Color(0.96, 0.58, 0.12), 0.4, 0.2, Color(0.96, 0.58, 0.12), 1.1)
	var m_lift := _mat(Color(0.85, 0.18, 0.14), 0.4, 0.6)
	var m_bench := _mat(Color(0.28, 0.30, 0.34), 0.5, 0.7)

	_box_part(root, Vector3(0.45, 4.6, 14.0), Vector3(7.2, 2.3, 0), m_wall)
	_box_part(root, Vector3(12.0, 4.6, 0.45), Vector3(1.2, 2.3, -6.8), m_wall)
	_box_part(root, Vector3(12.0, 4.6, 0.45), Vector3(1.2, 2.3, 6.8), m_wall)
	_box_part(root, Vector3(12.6, 0.45, 14.6), Vector3(1.2, 4.7, 0), m_roof)
	_box_part(root, Vector3(0.3, 0.35, 14.6), Vector3(-5.0, 4.4, 0), m_stripe)

	_box_part(root, Vector3(8.0, 0.08, 0.35), Vector3(0.5, 0.06, -1.3), m_lift)
	_box_part(root, Vector3(8.0, 0.08, 0.35), Vector3(0.5, 0.06, 1.3), m_lift)

	var rep_bay := GarageRepairBay.new()
	root.add_child(rep_bay)
	rep_bay.setup(root.to_global(Vector3(3.5, 0.0, -4.2)), full_van_repair_cost)

	_box_part(root, Vector3(1.4, 0.9, 7.6), Vector3(5.5, 0.45, 1.5), m_bench)

	var garage_supplies: Array[Dictionary] = [
		{ "lbl": "Heavy Repair Kit", "price": 1100, "type": SimpleItem.ItemType.REPAIR_KIT },
		{ "lbl": "Engine Oil Can (4L)", "price": 750, "type": SimpleItem.ItemType.ENGINE_OIL },
		{ "lbl": "Large Engine Oil (15L)", "price": 1950, "type": SimpleItem.ItemType.LARGE_ENGINE_OIL_CAN },
		{ "lbl": "Radiator Water Can (30L)", "price": 850, "type": SimpleItem.ItemType.LARGE_WATER_CAN }
	]
	for i in range(garage_supplies.size()):
		var it_pick: Dictionary = garage_supplies[i]
		var d_it := PaidShopDisplay.new()
		root.add_child(d_it)
		d_it.setup_item(it_pick["lbl"], int(it_pick["price"]), it_pick["type"], root.to_global(Vector3(5.5, 0.92, -1.4 + float(i) * 1.9)))
