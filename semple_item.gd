@tool
extends RigidBody3D
class_name SimpleItem

enum ItemType {
	FUEL_CAN,             # Chota Fuel Can (20L) — Car fuel tank mein bharne ke liye
	WATER_BOTTLE,         # Choti Water Bottle (5L) — Radiator water ya player hydration ke liye
	ENGINE_OIL,           # Choti Engine Oil Bottle (4L) — Engine oil top-up ke liye
	LARGE_FUEL_CAN,       # Bada Fuel Drum/Can (60L) — Car fuel ya chote Fuel Can refill ke liye
	LARGE_WATER_CAN,      # Bada Radiator/Water Can (30L) — Radiator water ya choti Water Bottle refill ke liye
	LARGE_ENGINE_OIL_CAN, # Bada Engine Oil Can (15L) — Engine oil ya choti Oil Bottle refill ke liye
	REPAIR_KIT,           # SimplePart ya Car repair karne ke liye
	FOOD_CAN,             # Player ki bhookh (hunger) mitane ke liye
	INJECTION,            # Antivenom Syringe — Scorpion/Snake zeher khatam karne ke liye
	COCONUT,              # Fresh Coconut — Meetha pani (+38 H2O) aur thodi bhookh (+14 FOOD)
	WILD_FRUIT,           # Wild Desert Fruit — Bhookh (+32 FOOD) aur pani (+15 H2O)
	AMMO_USP,             # USP .45 Pistol Ammo Box (+24 rounds)
	AMMO_M4A1,            # M4A1 Carbine Ammo Box (+60 rounds)
	AMMO_L96,             # L96A1 Sniper Ammo Box (+15 rounds)
	FLASHLIGHT,           # Tactical Flashlight — Grab karne par ON, Drop/Bag mein OFF
	CASH_STACK            # Money Bundle / Cash Stack — Player ke balance ($) mein paise jodne ke liye
}

@export var item_type: ItemType = ItemType.FUEL_CAN:
	set(v):
		item_type = v
		if is_inside_tree():
			_apply_defaults_for_type(true)
			if auto_build_visuals:
				_build_procedural_item_visuals()

@export var item_name: String = ""                 # Khali chhodoge toh type ke hisaab se naam le lega
@export var max_amount: float = 20.0               # Small Fuel: 20L, Large Fuel: 60L, Large Water: 30L, Large Oil: 15L
@export var current_amount: float = 20.0
@export var use_step_amount: float = 5.0           # 1 click mein kitna liter/amount use ya transfer hoga
@export var destroy_when_empty: bool = true       # True = khatam hone par bottle/can gayab ho jayegi
@export var auto_build_visuals: bool = true        # Custom mesh nahi ho toh khud 3D can/bottle banayega

var _visual_root: Node3D = null
var _auto_col: CollisionShape3D = null
var _flashlight_spot: SpotLight3D = null
var _flashlight_lens_mat: StandardMaterial3D = null
var _is_flashlight_on: bool = false


func _ready() -> void:
	add_to_group("item")
	add_to_group("carry")

	_apply_defaults_for_type(false)
	_sync_bag_groups()

	if auto_build_visuals and not _has_user_mesh():
		_build_procedural_item_visuals()

	_set_flashlight_active(false)

	if Engine.is_editor_hint():
		return

	continuous_cd = true
	can_sleep = false
	if not freeze:
		collision_layer = 1
		collision_mask = 1


func _sync_bag_groups() -> void:
	match item_type:
		ItemType.COCONUT:
			add_to_group("coconut")
			set_meta("bag_id", "coconut")
		ItemType.WILD_FRUIT:
			add_to_group("fruit")
			set_meta("bag_id", "desert_fruit")
		ItemType.INJECTION:
			add_to_group("pickup")
			set_meta("bag_id", "injection")
		ItemType.FLASHLIGHT:
			add_to_group("flashlight")
			set_meta("bag_id", "flashlight")
		ItemType.CASH_STACK:
			add_to_group("money_pickup")
		ItemType.AMMO_USP, ItemType.AMMO_M4A1, ItemType.AMMO_L96:
			add_to_group("ammo_pickup")


func is_bulk_can() -> bool:
	return item_type in [ItemType.LARGE_FUEL_CAN, ItemType.LARGE_WATER_CAN, ItemType.LARGE_ENGINE_OIL_CAN]


func _get_matching_small_item_type() -> int:
	match item_type:
		ItemType.LARGE_FUEL_CAN: return ItemType.FUEL_CAN
		ItemType.LARGE_WATER_CAN: return ItemType.WATER_BOTTLE
		ItemType.LARGE_ENGINE_OIL_CAN: return ItemType.ENGINE_OIL
		_: return -1


func _apply_defaults_for_type(force_reset: bool) -> void:
	match item_type:
		ItemType.FUEL_CAN:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Fuel Can"
			if force_reset:
				max_amount = 20.0
				current_amount = 20.0
				use_step_amount = 5.0
		ItemType.WATER_BOTTLE:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Water Bottle"
			if force_reset:
				max_amount = 5.0
				current_amount = 5.0
				use_step_amount = 1.5
		ItemType.ENGINE_OIL:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Engine Oil"
			if force_reset:
				max_amount = 4.0
				current_amount = 4.0
				use_step_amount = 1.0
		ItemType.LARGE_FUEL_CAN:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Large Fuel Can"
			if force_reset:
				max_amount = 60.0
				current_amount = 60.0
				use_step_amount = 10.0
		ItemType.LARGE_WATER_CAN:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Large Radiator Water Can"
			if force_reset:
				max_amount = 30.0
				current_amount = 30.0
				use_step_amount = 5.0
		ItemType.LARGE_ENGINE_OIL_CAN:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Large Engine Oil Can"
			if force_reset:
				max_amount = 15.0
				current_amount = 15.0
				use_step_amount = 3.0
		ItemType.REPAIR_KIT:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Repair Kit"
			if force_reset:
				max_amount = 100.0
				current_amount = 100.0
				use_step_amount = 25.0
		ItemType.FOOD_CAN:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Canned Food"
			if force_reset:
				max_amount = 2.0
				current_amount = 2.0
				use_step_amount = 1.0
		ItemType.INJECTION:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Antivenom Injection"
			if force_reset:
				max_amount = 1.0
				current_amount = 1.0
				use_step_amount = 1.0
				destroy_when_empty = true
		ItemType.COCONUT:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Fresh Coconut"
			if force_reset:
				max_amount = 1.0
				current_amount = 1.0
				use_step_amount = 1.0
				destroy_when_empty = true
		ItemType.WILD_FRUIT:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Wild Desert Fruit"
			if force_reset:
				max_amount = 1.0
				current_amount = 1.0
				use_step_amount = 1.0
				destroy_when_empty = true
		ItemType.AMMO_USP:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "USP .45 Ammo Box"
			if force_reset:
				max_amount = 24.0
				current_amount = 24.0
				use_step_amount = 24.0
				destroy_when_empty = true
		ItemType.AMMO_M4A1:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "M4A1 5.56 Ammo Box"
			if force_reset:
				max_amount = 60.0
				current_amount = 60.0
				use_step_amount = 60.0
				destroy_when_empty = true
		ItemType.AMMO_L96:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "L96A1 Sniper Ammo"
			if force_reset:
				max_amount = 15.0
				current_amount = 15.0
				use_step_amount = 15.0
				destroy_when_empty = true
		ItemType.FLASHLIGHT:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Tactical Flashlight"
			if force_reset:
				max_amount = 100.0
				current_amount = 100.0
				use_step_amount = 0.0
				destroy_when_empty = false
		ItemType.CASH_STACK:
			if item_name.strip_edges() == "" or force_reset:
				item_name = "Cash Bundle"
			if force_reset:
				max_amount = 500.0
				current_amount = 100.0
				use_step_amount = 100.0
				destroy_when_empty = true


# ==========================================
# 1. HAND HOLD, DROP, FLASHLIGHT STATE & INSPECT
# ==========================================

func _set_flashlight_active(on: bool) -> void:
	_is_flashlight_on = on
	if is_instance_valid(_flashlight_spot):
		_flashlight_spot.visible = on
	if is_instance_valid(_flashlight_lens_mat):
		if on:
			_flashlight_lens_mat.emission_enabled = true
			_flashlight_lens_mat.emission = Color(1.0, 0.95, 0.82)
			_flashlight_lens_mat.emission_energy_multiplier = 4.5
		else:
			_flashlight_lens_mat.emission_enabled = false


func turn_off_flashlight() -> void:
	_set_flashlight_active(false)


func hold_in_hand(hand_node: Node3D, offset: Vector3 = Vector3.ZERO) -> void:
	if has_meta("_in_diggi"):
		var diggi = get_meta("_in_diggi")
		if is_instance_valid(diggi) and diggi.has_method("unpack_item"):
			diggi.call("unpack_item", self)

	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	collision_layer = 0
	collision_mask = 0
	top_level = false
	reparent(hand_node, false)
	transform = Transform3D(Basis.IDENTITY, offset)

	if item_type == ItemType.FLASHLIGHT:
		_set_flashlight_active(true)
	elif item_type == ItemType.CASH_STACK:
		var res := _collect_money_for_player(null)
		if res.get("used", false):
			queue_free()


func detach(world_root: Node, impulse: Vector3 = Vector3.ZERO) -> void:
	if item_type == ItemType.FLASHLIGHT:
		_set_flashlight_active(false)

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


func refill(amount: float) -> float:
	if amount <= 0.0:
		return 0.0
	var before := current_amount
	current_amount = clampf(current_amount + amount, 0.0, max_amount)
	return current_amount - before


func get_inspect_info() -> Dictionary:
	if item_type == ItemType.CASH_STACK:
		return {
			"text": "💵 %s (+$%d)" % [item_name, int(round(current_amount))],
			"color": Color(0.35, 1.0, 0.55)
		}

	if item_type == ItemType.FLASHLIGHT:
		return {
			"text": "🔦 %s (%s)" % [item_name, "ON" if _is_flashlight_on else "Grab to Turn ON"],
			"color": Color(1.0, 0.92, 0.45) if _is_flashlight_on else Color(0.75, 0.90, 1.0)
		}

	if item_type in [ItemType.AMMO_USP, ItemType.AMMO_M4A1, ItemType.AMMO_L96]:
		return {
			"text": "🔫 %s (+%d Rounds)" % [item_name, int(round(current_amount))],
			"color": Color(0.45, 1.0, 0.58)
		}

	if item_type == ItemType.COCONUT:
		return { "text": "🥥 Fresh Coconut (+38 H2O, +14 FOOD)", "color": Color(0.45, 0.95, 1.0) }
	if item_type == ItemType.WILD_FRUIT:
		return { "text": "🍎 Wild Desert Fruit (+32 FOOD, +15 H2O)", "color": Color(1.0, 0.72, 0.30) }
	if item_type == ItemType.INJECTION:
		return { "text": "💉 Antivenom Injection (Cures Venom +60 HP)", "color": Color(0.85, 0.45, 1.0) }

	var ratio := (current_amount / maxf(max_amount, 0.01))
	var col := Color(0.25, 1.0, 0.35)
	if current_amount <= 0.01:
		col = Color(1.0, 0.25, 0.25)
	elif ratio < 0.35:
		col = Color(1.0, 0.85, 0.2)

	var unit := "L"
	if item_type == ItemType.REPAIR_KIT:
		unit = "%"
	elif item_type == ItemType.FOOD_CAN:
		unit = "x"

	var amt_str := "EMPTY" if current_amount <= 0.01 else ("%.1f / %.0f %s" % [current_amount, max_amount, unit])
	var tag := " [BULK]" if is_bulk_can() else ""
	return {
		"text": "%s (%s)%s" % [item_name, amt_str, tag],
		"color": col
	}


# ==========================================
# 2. MAIN USE LOGIC (BULK REFILL + SURVIVAL + AMMO + FLASHLIGHT + MONEY)
# ==========================================

func use_item(user: Node = null, target: Object = null) -> Dictionary:
	if item_type == ItemType.FLASHLIGHT:
		_set_flashlight_active(not _is_flashlight_on)
		return {
			"used": true,
			"msg": "🔦 Flashlight %s" % ("ON" if _is_flashlight_on else "OFF")
		}

	if item_type == ItemType.CASH_STACK:
		return _collect_money_for_player(user)

	if current_amount <= 0.01:
		return { "used": false, "msg": "%s is EMPTY!" % item_name }

	if is_bulk_can():
		var small_item := _find_small_target_item(target)
		if small_item != null:
			return _refill_small_item_from_bulk(small_item)

	var result := { "used": false, "msg": "Nothing to use on" }

	match item_type:
		ItemType.FUEL_CAN, ItemType.LARGE_FUEL_CAN:
			var veh := _resolve_target_vehicle(target)
			if veh != null:
				result = _fill_vehicle_fluid(veh, ["fuel", "current_fuel", "gas", "tank_fuel"], ["max_fuel", "fuel_capacity", "max_gas"], "Fuel")
			else:
				result["msg"] = "Aim at Vehicle or Fuel Can"

		ItemType.ENGINE_OIL, ItemType.LARGE_ENGINE_OIL_CAN:
			var veh := _resolve_target_vehicle(target)
			if veh != null:
				result = _fill_vehicle_fluid(veh, ["oil", "engine_oil", "current_oil"], ["max_oil", "oil_capacity"], "Engine Oil")
			else:
				result["msg"] = "Aim at Vehicle or Engine Oil"

		ItemType.WATER_BOTTLE, ItemType.LARGE_WATER_CAN:
			var veh := _resolve_target_vehicle(target)
			if veh != null:
				var w_res := _fill_vehicle_fluid(veh, ["water", "coolant", "radiator_water", "radiator"], ["max_water", "max_coolant", "water_capacity"], "Radiator Water")
				if w_res["used"] or w_res["msg"].contains("FULL"):
					result = w_res
				elif item_type == ItemType.WATER_BOTTLE:
					result = _consume_for_player(user, ["thirst", "water", "hydration"], ["max_thirst", "max_water"], "add_water", "Drank Water")
				else:
					result = { "used": false, "msg": "Radiator Water FULL" }
			else:
				if item_type == ItemType.WATER_BOTTLE:
					result = _consume_for_player(user, ["thirst", "water", "hydration"], ["max_thirst", "max_water"], "add_water", "Drank Water")
				else:
					result["msg"] = "Aim at Radiator or Water Bottle"

		ItemType.REPAIR_KIT:
			result = _use_repair_kit(target)

		ItemType.FOOD_CAN:
			result = _consume_for_player(user, ["hunger", "food", "stamina"], ["max_hunger", "max_food"], "add_food", "Ate Food")

		ItemType.INJECTION:
			result = _use_injection_on_player(user)

		ItemType.COCONUT:
			result = _consume_combo_for_player(user, 38.0, 14.0, 15, "🥥 Drank Coconut Water (+38 H2O, +14 FOOD)")

		ItemType.WILD_FRUIT:
			result = _consume_combo_for_player(user, 15.0, 32.0, 10, "🍎 Ate Wild Fruit (+32 FOOD, +15 H2O)")

		ItemType.AMMO_USP:
			result = _give_ammo_to_player(user, "USP", int(round(current_amount)))

		ItemType.AMMO_M4A1:
			result = _give_ammo_to_player(user, "M4A1", int(round(current_amount)))

		ItemType.AMMO_L96:
			result = _give_ammo_to_player(user, "L96", int(round(current_amount)))

	if result["used"] and current_amount <= 0.01 and (destroy_when_empty or item_type in [ItemType.INJECTION, ItemType.COCONUT, ItemType.WILD_FRUIT, ItemType.AMMO_USP, ItemType.AMMO_M4A1, ItemType.AMMO_L96]):
		queue_free()

	return result


func _get_player_node(user: Node) -> Node:
	if is_instance_valid(user):
		return user
	if is_inside_tree():
		return get_tree().get_first_node_in_group("P")
	return null


func _collect_money_for_player(user: Node) -> Dictionary:
	var amt := int(round(current_amount))
	if amt <= 0:
		return { "used": false, "msg": "No money in bundle" }
	var p := _get_player_node(user)
	if p != null:
		if p.has_method("add_money"):
			p.call("add_money", amt)
		elif "player_money" in p:
			p.set("player_money", int(p.get("player_money")) + amt)
		if p.has_method("_play_sfx"):
			p.call("_play_sfx", "pick", 1.15, 1.30, 0.0)
	current_amount = 0.0
	return { "used": true, "msg": "💵 Collected +$%d!" % amt }


func _use_injection_on_player(user: Node) -> Dictionary:
	var p := _get_player_node(user)
	if p != null:
		if "venom_level" in p:
			p.set("venom_level", 0.0)
		if "venom_source" in p:
			p.set("venom_source", "")
		if p.has_method("add_hp"):
			p.call("add_hp", 60)
		if p.has_method("_play_fp_action"):
			p.call("_play_fp_action", "inject", 1.25)
		if p.has_method("_play_sfx"):
			p.call("_play_sfx", "inject", 0.96, 1.04, 1.0)
	current_amount = 0.0
	return { "used": true, "msg": "💉 Antivenom Injected! Venom Cured (+60 HP)" }


func _consume_combo_for_player(user: Node, add_w: float, add_f: float, add_h: int, msg_txt: String) -> Dictionary:
	var p := _get_player_node(user)
	if p != null:
		if p.has_method("add_water"): p.call("add_water", add_w)
		if p.has_method("add_food"): p.call("add_food", add_f)
		if p.has_method("add_hp"): p.call("add_hp", add_h)
		if p.has_method("_play_fp_action"):
			p.call("_play_fp_action", "drink" if add_w > add_f else "eat", 1.25)
		if p.has_method("_play_sfx"):
			p.call("_play_sfx", "drink" if add_w > add_f else "eat", 0.96, 1.04, 0.0)
	current_amount = 0.0
	return { "used": true, "msg": msg_txt }


func _give_ammo_to_player(user: Node, gun_key: String, rounds: int) -> Dictionary:
	var p := _get_player_node(user)
	if p != null:
		if "current_gun" in p and is_instance_valid(p.get("current_gun")):
			var g: Node = p.get("current_gun")
			var g_key = str(g.get("gun_key")) if ("gun_key" in g) else g.name
			if g_key.to_lower().contains(gun_key.to_lower()) and ("reserve_ammo" in g):
				g.set("reserve_ammo", int(g.get("reserve_ammo")) + rounds)
				if p.has_method("_refresh_weapon_hud"):
					p.call("_refresh_weapon_hud")
				current_amount = 0.0
				return { "used": true, "msg": "🔫 +%d %s Ammo Added!" % [rounds, gun_key] }

		var ammo_bank: Dictionary = p.get_meta("extra_ammo_bank") if p.has_meta("extra_ammo_bank") else {}
		ammo_bank[gun_key] = int(ammo_bank.get(gun_key, 0)) + rounds
		p.set_meta("extra_ammo_bank", ammo_bank)
		if p.has_method("_play_sfx"):
			p.call("_play_sfx", "pick", 0.95, 1.05, 0.0)

	current_amount = 0.0
	return { "used": true, "msg": "🔫 Collected +%d %s Rounds!" % [rounds, gun_key] }


func _find_small_target_item(target: Object) -> SimpleItem:
	var expected_small := _get_matching_small_item_type()
	if expected_small == -1:
		return null

	if target is Node:
		var n := target as Node
		if n is SimpleItem and n != self and (n as SimpleItem).item_type == expected_small:
			return n as SimpleItem
		var cur: Node = n.get_parent()
		var hops := 0
		while cur != null and hops < 4:
			if cur is SimpleItem and cur != self and (cur as SimpleItem).item_type == expected_small:
				return cur as SimpleItem
			cur = cur.get_parent()
			hops += 1
		return null

	if is_inside_tree():
		var best_it: SimpleItem = null
		var best_d := 3.5
		for node in get_tree().get_nodes_in_group("item"):
			if node is SimpleItem and node != self and (node as SimpleItem).item_type == expected_small:
				var d := (node as SimpleItem).global_position.distance_to(global_position)
				if d < best_d:
					best_d = d
					best_it = node as SimpleItem
		return best_it

	return null


func _refill_small_item_from_bulk(small_it: SimpleItem) -> Dictionary:
	var space_left := small_it.max_amount - small_it.current_amount
	if space_left <= 0.05:
		return { "used": false, "msg": "%s is already FULL!" % small_it.item_name }

	var transfer := minf(use_step_amount, minf(current_amount, space_left))
	var added := small_it.refill(transfer)
	current_amount = maxf(0.0, current_amount - added)

	return {
		"used": added > 0.0,
		"msg": "Refilled %s +%.1fL (%.1f/%.0fL)" % [small_it.item_name, added, small_it.current_amount, small_it.max_amount]
	}


func _resolve_target_vehicle(target: Object) -> Node3D:
	if target is Node:
		var cur: Node = target as Node
		var hops := 0
		while cur != null and hops < 6:
			if cur is VehicleBody3D or cur.is_in_group("vehicle"):
				return cur as Node3D
			cur = cur.get_parent()
			hops += 1

	if is_inside_tree():
		for v in get_tree().get_nodes_in_group("vehicle"):
			if v is Node3D and (v as Node3D).global_position.distance_to(global_position) <= 3.6:
				return v as Node3D
	return null


func _fill_vehicle_fluid(veh: Node3D, cur_props: Array[String], max_props: Array[String], label: String) -> Dictionary:
	var found_prop := ""
	for p in cur_props:
		if p in veh:
			found_prop = p
			break

	if found_prop == "":
		return { "used": false, "msg": "No %s tank found" % label }

	var max_val := 100.0
	for mp in max_props:
		if mp in veh:
			max_val = float(veh.get(mp))
			break

	var cur_val := float(veh.get(found_prop))
	if cur_val >= max_val - 0.05:
		return { "used": false, "msg": "%s Tank FULL!" % label }

	var transfer := minf(use_step_amount, minf(current_amount, max_val - cur_val))
	var next_val := cur_val + transfer
	veh.set(found_prop, next_val)
	current_amount = maxf(0.0, current_amount - transfer)

	if label.contains("Water") and "engine_heat" in veh and "ambient_temp" in veh:
		var cool_drop := transfer * 1.15
		veh.set("engine_heat", maxf(float(veh.get("ambient_temp")), float(veh.get("engine_heat")) - cool_drop))
		if "is_overheated" in veh and "is_engine_blown" in veh:
			if not bool(veh.get("is_engine_blown")) and float(veh.get("engine_heat")) < 75.0:
				veh.set("is_overheated", false)

	return {
		"used": true,
		"msg": "+%.1fL %s (%.1f / %.0fL)" % [transfer, label, next_val, max_val]
	}


func _consume_for_player(user: Node, cur_props: Array[String], max_props: Array[String], helper_method: String, action_label: String) -> Dictionary:
	var p_node: Node = _get_player_node(user)

	var consume_amt := minf(use_step_amount, current_amount)
	if p_node != null:
		if p_node.has_method(helper_method):
			p_node.call(helper_method, consume_amt * 20.0)
			current_amount = maxf(0.0, current_amount - consume_amt)
			return { "used": true, "msg": "%s (+%d)" % [action_label, int(round(consume_amt * 20.0))] }

		for prop in cur_props:
			if prop in p_node:
				var max_v := 100.0
				for mp in max_props:
					if mp in p_node:
						max_v = float(p_node.get(mp))
						break
				var cur_v := float(p_node.get(prop))
				p_node.set(prop, clampf(cur_v + consume_amt * 20.0, 0.0, max_v))
				current_amount = maxf(0.0, current_amount - consume_amt)
				return { "used": true, "msg": "%s (%d%%)" % [action_label, int(round(float(p_node.get(prop))))] }

	current_amount = maxf(0.0, current_amount - consume_amt)
	return { "used": true, "msg": "%s (Left: %.1fL)" % [action_label, current_amount] }


func _use_repair_kit(target: Object) -> Dictionary:
	if target is SimplePart:
		var sp := target as SimplePart
		if sp.condition >= 99.9:
			return { "used": false, "msg": "%s is already 100%%" % sp.part_name }
		var rep := minf(use_step_amount, minf(current_amount, 100.0 - sp.condition))
		sp.repair(rep)
		current_amount = maxf(0.0, current_amount - rep)
		return { "used": true, "msg": "Repaired %s (%d%%)" % [sp.part_name, int(round(sp.condition))] }

	var veh := _resolve_target_vehicle(target)
	if veh != null:
		for hp in ["condition", "health", "engine_health"]:
			if hp in veh:
				var cur_h := float(veh.get(hp))
				if cur_h >= 99.9:
					return { "used": false, "msg": "Vehicle already 100%%" }
				var rep2 := minf(use_step_amount, minf(current_amount, 100.0 - cur_h))
				veh.set(hp, clampf(cur_h + rep2, 0.0, 100.0))
				current_amount = maxf(0.0, current_amount - rep2)
				return { "used": true, "msg": "Repaired Vehicle (%d%%)" % int(round(cur_h + rep2)) }

	return { "used": false, "msg": "Aim at damaged Car Part to repair" }


# ==========================================
# 3. PROCEDURAL 3D MESH & COLLIDER BUILDER
# ==========================================

func _has_user_mesh() -> bool:
	for ch in get_children():
		if ch is MeshInstance3D and ch.name != "AutoItemVisual":
			return true
	return false


func _make_mat(col: Color, rough: float = 0.55, metal: float = 0.1, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _add_v_part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _box(sz: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = sz
	return b


func _cyl(rt: float, rb: float, h: float, segs: int = 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = segs
	return c


func _sphere(rad: float, h: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = rad
	s.height = h
	s.radial_segments = 14
	s.rings = 10
	return s


func _build_procedural_item_visuals() -> void:
	var old_v := get_node_or_null("AutoItemVisual")
	if old_v != null:
		old_v.free()

	_visual_root = Node3D.new()
	_visual_root.name = "AutoItemVisual"
	add_child(_visual_root)

	var col_size := Vector3(0.28, 0.36, 0.20)

	match item_type:
		ItemType.FUEL_CAN:
			var m_red := _make_mat(Color(0.76, 0.14, 0.11), 0.48, 0.25)
			var m_cap := _make_mat(Color(0.92, 0.72, 0.12), 0.50)
			_add_v_part(_visual_root, _box(Vector3(0.28, 0.34, 0.15)), m_red, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.18, 0.04, 0.04)), m_red, Vector3(-0.02, 0.20, 0.0))
			_add_v_part(_visual_root, _cyl(0.026, 0.026, 0.06, 8), m_cap, Vector3(0.09, 0.18, 0.0), Vector3(0.0, 0.0, -25.0))
			col_size = Vector3(0.30, 0.38, 0.17)

		ItemType.LARGE_FUEL_CAN:
			var c_red_dk := Color(0.64, 0.10, 0.09)
			var m_red_dk := _make_mat(c_red_dk, 0.45, 0.35)
			var m_rib := _make_mat(c_red_dk.darkened(0.15), 0.50, 0.35)
			var m_cap := _make_mat(Color(0.92, 0.72, 0.12), 0.45)
			_add_v_part(_visual_root, _box(Vector3(0.42, 0.52, 0.26)), m_red_dk, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.44, 0.03, 0.28)), m_rib, Vector3(0.0, 0.09, 0.0))
			_add_v_part(_visual_root, _box(Vector3(0.44, 0.03, 0.28)), m_rib, Vector3(0.0, -0.09, 0.0))
			_add_v_part(_visual_root, _box(Vector3(0.24, 0.05, 0.06)), m_red_dk, Vector3(-0.04, 0.29, 0.0))
			_add_v_part(_visual_root, _cyl(0.036, 0.036, 0.10, 10), m_cap, Vector3(0.13, 0.27, 0.0), Vector3(0.0, 0.0, -28.0))
			col_size = Vector3(0.46, 0.56, 0.30)

		ItemType.WATER_BOTTLE:
			var m_water := _make_mat(Color(0.18, 0.56, 0.88), 0.22, 0.0, 0.86)
			var m_white := _make_mat(Color(0.92, 0.94, 0.96), 0.45)
			_add_v_part(_visual_root, _cyl(0.095, 0.095, 0.28, 12), m_water, Vector3(0.0, -0.02, 0.0))
			_add_v_part(_visual_root, _cyl(0.035, 0.085, 0.06, 12), m_water, Vector3(0.0, 0.15, 0.0))
			_add_v_part(_visual_root, _cyl(0.036, 0.036, 0.04, 10), m_white, Vector3(0.0, 0.19, 0.0))
			col_size = Vector3(0.20, 0.36, 0.20)

		ItemType.LARGE_WATER_CAN:
			var m_water_dk := _make_mat(Color(0.14, 0.44, 0.78), 0.25, 0.05, 0.90)
			var m_cap_blu := _make_mat(Color(0.85, 0.92, 0.98), 0.40)
			_add_v_part(_visual_root, _cyl(0.17, 0.18, 0.48, 14), m_water_dk, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.12, 0.05, 0.22)), m_water_dk, Vector3(0.0, 0.26, 0.0))
			_add_v_part(_visual_root, _cyl(0.048, 0.048, 0.06, 12), m_cap_blu, Vector3(0.0, 0.27, 0.0))
			col_size = Vector3(0.36, 0.52, 0.36)

		ItemType.ENGINE_OIL:
			var m_gold := _make_mat(Color(0.88, 0.66, 0.14), 0.42)
			var m_blk := _make_mat(Color(0.12, 0.12, 0.14), 0.50)
			_add_v_part(_visual_root, _box(Vector3(0.16, 0.24, 0.09)), m_gold, Vector3(0.0, -0.02, 0.0))
			_add_v_part(_visual_root, _cyl(0.022, 0.026, 0.08, 8), m_blk, Vector3(0.04, 0.13, 0.0))
			col_size = Vector3(0.18, 0.28, 0.11)

		ItemType.LARGE_ENGINE_OIL_CAN:
			var m_gold_dk := _make_mat(Color(0.76, 0.54, 0.10), 0.40, 0.25)
			var m_blk := _make_mat(Color(0.12, 0.12, 0.14), 0.50)
			_add_v_part(_visual_root, _box(Vector3(0.30, 0.44, 0.20)), m_gold_dk, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.31, 0.08, 0.21)), m_blk, Vector3(0.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.032, 0.036, 0.12, 10), m_blk, Vector3(0.08, 0.26, 0.0), Vector3(0.0, 0.0, -22.0))
			col_size = Vector3(0.34, 0.48, 0.24)

		ItemType.REPAIR_KIT:
			var m_steel := _make_mat(Color(0.22, 0.34, 0.48), 0.45, 0.55)
			var m_latch := _make_mat(Color(0.82, 0.84, 0.86), 0.30, 0.80)
			_add_v_part(_visual_root, _box(Vector3(0.36, 0.16, 0.18)), m_steel, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.14, 0.04, 0.03)), m_latch, Vector3(0.0, 0.10, 0.0))
			col_size = Vector3(0.38, 0.20, 0.20)

		ItemType.FOOD_CAN:
			var m_tin := _make_mat(Color(0.68, 0.70, 0.72), 0.35, 0.75)
			var m_lbl := _make_mat(Color(0.75, 0.32, 0.14), 0.70)
			_add_v_part(_visual_root, _cyl(0.065, 0.065, 0.14, 12), m_tin, Vector3.ZERO)
			_add_v_part(_visual_root, _cyl(0.067, 0.067, 0.10, 12), m_lbl, Vector3.ZERO)
			col_size = Vector3(0.14, 0.15, 0.14)

		ItemType.INJECTION:
			var m_glass := _make_mat(Color(0.88, 0.96, 1.0), 0.15, 0.05, 0.55)
			var m_serum := _make_mat(Color(0.20, 0.92, 0.48), 0.20, 0.0, 0.95)
			var m_plunger := _make_mat(Color(0.94, 0.95, 0.97), 0.45)
			var m_needle := _make_mat(Color(0.82, 0.85, 0.90), 0.20, 0.95)
			_add_v_part(_visual_root, _cyl(0.022, 0.022, 0.14, 12), m_glass, Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.017, 0.017, 0.09, 10), m_serum, Vector3(0.0, 0.0, -0.01), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.032, 0.032, 0.01, 12), m_plunger, Vector3(0.0, 0.0, 0.07), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.008, 0.008, 0.07, 8), m_plunger, Vector3(0.0, 0.0, 0.105), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.024, 0.024, 0.014, 8), m_plunger, Vector3(0.0, 0.0, 0.14), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.002, 0.004, 0.065, 8), m_needle, Vector3(0.0, 0.0, -0.10), Vector3(90.0, 0.0, 0.0))
			col_size = Vector3(0.08, 0.08, 0.28)

		ItemType.COCONUT:
			var m_husk := _make_mat(Color(0.36, 0.22, 0.11), 0.92, 0.0)
			var m_eye := _make_mat(Color(0.14, 0.08, 0.04), 0.85, 0.0)
			var m_stem := _make_mat(Color(0.28, 0.36, 0.14), 0.80, 0.0)
			_add_v_part(_visual_root, _sphere(0.105, 0.23), m_husk, Vector3.ZERO)
			_add_v_part(_visual_root, _sphere(0.018, 0.03), m_eye, Vector3(-0.03, 0.085, -0.055))
			_add_v_part(_visual_root, _sphere(0.018, 0.03), m_eye, Vector3(0.03, 0.085, -0.055))
			_add_v_part(_visual_root, _sphere(0.018, 0.03), m_eye, Vector3(0.0, 0.095, -0.025))
			_add_v_part(_visual_root, _cyl(0.024, 0.032, 0.035, 8), m_stem, Vector3(0.0, 0.115, 0.0))
			col_size = Vector3(0.22, 0.24, 0.22)

		ItemType.WILD_FRUIT:
			var m_fruit := _make_mat(Color(0.86, 0.20, 0.18), 0.42, 0.05)
			var m_leaf := _make_mat(Color(0.22, 0.56, 0.18), 0.65, 0.0)
			_add_v_part(_visual_root, _sphere(0.075, 0.16), m_fruit, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.06, 0.015, 0.025)), m_leaf, Vector3(0.025, 0.085, 0.0), Vector3(0.0, 0.0, 22.0))
			_add_v_part(_visual_root, _box(Vector3(0.06, 0.015, 0.025)), m_leaf, Vector3(-0.025, 0.085, 0.0), Vector3(0.0, 0.0, -22.0))
			col_size = Vector3(0.16, 0.18, 0.16)

		ItemType.AMMO_USP:
			var m_box_b := _make_mat(Color(0.16, 0.32, 0.56), 0.55, 0.20)
			var m_stripe := _make_mat(Color(0.90, 0.72, 0.22), 0.35, 0.75)
			_add_v_part(_visual_root, _box(Vector3(0.16, 0.09, 0.11)), m_box_b, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.164, 0.022, 0.114)), m_stripe, Vector3(0.0, 0.015, 0.0))
			col_size = Vector3(0.18, 0.11, 0.13)

		ItemType.AMMO_M4A1:
			var c_od := Color(0.24, 0.32, 0.18)
			var m_od := _make_mat(c_od, 0.60, 0.45)
			var m_od_hi := _make_mat(c_od.lightened(0.12), 0.55, 0.45)
			var m_yel := _make_mat(Color(0.92, 0.78, 0.20), 0.50)
			_add_v_part(_visual_root, _box(Vector3(0.26, 0.16, 0.14)), m_od, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.27, 0.025, 0.15)), m_od_hi, Vector3(0.0, 0.075, 0.0))
			_add_v_part(_visual_root, _box(Vector3(0.12, 0.03, 0.144)), m_yel, Vector3(0.0, 0.0, 0.0))
			col_size = Vector3(0.28, 0.18, 0.16)

		ItemType.AMMO_L96:
			var m_tan := _make_mat(Color(0.56, 0.46, 0.30), 0.52, 0.35)
			var m_gold := _make_mat(Color(0.95, 0.76, 0.24), 0.28, 0.85)
			_add_v_part(_visual_root, _box(Vector3(0.24, 0.12, 0.16)), m_tan, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.244, 0.024, 0.04)), m_gold, Vector3(0.0, 0.02, 0.065))
			_add_v_part(_visual_root, _box(Vector3(0.244, 0.024, 0.04)), m_gold, Vector3(0.0, 0.02, -0.065))
			col_size = Vector3(0.26, 0.14, 0.18)

		ItemType.FLASHLIGHT:
			var m_body := _make_mat(Color(0.11, 0.12, 0.14), 0.42, 0.82)
			var m_head := _make_mat(Color(0.32, 0.35, 0.38), 0.30, 0.90)
			var m_btn := _make_mat(Color(0.85, 0.22, 0.18), 0.50)
			_flashlight_lens_mat = _make_mat(Color(0.95, 0.96, 1.0), 0.15, 0.1)

			_add_v_part(_visual_root, _cyl(0.024, 0.024, 0.20, 14), m_body, Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.036, 0.026, 0.06, 14), m_head, Vector3(0.0, 0.0, -0.12), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _cyl(0.031, 0.031, 0.008, 14), _flashlight_lens_mat, Vector3(0.0, 0.0, -0.151), Vector3(90.0, 0.0, 0.0))
			_add_v_part(_visual_root, _box(Vector3(0.014, 0.012, 0.022)), m_btn, Vector3(0.0, 0.025, -0.04))

			_flashlight_spot = SpotLight3D.new()
			_flashlight_spot.name = "FlashlightBeam"
			_flashlight_spot.position = Vector3(0.0, 0.0, -0.17)
			_flashlight_spot.light_color = Color(1.0, 0.96, 0.86)
			_flashlight_spot.light_energy = 4.5
			_flashlight_spot.spot_range = 38.0
			_flashlight_spot.spot_angle = 36.0
			_flashlight_spot.spot_attenuation = 1.2
			_flashlight_spot.shadow_enabled = true
			_flashlight_spot.visible = false
			_visual_root.add_child(_flashlight_spot)

			col_size = Vector3(0.09, 0.09, 0.28)

		ItemType.CASH_STACK:
			var m_cash := _make_mat(Color(0.18, 0.56, 0.26), 0.65, 0.05)
			var m_band := _make_mat(Color(0.95, 0.82, 0.24), 0.45, 0.1)
			_add_v_part(_visual_root, _box(Vector3(0.18, 0.055, 0.09)), m_cash, Vector3.ZERO)
			_add_v_part(_visual_root, _box(Vector3(0.026, 0.059, 0.094)), m_band, Vector3.ZERO)
			col_size = Vector3(0.20, 0.08, 0.11)

	var has_col := false
	for ch in get_children():
		if ch is CollisionShape3D:
			has_col = true
			break
	if not has_col:
		_auto_col = CollisionShape3D.new()
		_auto_col.name = "AutoItemCollider"
		var box := BoxShape3D.new()
		box.size = col_size
		_auto_col.shape = box
		add_child(_auto_col)
