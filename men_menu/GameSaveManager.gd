extends Node

# ==========================================
# GLOBAL SAVE & SETTINGS MANAGER (AUTOLOAD: GameSaveManager)
# Android / Google Play Safe + Zero Fall-Through World Persistence
# ==========================================

const ROOT_FOLDER_NAME := "DriveBeyondHorizon"
const SAVE_ENC_KEY := "DBH_SKJ_Studio_2026_SecureKey!"
const SETTINGS_PATH := "user://game_settings.cfg"
const MAX_SLOTS := 3

var active_slot: int = 1
var pending_load_data: Dictionary = {}
var is_applying_save: bool = false

var settings: Dictionary = {
	"look_sensitivity": 0.005,
	"render_scale": 1.0,
	"shadows_enabled": true,
	"fog_enabled": true,
	"msaa_level": 0,
	"target_fps": 60,
	"master_volume": 0.85,
	"veh_steer_mode": 1,
	"veh_steer_sens": 16.0
}


func _ready() -> void:
	_ensure_save_dir()
	load_settings()
	apply_settings_to_engine()


func get_external_base_dir() -> String:
	if OS.has_feature("android"):
		var ext_root := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).get_base_dir()
		if ext_root == "" or not DirAccess.dir_exists_absolute(ext_root):
			ext_root = "/storage/emulated/0"
		return ext_root.path_join(ROOT_FOLDER_NAME)
	return "user://%s" % ROOT_FOLDER_NAME


func get_save_dir() -> String:
	return get_external_base_dir().path_join("Saves")


func get_media_dir() -> String:
	return get_external_base_dir().path_join("Media")


func get_music_dir() -> String:
	return get_external_base_dir().path_join("Music")


func _ensure_save_dir() -> void:
	if OS.has_feature("android"):
		OS.request_permissions()
	for d in [get_external_base_dir(), get_save_dir(), get_media_dir(), get_music_dir()]:
		if not DirAccess.dir_exists_absolute(d):
			DirAccess.make_dir_recursive_absolute(d)


# ==========================================
# SAFE TYPE CONVERTERS
# ==========================================
func _to_int(val: Variant, fallback: int = 0) -> int:
	if val == null: return fallback
	if val is int: return val
	if val is float: return int(val)
	if val is bool: return 1 if val else 0
	if val is String and val.is_valid_int(): return val.to_int()
	if val is String and val.is_valid_float(): return int(val.to_float())
	return fallback


func _to_float(val: Variant, fallback: float = 0.0) -> float:
	if val == null: return fallback
	if val is float: return val
	if val is int: return float(val)
	if val is String and val.is_valid_float(): return val.to_float()
	return fallback


# ==========================================
# 1. SETTINGS SAVE / LOAD
# ==========================================
func save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in settings.keys():
		cfg.set_value("settings", k, settings[k])
	cfg.save(SETTINGS_PATH)
	apply_settings_to_engine()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for k in settings.keys():
			if cfg.has_section_key("settings", k):
				settings[k] = cfg.get_value("settings", k)


func apply_settings_to_engine() -> void:
	if get_viewport() != null:
		get_viewport().scaling_3d_scale = _to_float(settings.get("render_scale"), 1.0)
		var msaa_modes: Array = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]
		get_viewport().msaa_3d = msaa_modes[clampi(_to_int(settings.get("msaa_level"), 0), 0, 2)]
	Engine.max_fps = _to_int(settings.get("target_fps"), 60)
	var vol: float = _to_float(settings.get("master_volume"), 0.85)
	AudioServer.set_bus_mute(0, vol <= 0.001)
	if vol > 0.001:
		AudioServer.set_bus_volume_db(0, linear_to_db(vol))


# ==========================================
# 2. SLOT HELPERS
# ==========================================
func get_slot_path(slot_idx: int) -> String:
	return get_save_dir().path_join("slot_%d.enc" % slot_idx)


func has_save_slot(slot_idx: int) -> bool:
	return FileAccess.file_exists(get_slot_path(slot_idx))


func get_slot_summary(slot_idx: int) -> Dictionary:
	var path: String = get_slot_path(slot_idx)
	if not FileAccess.file_exists(path):
		return { "exists": false }
	var f: FileAccess = FileAccess.open_encrypted_with_pass(path, FileAccess.READ, SAVE_ENC_KEY)
	if f == null:
		return { "exists": false }
	var txt: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return { "exists": false }
	return parsed


func delete_save_slot(slot_idx: int) -> void:
	var path: String = get_slot_path(slot_idx)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	_wipe_media_folder()


func delete_all_saves_and_media() -> void:
	for s in range(1, MAX_SLOTS + 1):
		var sp := get_slot_path(s)
		if FileAccess.file_exists(sp):
			DirAccess.remove_absolute(sp)
	_wipe_media_folder()
	pending_load_data.clear()
	_ensure_save_dir()


func _wipe_media_folder() -> void:
	var m_dir := get_media_dir()
	var dir := DirAccess.open(m_dir)
	if dir != null:
		dir.list_dir_begin()
		var fn := dir.get_next()
		while fn != "":
			if not dir.current_is_dir():
				dir.remove(fn)
			fn = dir.get_next()
		dir.list_dir_end()


func _serialize_social_posts(posts: Variant) -> Array:
	var out: Array = []
	if typeof(posts) != TYPE_ARRAY:
		return out
	for p in posts:
		if typeof(p) != TYPE_DICTIONARY:
			continue
		out.append({
			"title": str(p.get("title", "")),
			"caption": str(p.get("caption", "")),
			"is_video": bool(p.get("is_video", false)),
			"has_links": bool(p.get("has_links", false)),
			"duration": _to_float(p.get("duration"), 0.0),
			"views": _to_int(p.get("views"), 0),
			"likes": _to_int(p.get("likes"), 0),
			"earned": _to_int(p.get("earned"), 0),
			"age": _to_float(p.get("age"), 0.0),
			"expired": bool(p.get("expired", false)),
			"comments": p.get("comments", [])
		})
	return out


func _serialize_world_items_and_parts(tree: SceneTree, veh: Node3D) -> Dictionary:
	var items_out: Array = []
	var parts_out: Array = []
	var seen_rids: Dictionary = {}

	var root_nodes: Array[Node] = []
	if tree.current_scene != null:
		root_nodes.append(tree.current_scene)
	if tree.root != null:
		for ch in tree.root.get_children():
			if ch != self and not root_nodes.has(ch):
				root_nodes.append(ch)

	for r_node in root_nodes:
		for it_node in r_node.find_children("*", "SimpleItem", true, false):
			var it: SimpleItem = it_node as SimpleItem
			if not is_instance_valid(it) or it.is_queued_for_deletion():
				continue
			var id_num: int = it.get_instance_id()
			if seen_rids.has(id_num):
				continue
			seen_rids[id_num] = true

			if it.get_parent() != null and it.get_parent().get_class() == "StaticBody3D" and it.freeze and it.collision_layer == 0:
				continue

			var in_diggi: bool = false
			var diggi_local_pos: Array = [0.0, 0.0, 0.0]
			var diggi_local_rot: Array = [0.0, 0.0, 0.0]
			var parent_n: Node = it.get_parent()
			while parent_n != null:
				if (is_instance_valid(veh) and parent_n == veh) or parent_n.name.to_lower().contains("diggi") or parent_n.name.to_lower().contains("trunk"):
					in_diggi = true
					if parent_n is Node3D:
						var p3d: Node3D = parent_n as Node3D
						var lp: Vector3 = p3d.to_local(it.global_position)
						diggi_local_pos = [lp.x, lp.y, lp.z]
						diggi_local_rot = [it.rotation.x, it.rotation.y, it.rotation.z]
					break
				parent_n = parent_n.get_parent()

			if not in_diggi and is_instance_valid(veh):
				var local_to_veh: Vector3 = veh.to_local(it.global_position)
				if absf(local_to_veh.x) <= 1.45 and absf(local_to_veh.y) <= 1.65 and absf(local_to_veh.z) <= 3.2:
					in_diggi = true
					diggi_local_pos = [local_to_veh.x, local_to_veh.y, local_to_veh.z]
					diggi_local_rot = [it.rotation.x, it.rotation.y, it.rotation.z]

			var item_dict: Dictionary = {
				"item_type": _to_int(it.item_type, 0),
				"pos": [it.global_position.x, it.global_position.y, it.global_position.z],
				"rot": [it.global_rotation.x, it.global_rotation.y, it.global_rotation.z],
				"in_diggi": in_diggi,
				"diggi_local_pos": diggi_local_pos,
				"diggi_local_rot": diggi_local_rot,
				"freeze": bool(it.freeze)
			}
			for fluid_prop in ["fuel_amount", "oil_amount", "water_amount", "current_amount", "amount", "charges", "ammo_count"]:
				if fluid_prop in it:
					item_dict[fluid_prop] = _to_float(it.get(fluid_prop), 0.0)
			if "is_on" in it:
				item_dict["is_on"] = bool(it.get("is_on"))

			items_out.append(item_dict)

		for pt_node in r_node.find_children("*", "SimplePart", true, false):
			var sp: SimplePart = pt_node as SimplePart
			if not is_instance_valid(sp) or sp.is_queued_for_deletion():
				continue
			var pid: int = sp.get_instance_id()
			if seen_rids.has(pid):
				continue
			seen_rids[pid] = true

			if sp.get_parent() != null and sp.get_parent().get_class() == "StaticBody3D" and sp.freeze and sp.collision_layer == 0:
				continue

			var slot_name: String = ""
			if sp.is_mounted and is_instance_valid(sp.current_slot):
				slot_name = sp.current_slot.name

			var p_in_diggi: bool = false
			var p_local_pos: Array = [0.0, 0.0, 0.0]
			var p_local_rot: Array = [0.0, 0.0, 0.0]
			if not sp.is_mounted and is_instance_valid(veh):
				var p_parent: Node = sp.get_parent()
				var attached_to_veh: bool = false
				while p_parent != null:
					if p_parent == veh or p_parent.name.to_lower().contains("diggi"):
						attached_to_veh = true
						break
					p_parent = p_parent.get_parent()
				var lv: Vector3 = veh.to_local(sp.global_position)
				if attached_to_veh or (absf(lv.x) <= 1.45 and absf(lv.y) <= 1.65 and absf(lv.z) <= 3.2):
					p_in_diggi = true
					p_local_pos = [lv.x, lv.y, lv.z]
					p_local_rot = [sp.rotation.x, sp.rotation.y, sp.rotation.z]

			parts_out.append({
				"scene_path": sp.scene_file_path,
				"part_type": _to_int(sp.part_type, 0),
				"part_name": str(sp.part_name),
				"condition": _to_float(sp.condition, 100.0),
				"is_mounted": bool(sp.is_mounted),
				"slot_name": slot_name,
				"in_diggi": p_in_diggi,
				"diggi_local_pos": p_local_pos,
				"diggi_local_rot": p_local_rot,
				"pos": [sp.global_position.x, sp.global_position.y, sp.global_position.z],
				"rot": [sp.global_rotation.x, sp.global_rotation.y, sp.global_rotation.z]
			})

	return { "items": items_out, "parts": parts_out }


# ==========================================
# 3. FULL GAME SAVE (ANDROID & PLAY STORE SAFE)
# ==========================================
func save_full_game(slot_idx: int = -1) -> bool:
	if is_applying_save:
		return false
	if slot_idx > 0:
		active_slot = slot_idx

	_ensure_save_dir()

	var tree: SceneTree = get_tree()
	if tree == null or tree.current_scene == null:
		return false

	var data: Dictionary = {
		"exists": true,
		"slot": active_slot,
		"timestamp": Time.get_datetime_string_from_system(false, true),
		"player": {},
		"phone": {},
		"vehicle": {},
		"world_items": [],
		"world_parts": [],
		"world_seed": 104729
	}

	var p: Node3D = tree.get_first_node_in_group("P") as Node3D
	if is_instance_valid(p):
		var km: float = Vector2(p.global_position.x, p.global_position.z).length() / 1000.0
		var bag_counts: Dictionary = {}
		if "inventory_bag" in p and typeof(p.get("inventory_bag")) == TYPE_DICTIONARY:
			var bag: Dictionary = p.get("inventory_bag")
			for bid in bag.keys():
				if typeof(bag[bid]) == TYPE_DICTIONARY:
					bag_counts[bid] = _to_int(bag[bid].get("count"), 0)

		data["distance_km"] = snappedf(km, 0.01)
		data["player"] = {
			"pos": [p.global_position.x, p.global_position.y, p.global_position.z],
			"rot_y": p.global_rotation.y,
			"hp": _to_int(p.get("HP"), 500) if ("HP" in p) else 500,
			"hunger": _to_float(p.get("huger"), 100.0) if ("huger" in p) else 100.0,
			"water": _to_float(p.get("water"), 100.0) if ("water" in p) else 100.0,
			"stamina": _to_float(p.get("stamina"), 100.0) if ("stamina" in p) else 100.0,
			"money": _to_int(p.get("player_money"), 40000) if ("player_money" in p) else 40000,
			"venom": _to_float(p.get("venom_level"), 0.0) if ("venom_level" in p) else 0.0,
			"bag": bag_counts
		}

		if "_phone_system" in p and is_instance_valid(p.get("_phone_system")):
			var ps: Object = p.get("_phone_system")
			data["phone"] = {
				"data_balance_mb": _to_float(ps.get("data_balance_mb"), 1500.0),
				"yt_subscribers": _to_int(ps.get("yt_subscribers"), 0),
				"yt_total_views": _to_int(ps.get("yt_total_views"), 0),
				"yt_monetized": bool(ps.get("yt_monetized")),
				"ig_followers": _to_int(ps.get("ig_followers"), 0),
				"ig_total_views": _to_int(ps.get("ig_total_views"), 0),
				"ig_monetized": bool(ps.get("ig_monetized")),
				"tw_followers": _to_int(ps.get("tw_followers"), 1),
				"pending_creator": _to_int(ps.get("pending_creator_balance"), 0),
				"pending_usd": _to_float(ps.get("pending_usd_balance"), 0.0),
				"yt_paid_views": _to_int(ps.get("yt_paid_views"), 0),
				"ig_paid_views": _to_int(ps.get("ig_paid_views"), 0),
				"bank_transactions": ps.get("bank_transactions") if ps.get("bank_transactions") != null else [],
				"yt_posts": _serialize_social_posts(ps.get("yt_posts")),
				"insta_posts": _serialize_social_posts(ps.get("insta_posts")),
				"tweets": ps.get("tweets") if ps.get("tweets") != null else [],
				"fd_deposits": ps.get("fd_deposits") if ps.get("fd_deposits") != null else [],
				"stocks": ps.get("stocks") if ps.get("stocks") != null else [],
				"published_games": ps.get("published_games") if ps.get("published_games") != null else []
			}

	var veh: Node3D = tree.get_first_node_in_group("vehicle") as Node3D
	if is_instance_valid(veh):
		var v_dict: Dictionary = {
			"pos": [veh.global_position.x, veh.global_position.y, veh.global_position.z],
			"rot": [veh.global_rotation.x, veh.global_rotation.y, veh.global_rotation.z]
		}
		for prop in ["fuel", "current_fuel", "oil", "engine_oil", "water", "coolant", "radiator_water", "engine_heat"]:
			if prop in veh:
				v_dict[prop] = _to_float(veh.get(prop), 0.0)
		data["vehicle"] = v_dict

	var world_objs: Dictionary = _serialize_world_items_and_parts(tree, veh)
	data["world_items"] = world_objs["items"]
	data["world_parts"] = world_objs["parts"]

	for ch in tree.current_scene.find_children("*", "Node", true, false):
		if "world_seed" in ch:
			data["world_seed"] = _to_int(ch.get("world_seed"), 104729)
			break

	var f: FileAccess = FileAccess.open_encrypted_with_pass(get_slot_path(active_slot), FileAccess.WRITE, SAVE_ENC_KEY)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	f.close()
	return true


func prepare_load_slot(slot_idx: int) -> void:
	active_slot = slot_idx
	pending_load_data = get_slot_summary(slot_idx)


func _deserialize_social_posts(raw_list: Variant, target_array: Array[Dictionary]) -> void:
	target_array.clear()
	if typeof(raw_list) != TYPE_ARRAY:
		return
	for item in raw_list:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		var cmts: Array[String] = []
		if typeof(d.get("comments")) == TYPE_ARRAY:
			for c in d.get("comments"):
				cmts.append(str(c))
		target_array.append({
			"title": str(d.get("title", "")),
			"caption": str(d.get("caption", "")),
			"is_video": bool(d.get("is_video", false)),
			"has_links": bool(d.get("has_links", false)),
			"boost_timer": 0.0,
			"boost_power": 1.0,
			"tex": null,
			"frames": [],
			"duration": _to_float(d.get("duration"), 0.0),
			"views": _to_int(d.get("views"), 0),
			"likes": _to_int(d.get("likes"), 0),
			"earned": _to_int(d.get("earned"), 0),
			"age": _to_float(d.get("age"), 0.0),
			"sim_accum": 0.0,
			"expired": bool(d.get("expired", false)),
			"comments": cmts
		})


# ==========================================
# SAFE GROUND HEIGHT HELPER (PREVENTS FALLING THROUGH FLOOR!)
# ==========================================
func _get_safe_spawn_y(wx: float, wz: float, saved_y: float) -> float:
	var safe_y: float = saved_y
	var wrm := get_node_or_null("/root/WorldRoadMath")
	if wrm != null and wrm.has_method("get_terrain_height"):
		var raw_h: float = float(wrm.call("get_terrain_height", wx, wz))
		var road_h: float = float(wrm.call("get_road_y", wz)) if wrm.has_method("get_road_y") else raw_h
		var ground_y: float = clampf(raw_h, road_h - 3.2, road_h + 3.8)
		if safe_y < ground_y + 0.8:
			safe_y = ground_y + 1.35
	else:
		safe_y = maxf(saved_y, 1.5)
	return safe_y


# ==========================================
# 4. APPLY SAVED DATA TO WORLD (ZERO FALL-THROUGH + FULL SYNC)
# ==========================================
func apply_pending_save_to_world() -> void:
	if pending_load_data.is_empty() and has_save_slot(active_slot):
		pending_load_data = get_slot_summary(active_slot)

	if pending_load_data.is_empty() or not bool(pending_load_data.get("exists", false)):
		return

	var tree: SceneTree = get_tree()
	if tree == null or tree.current_scene == null:
		return

	is_applying_save = true

	var p: CharacterBody3D = tree.get_first_node_in_group("P") as CharacterBody3D
	var veh: Node3D = tree.get_first_node_in_group("vehicle") as Node3D

	var p_data: Dictionary = pending_load_data.get("player", {}) if typeof(pending_load_data.get("player")) == TYPE_DICTIONARY else {}
	var target_p_pos := Vector3(0.0, 2.0, 0.0)
	if is_instance_valid(p) and not p_data.is_empty():
		var pos_arr = p_data.get("pos", [0, 2, 0])
		if typeof(pos_arr) == TYPE_ARRAY and pos_arr.size() == 3:
			var px := _to_float(pos_arr[0], 0.0)
			var pz := _to_float(pos_arr[2], 0.0)
			var py := _get_safe_spawn_y(px, pz, _to_float(pos_arr[1], 2.0))
			target_p_pos = Vector3(px, py, pz)
			p.velocity = Vector3.ZERO
			p.global_position = target_p_pos
			p.global_rotation.y = _to_float(p_data.get("rot_y"), 0.0)

	var v_data = pending_load_data.get("vehicle", {})
	if is_instance_valid(veh) and typeof(v_data) == TYPE_DICTIONARY and not v_data.is_empty():
		var vpos = v_data.get("pos", [])
		var vrot = v_data.get("rot", [])
		if typeof(vpos) == TYPE_ARRAY and vpos.size() == 3:
			var vx := _to_float(vpos[0], 0.0)
			var vz := _to_float(vpos[2], 0.0)
			var vy := _get_safe_spawn_y(vx, vz, _to_float(vpos[1], 1.5))
			if veh is RigidBody3D:
				(veh as RigidBody3D).freeze = true
				(veh as RigidBody3D).linear_velocity = Vector3.ZERO
				(veh as RigidBody3D).angular_velocity = Vector3.ZERO
			veh.global_position = Vector3(vx, vy, vz)
			if typeof(vrot) == TYPE_ARRAY and vrot.size() == 3:
				veh.global_rotation = Vector3(_to_float(vrot[0], 0.0), _to_float(vrot[1], 0.0), _to_float(vrot[2], 0.0))

	# 3 physics frames tak hold karein taaki terrain collision ready ho jaye
	for _frame in range(3):
		await tree.physics_frame
		if is_instance_valid(p):
			p.velocity = Vector3.ZERO
			p.global_position = target_p_pos

	if is_instance_valid(veh) and veh is RigidBody3D:
		(veh as RigidBody3D).freeze = false
		(veh as RigidBody3D).sleeping = false
		for prop in ["fuel", "current_fuel", "oil", "engine_oil", "water", "coolant", "radiator_water", "engine_heat"]:
			if prop in veh and v_data.has(prop):
				veh.set(prop, _to_float(v_data.get(prop), 0.0))

	if is_instance_valid(p) and not p_data.is_empty():
		if "HP" in p: p.set("HP", _to_int(p_data.get("hp"), 500))
		if "huger" in p: p.set("huger", _to_float(p_data.get("hunger"), 100.0))
		if "water" in p: p.set("water", _to_float(p_data.get("water"), 100.0))
		if "stamina" in p: p.set("stamina", _to_float(p_data.get("stamina"), 100.0))
		if "player_money" in p:
			p.set("player_money", _to_int(p_data.get("money"), 40000))
			if p.has_method("add_money"):
				p.call("add_money", 0)
		if "venom_level" in p: p.set("venom_level", _to_float(p_data.get("venom"), 0.0))

		var bag_saved = p_data.get("bag", {})
		if "inventory_bag" in p and typeof(bag_saved) == TYPE_DICTIONARY and not bag_saved.is_empty():
			var bag: Dictionary = p.get("inventory_bag")
			for bid in bag_saved.keys():
				if bag.has(bid) and typeof(bag[bid]) == TYPE_DICTIONARY:
					bag[bid]["count"] = _to_int(bag_saved[bid], 0)
			if p.has_method("_sync_bag_and_quick_counts"):
				p.call("_sync_bag_and_quick_counts", true)

		var ph_data = pending_load_data.get("phone", {})
		if typeof(ph_data) == TYPE_DICTIONARY and not ph_data.is_empty() and "_phone_system" in p and is_instance_valid(p.get("_phone_system")):
			var ps: Object = p.get("_phone_system")
			ps.set("data_balance_mb", _to_float(ph_data.get("data_balance_mb"), 1500.0))
			ps.set("yt_subscribers", _to_int(ph_data.get("yt_subscribers"), 0))
			ps.set("yt_total_views", _to_int(ph_data.get("yt_total_views"), 0))
			ps.set("yt_monetized", bool(ph_data.get("yt_monetized", false)))
			ps.set("ig_followers", _to_int(ph_data.get("ig_followers"), 0))
			ps.set("ig_total_views", _to_int(ph_data.get("ig_total_views"), 0))
			ps.set("ig_monetized", bool(ph_data.get("ig_monetized", false)))
			ps.set("tw_followers", _to_int(ph_data.get("tw_followers"), 1))
			ps.set("pending_creator_balance", _to_int(ph_data.get("pending_creator"), 0))
			ps.set("pending_usd_balance", _to_float(ph_data.get("pending_usd"), 0.0))
			ps.set("yt_paid_views", _to_int(ph_data.get("yt_paid_views"), 0))
			ps.set("ig_paid_views", _to_int(ph_data.get("ig_paid_views"), 0))

			var tx_list: Array[String] = []
			if typeof(ph_data.get("bank_transactions")) == TYPE_ARRAY:
				for t_item in ph_data.get("bank_transactions"):
					tx_list.append(str(t_item))
			if not tx_list.is_empty():
				ps.set("bank_transactions", tx_list)

			_deserialize_social_posts(ph_data.get("yt_posts"), ps.yt_posts)
			_deserialize_social_posts(ph_data.get("insta_posts"), ps.insta_posts)
			if typeof(ph_data.get("tweets")) == TYPE_ARRAY: ps.set("tweets", ph_data.get("tweets"))
			if typeof(ph_data.get("fd_deposits")) == TYPE_ARRAY: ps.set("fd_deposits", ph_data.get("fd_deposits"))
			if typeof(ph_data.get("stocks")) == TYPE_ARRAY: ps.set("stocks", ph_data.get("stocks"))
			if typeof(ph_data.get("published_games")) == TYPE_ARRAY: ps.set("published_games", ph_data.get("published_games"))
			if ps.has_method("refresh_all_ui_after_load"):
				ps.call("refresh_all_ui_after_load")

	var saved_items = pending_load_data.get("world_items", [])
	if typeof(saved_items) == TYPE_ARRAY and not saved_items.is_empty():
		for old_it in tree.current_scene.find_children("*", "SimpleItem", true, false):
			if is_instance_valid(old_it):
				old_it.queue_free()

		for raw_it in saved_items:
			if typeof(raw_it) != TYPE_DICTIONARY:
				continue
			var idict: Dictionary = raw_it
			var new_it := SimpleItem.new()
			new_it.item_type = _to_int(idict.get("item_type"), 0) as SimpleItem.ItemType

			for fluid_prop in ["fuel_amount", "oil_amount", "water_amount", "current_amount", "amount", "charges", "ammo_count"]:
				if fluid_prop in new_it and idict.has(fluid_prop):
					new_it.set(fluid_prop, _to_float(idict.get(fluid_prop), 0.0))

			var in_diggi: bool = bool(idict.get("in_diggi", false))
			if in_diggi and is_instance_valid(veh):
				var lpos_arr = idict.get("diggi_local_pos", [0.0, 0.4, 1.5])
				var lrot_arr = idict.get("diggi_local_rot", [0.0, 0.0, 0.0])
				veh.add_child(new_it)
				new_it.position = Vector3(_to_float(lpos_arr[0], 0.0), _to_float(lpos_arr[1], 0.4), _to_float(lpos_arr[2], 1.5))
				new_it.rotation = Vector3(_to_float(lrot_arr[0], 0.0), _to_float(lrot_arr[1], 0.0), _to_float(lrot_arr[2], 0.0))
				new_it.freeze = true
				new_it.collision_layer = 2
				new_it.collision_mask = 0
			else:
				tree.current_scene.add_child(new_it)
				var wpos_arr = idict.get("pos", [0.0, 1.0, 0.0])
				var wrot_arr = idict.get("rot", [0.0, 0.0, 0.0])
				if typeof(wpos_arr) == TYPE_ARRAY and wpos_arr.size() == 3:
					var ix := _to_float(wpos_arr[0], 0.0)
					var iz := _to_float(wpos_arr[2], 0.0)
					var iy := _get_safe_spawn_y(ix, iz, _to_float(wpos_arr[1], 1.0))
					new_it.global_position = Vector3(ix, iy, iz)
				if typeof(wrot_arr) == TYPE_ARRAY and wrot_arr.size() == 3:
					new_it.global_rotation = Vector3(_to_float(wrot_arr[0], 0.0), _to_float(wrot_arr[1], 0.0), _to_float(wrot_arr[2], 0.0))
				new_it.freeze = bool(idict.get("freeze", false))

	var saved_parts = pending_load_data.get("world_parts", [])
	if typeof(saved_parts) == TYPE_ARRAY and not saved_parts.is_empty():
		var slot_map: Dictionary = {}
		var mounted_slot_names: Dictionary = {}
		if is_instance_valid(veh):
			for sl in veh.find_children("*", "PartSlot", true, false):
				slot_map[sl.name] = sl

		# Pehle check karo kaunse slots save mein mounted hain
		for raw_pt in saved_parts:
			if typeof(raw_pt) != TYPE_DICTIONARY:
				continue
			var pdict_chk: Dictionary = raw_pt
			if bool(pdict_chk.get("is_mounted", false)):
				var sn_chk: String = str(pdict_chk.get("slot_name", ""))
				if sn_chk != "":
					mounted_slot_names[sn_chk] = true

		# Jo slot save mein mounted NAHI hai, uska default scene part hata do (duplicate fix)
		for s_key in slot_map.keys():
			if not mounted_slot_names.has(s_key):
				var empty_sl: PartSlot = slot_map[s_key]
				if is_instance_valid(empty_sl.mounted_part):
					empty_sl.mounted_part.queue_free()
				empty_sl.mounted_part = null

		# Purane loose SimpleParts bhi clear kar do taaki reload pe double na hon
		for old_pt in tree.current_scene.find_children("*", "SimplePart", true, false):
			if is_instance_valid(old_pt) and not old_pt.is_mounted:
				old_pt.queue_free()

		if is_instance_valid(veh) and veh.has_method("_refresh_parts"):
			veh.call("_refresh_parts")

		for raw_pt in saved_parts:
			if typeof(raw_pt) != TYPE_DICTIONARY:
				continue
			var pdict: Dictionary = raw_pt
			var is_m: bool = bool(pdict.get("is_mounted", false))
			var s_name: String = str(pdict.get("slot_name", ""))

			if is_m and s_name != "" and slot_map.has(s_name):
				var sl_node: PartSlot = slot_map[s_name]
				if is_instance_valid(sl_node.mounted_part):
					sl_node.mounted_part.condition = _to_float(pdict.get("condition"), 100.0)
				continue

			var sc_path: String = str(pdict.get("scene_path", ""))
			var new_pt: SimplePart = null
			if sc_path != "" and ResourceLoader.exists(sc_path):
				var inst = (load(sc_path) as PackedScene).instantiate()
				if inst is SimplePart:
					new_pt = inst as SimplePart
			if new_pt == null:
				continue

			new_pt.is_mounted = false
			new_pt.current_slot = null
			new_pt.condition = _to_float(pdict.get("condition"), 100.0)

			if bool(pdict.get("in_diggi", false)) and is_instance_valid(veh):
				var pl_arr = pdict.get("diggi_local_pos", [0.0, 0.4, 1.5])
				var pr_arr = pdict.get("diggi_local_rot", [0.0, 0.0, 0.0])
				veh.add_child(new_pt)
				new_pt.position = Vector3(_to_float(pl_arr[0], 0.0), _to_float(pl_arr[1], 0.4), _to_float(pl_arr[2], 1.5))
				new_pt.rotation = Vector3(_to_float(pr_arr[0], 0.0), _to_float(pr_arr[1], 0.0), _to_float(pr_arr[2], 0.0))
				new_pt.freeze = true
				new_pt.collision_layer = 2
				new_pt.collision_mask = 0
			else:
				tree.current_scene.add_child(new_pt)
				var wp_arr = pdict.get("pos", [0.0, 1.0, 0.0])
				var wr_arr = pdict.get("rot", [0.0, 0.0, 0.0])
				var px2 := _to_float(wp_arr[0], 0.0)
				var pz2 := _to_float(wp_arr[2], 0.0)
				var py2 := _get_safe_spawn_y(px2, pz2, _to_float(wp_arr[1], 1.0))
				new_pt.global_position = Vector3(px2, py2, pz2)
				new_pt.global_rotation = Vector3(_to_float(wr_arr[0], 0.0), _to_float(wr_arr[1], 0.0), _to_float(wr_arr[2], 0.0))
				new_pt.freeze = false

	pending_load_data.clear()
	is_applying_save = false
