extends Node3D

@export var spawn_count: int = 5
@export var spawn_radius: float = 2.5 # 2.5 meter ke area mein
@export var min_distance: float = 0.8 # Ek doosre se 0.8 meter door

# Rarity / Quality Tiers (Possibility weights + Small & Large values)
const RARITY_TIERS: Array[Dictionary] = [
	{ "name": "POOR",      "weight": 45.0, "small": 20.0,   "large": 60.0,    "color": Color(0.68, 0.68, 0.68) },
	{ "name": "COMMON",    "weight": 30.0, "small": 30.0,   "large": 160.0,   "color": Color(0.95, 0.96, 0.98) },
	{ "name": "UNCOMMON",  "weight": 15.0, "small": 50.0,   "large": 200.0,   "color": Color(0.30, 0.95, 0.45) },
	{ "name": "RARE",      "weight": 8.0,  "small": 100.0,  "large": 300.0,   "color": Color(0.28, 0.72, 1.00) },
	{ "name": "LEGENDARY", "weight": 2.0,  "small": 1000.0, "large": 10000.0, "color": Color(1.00, 0.78, 0.18) }
]

var _active_labels: Array[Dictionary] = []


func _ready() -> void:
	# Floor aur terrain ke collider ko ready hone ke liye 2 physics frames dein
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var possible_types: Array[SimpleItem.ItemType] = [
		SimpleItem.ItemType.FUEL_CAN,
		SimpleItem.ItemType.WATER_BOTTLE,
		SimpleItem.ItemType.ENGINE_OIL,
		SimpleItem.ItemType.LARGE_FUEL_CAN,
		SimpleItem.ItemType.LARGE_WATER_CAN,
		SimpleItem.ItemType.LARGE_ENGINE_OIL_CAN,
		SimpleItem.ItemType.REPAIR_KIT,
		SimpleItem.ItemType.FOOD_CAN
	]
	
	var spawned_offsets: Array[Vector3] = []
	var spawned_items: Array[SimpleItem] = []
	var scene_root := get_tree().current_scene
	
	for i in range(spawn_count):
		var item := SimpleItem.new()
		item.name = "Item_" + str(i)
		
		# Safe distance ke saath random position nikalna
		var valid_offset := Vector3(0.0, 0.4, 0.0)
		for attempt in range(25):
			var candidate := Vector3(
				randf_range(-spawn_radius, spawn_radius),
				0.4,
				randf_range(-spawn_radius, spawn_radius)
			)
			var too_close := false
			for pos in spawned_offsets:
				if candidate.distance_to(pos) < min_distance:
					too_close = true
					break
			if not too_close:
				valid_offset = candidate
				break
		
		spawned_offsets.append(valid_offset)
		
		# Pehle freeze karein aur item_type set karein
		item.freeze = true
		var chosen_type: SimpleItem.ItemType = possible_types.pick_random()
		item.item_type = chosen_type
		
		# Large items ko 60 base set karein + Rarity possibility lagayein
		var is_large: bool = chosen_type in [
			SimpleItem.ItemType.LARGE_FUEL_CAN,
			SimpleItem.ItemType.LARGE_WATER_CAN,
			SimpleItem.ItemType.LARGE_ENGINE_OIL_CAN
		]
		if is_large:
			item.max_amount = 60.0
			item.current_amount = 60.0
		
		var rarity: Dictionary = _pick_weighted_rarity()
		var final_val: float = float(rarity["large"]) if is_large else float(rarity["small"])
		
		# Scene mein add karke Spawner ki GLOBAL position par rakhein
		scene_root.add_child(item)
		item.global_position = global_position + valid_offset
		item.rotation.y = randf() * TAU
		
		# _ready() ke baad exact Rarity capacity aur naam apply karein
		item.max_amount = final_val
		item.current_amount = final_val
		item.item_name = "[%s] %s" % [str(rarity["name"]), item.item_name]
		
		# Spawn hui jagah par 3D Label lagayein (Player uthayega toh queue_free hoga)
		var lbl := Label3D.new()
		lbl.name = "SpawnLabel_" + str(i)
		lbl.text = "%s\n(%s: %.0f)" % [item.item_name, "LARGE" if is_large else "SMALL", final_val]
		lbl.font_size = 32
		lbl.outline_size = 8
		lbl.modulate = rarity["color"]
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.no_depth_test = false
		scene_root.add_child(lbl)
		lbl.global_position = item.global_position + Vector3(0.0, 0.65, 0.0)
		
		_active_labels.append({
			"item": item,
			"label": lbl,
			"orig_parent": scene_root
		})
		spawned_items.append(item)
	
	# 2 physics frames baad unfreeze karein taaki items aaram se zameen par gir kar rukein
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	for it in spawned_items:
		if is_instance_valid(it):
			it.collision_layer = 1
			it.collision_mask = 1
			it.freeze = false
			it.sleeping = false


func _pick_weighted_rarity() -> Dictionary:
	var total_weight := 0.0
	for r in RARITY_TIERS:
		total_weight += float(r["weight"])
	
	var roll := randf() * total_weight
	var accum := 0.0
	for r in RARITY_TIERS:
		accum += float(r["weight"])
		if roll <= accum:
			return r
	return RARITY_TIERS[0]


func _process(_delta: float) -> void:
	# Jaise hi player kisi item ko uthayega (parent change hoga ya freeze/queue_free hoga), label queue_free ho jayega
	for i in range(_active_labels.size() - 1, -1, -1):
		var entry: Dictionary = _active_labels[i]
		var it := entry["item"] as SimpleItem
		var lbl := entry["label"] as Label3D
		var orig_parent := entry["orig_parent"] as Node
		
		if not is_instance_valid(it) or it.get_parent() != orig_parent or it.freeze:
			if is_instance_valid(lbl):
				lbl.queue_free()
			_active_labels.remove_at(i)
		elif is_instance_valid(lbl):
			# Jab tak zameen par hai, label item ke upar follow karega
			lbl.global_position = it.global_position + Vector3(0.0, 0.65, 0.0)
