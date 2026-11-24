extends Area3D
class_name VehicleDiggi

@export var max_items: int = 16
@export var max_place_dist: float = 3.8
@export var auto_capture_on_drop: bool = true    # Diggi mein girte hi physics cargo ban jayega
@export var show_place_marker: bool = true       # DBH jaisa green placement dot

@export_group("Dynamic Physics & Box Boundary")
@export var slide_grip: float = 5.5              # Kam = turn/brake par zyada aage-peeche & left-right hilega (3.0 - 8.0)
@export var wall_margin: float = 0.18            # BoxShape3D ke kinare se andar ka gap taaki mesh bahar na nikle
@export var wall_bounce: float = 0.15            # Box ki deewar se takrane par halka bounce
@export var angular_damping: float = 9.0         # Turn ke saath rotation sync + zyada palatne se rokega

var stored_items: Array[Node3D] = []
var _vehicle: RigidBody3D = null
var _box_col: CollisionShape3D = null
var _preview_dot: MeshInstance3D = null
var _ignore_until: Dictionary = {}               # { instance_id: msec }
var _scan_timer: float = 0.0


func _ready() -> void:
	add_to_group("vehicle_diggi")

	# Layer 0 rakho taaki Player ka RayCast diggi ke aar-paar jakar andar ke items hit kar sake
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	monitoring = true

	_vehicle = _find_parent_vehicle()
	_disable_old_auto_diggi()

	# BoxShape3D dhoondho (nahi ho toh default bana do)
	for ch in get_children():
		if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
			_box_col = ch as CollisionShape3D
			break

	if _box_col == null:
		_box_col = CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.5, 1.1, 1.5)
		_box_col.shape = box
		add_child(_box_col)

	if show_place_marker:
		_create_preview_dot()

	body_entered.connect(_on_body_entered)


func _find_parent_vehicle() -> RigidBody3D:
	var cur: Node = get_parent()
	while cur != null:
		if cur is VehicleBody3D or cur.is_in_group("vehicle"):
			return cur as RigidBody3D
		cur = cur.get_parent()
	return null


# SimpleVehicle ka purana grid AutoDiggiArea band kar do taaki conflict na ho
func _disable_old_auto_diggi() -> void:
	if _vehicle == null:
		return
	if "enable_diggi" in _vehicle:
		_vehicle.set("enable_diggi", false)
	var old_area := _vehicle.get_node_or_null("AutoDiggiArea")
	if is_instance_valid(old_area):
		old_area.queue_free()


func _create_preview_dot() -> void:
	_preview_dot = MeshInstance3D.new()
	_preview_dot.name = "DiggiPlaceDot"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.16
	cyl.height = 0.015
	cyl.radial_segments = 16
	_preview_dot.mesh = cyl

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 1.0, 0.35, 0.72)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.no_depth_test = false
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_preview_dot.material_override = mat
	_preview_dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_preview_dot.visible = false
	add_child(_preview_dot)


func _get_box_extents() -> Dictionary:
	if is_instance_valid(_box_col) and _box_col.shape is BoxShape3D:
		return {
			"center": _box_col.position,
			"half": (_box_col.shape as BoxShape3D).size * 0.5
		}
	return { "center": Vector3.ZERO, "half": Vector3(0.75, 0.55, 0.75) }


func contains_world_point(world_pos: Vector3, margin: float = 0.22) -> bool:
	var ext := _get_box_extents()
	var c: Vector3 = ext["center"]
	var h: Vector3 = ext["half"]
	var lp := to_local(world_pos) - c
	return absf(lp.x) <= (h.x + margin) and absf(lp.y) <= (h.y + margin) and absf(lp.z) <= (h.z + margin)


# Exact placement point nikaalo (andar ka floor, stacked item ka top, ya fallback box floor)
func find_place_point(ray_origin: Vector3, ray_dir: Vector3, hit_pos: Vector3, has_hit: bool) -> Dictionary:
	if stored_items.size() >= max_items:
		return { "ok": false }

	# 1. Agar raycast diggi ke andar floor ya kisi stacked item par hit hua ho
	if has_hit and ray_origin.distance_to(hit_pos) <= max_place_dist:
		if contains_world_point(hit_pos, 0.25):
			return { "ok": true, "pos": hit_pos }

	# 2. Fallback: Agar Van ke andar alag floor collider na ho toh diggi box ke floor par aim track karo
	var ext := _get_box_extents()
	var c: Vector3 = ext["center"]
	var h: Vector3 = ext["half"]
	var floor_y := c.y - h.y

	var inv_tf := global_transform.affine_inverse()
	var l_orig := inv_tf * ray_origin
	var l_dir := (inv_tf.basis * ray_dir).normalized()

	if absf(l_dir.y) > 0.01:
		var t := (floor_y - l_orig.y) / l_dir.y
		if t > 0.25 and t <= max_place_dist:
			var lp := l_orig + l_dir * t
			if absf(lp.x - c.x) <= h.x and absf(lp.z - c.z) <= h.z:
				return { "ok": true, "pos": to_global(lp) }

	return { "ok": false }


func show_preview(world_pos: Vector3) -> void:
	if not is_instance_valid(_preview_dot):
		return
	_preview_dot.global_position = world_pos + (global_basis.y.normalized() * 0.02)
	_preview_dot.global_basis = global_basis.orthonormalized()
	_preview_dot.visible = true


func hide_preview() -> void:
	if is_instance_valid(_preview_dot):
		_preview_dot.visible = false


# ==========================================
# DYNAMIC PHYSICS CARGO REGISTER & BOX CLAMP
# ==========================================

func _get_item_local_aabb(item: Node3D) -> AABB:
	var combined := AABB()
	var has_any := false
	for ch in item.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		var rel_tf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != item:
			if cur is Node3D:
				rel_tf = (cur as Node3D).transform * rel_tf
			cur = cur.get_parent()
		var a := mi.mesh.get_aabb()
		var pts: Array[Vector3] = [
			a.position,
			a.position + Vector3(a.size.x, 0.0, 0.0),
			a.position + Vector3(0.0, a.size.y, 0.0),
			a.position + Vector3(0.0, 0.0, a.size.z),
			a.position + Vector3(a.size.x, a.size.y, 0.0),
			a.position + Vector3(a.size.x, 0.0, a.size.z),
			a.position + Vector3(0.0, a.size.y, a.size.z),
			a.position + a.size
		]
		var ta := AABB(rel_tf * pts[0], Vector3.ZERO)
		for i in range(1, pts.size()):
			ta = ta.expand(rel_tf * pts[i])
		if not has_any:
			combined = ta
			has_any = true
		else:
			combined = combined.merge(ta)

	return combined if has_any else AABB(Vector3(-0.2, -0.2, -0.2), Vector3(0.4, 0.4, 0.4))


func _register_dynamic_cargo(item: Node3D, place_tf: Transform3D, snap_to_tf: bool) -> bool:
	if not is_instance_valid(item) or not (item is RigidBody3D):
		return false
	if stored_items.size() >= max_items and not stored_items.has(item):
		return false
	if item is SimplePart and (item as SimplePart).is_mounted:
		return false

	# Purana freeze/weld lock band karo taaki item freely react kar sake
	if "enable_diggi_auto_lock" in item:
		item.set("enable_diggi_auto_lock", false)
	if item.has_method("_unlock_from_cargo"):
		item.call("_unlock_from_cargo")

	if not stored_items.has(item):
		stored_items.append(item)

	for ch in item.get_children():
		if ch is CollisionShape3D or ch is CollisionPolygon3D:
			ch.disabled = false

	# Dynamic RigidBody ko world root mein rakho (VehicleBody3D ke child mein rakhne se double-velocity glitch hota hai)
	var world_root := _vehicle.get_parent() if is_instance_valid(_vehicle) and _vehicle.get_parent() != null else get_tree().current_scene
	item.top_level = false
	if world_root != null and item.get_parent() != world_root:
		item.reparent(world_root, true)

	var rb := item as RigidBody3D
	rb.freeze = false
	rb.sleeping = false
	rb.can_sleep = false
	rb.continuous_cd = true
	rb.collision_layer = 1
	rb.collision_mask = 1

	if snap_to_tf:
		rb.global_transform = place_tf
		if is_instance_valid(_vehicle):
			var r_off := place_tf.origin - _vehicle.global_position
			rb.linear_velocity = _vehicle.linear_velocity + _vehicle.angular_velocity.cross(r_off)
			rb.angular_velocity = _vehicle.angular_velocity
		else:
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
		PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, rb.global_transform)

	rb.set_meta("_in_diggi", self)
	return true


# DBH Aim & Place: Exact jahan aim kiya hai wahan rakh kar dynamic physics chalu karo
func pack_item_at(item: Node3D, world_pos: Vector3, player_forward: Vector3) -> bool:
	if not is_instance_valid(item):
		return false

	var up_v := global_basis.y.normalized()
	var fwd := player_forward - up_v * player_forward.dot(up_v)
	if fwd.length_squared() < 0.01:
		fwd = global_basis.z.normalized()
	else:
		fwd = fwd.normalized()
	var right_v := up_v.cross(fwd).normalized()
	var place_basis := Basis(right_v, up_v, fwd).orthonormalized()

	var local_aabb := _get_item_local_aabb(item)
	var center := local_aabb.get_center()
	var bottom_center_local := Vector3(center.x, local_aabb.position.y, center.z)
	var target_origin := (world_pos + up_v * 0.02) - (place_basis * bottom_center_local)
	var target_tf := Transform3D(place_basis, target_origin)

	hide_preview()
	return _register_dynamic_cargo(item, target_tf, true)


func pack_item_in_place(item: Node3D) -> bool:
	if not is_instance_valid(item):
		return false
	return _register_dynamic_cargo(item, item.global_transform, false)


# Diggi se wapas haath mein uthane ke liye
func unpack_item(item: Node3D) -> void:
	if not is_instance_valid(item):
		return
	stored_items.erase(item)
	_ignore_until[item.get_instance_id()] = Time.get_ticks_msec() + 1600
	if item.has_meta("_in_diggi"):
		item.remove_meta("_in_diggi")
	if "enable_diggi_auto_lock" in item:
		item.set("enable_diggi_auto_lock", true)


func _is_storable(body: Node3D) -> bool:
	if body == _vehicle or not (body is RigidBody3D):
		return false
	var rb := body as RigidBody3D
	if rb.freeze or rb.top_level:
		return false
	if body is SimplePart:
		return not (body as SimplePart).is_mounted
	for grp in ["carry", "item", "car_part", "tyre", "wheel", "gun"]:
		if body.is_in_group(grp):
			return true
	return body.has_method("use_item")


func _on_body_entered(body: Node3D) -> void:
	if not auto_capture_on_drop or not _is_storable(body):
		return
	if stored_items.size() >= max_items or stored_items.has(body):
		return

	var bid := body.get_instance_id()
	if _ignore_until.has(bid) and Time.get_ticks_msec() < int(_ignore_until[bid]):
		return

	pack_item_in_place(body)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_vehicle) or not is_instance_valid(_box_col):
		return

	# Agar player ne box ke andar khade hokar koi item drop kiya toh usko bhi turant capture karo
	if auto_capture_on_drop and stored_items.size() < max_items:
		_scan_timer -= delta
		if _scan_timer <= 0.0:
			_scan_timer = 0.14
			for b in get_overlapping_bodies():
				if b is Node3D and not stored_items.has(b) and _is_storable(b as Node3D):
					var bid := b.get_instance_id()
					if not (_ignore_until.has(bid) and Time.get_ticks_msec() < int(_ignore_until[bid])):
						pack_item_in_place(b as Node3D)

	if stored_items.is_empty():
		return

	var box := _box_col.shape as BoxShape3D
	if box == null:
		return

	var half := box.size * 0.5
	var limit := (half - Vector3.ONE * wall_margin).max(Vector3(0.05, 0.05, 0.05))
	var box_basis := _box_col.global_basis.orthonormalized()
	var inv_basis := box_basis.inverse()
	var damp := clampf(slide_grip * delta, 0.0, 0.85)
	var ang_damp := clampf(angular_damping * delta, 0.0, 0.90)

	for i in range(stored_items.size() - 1, -1, -1):
		var item := stored_items[i]
		if not is_instance_valid(item) or not (item is RigidBody3D):
			stored_items.remove_at(i)
			continue

		var rb := item as RigidBody3D
		# Player ne item utha liya ya slot par mount kar diya -> list se nikalo
		if rb.freeze or rb.top_level or (rb is SimplePart and (rb as SimplePart).is_mounted):
			unpack_item(rb)
			continue

		# 1. Van ki exact speed + turn swing us item ki jagah par
		var r_off := rb.global_position - _vehicle.global_position
		var surface_vel := _vehicle.linear_velocity + _vehicle.angular_velocity.cross(r_off)
		var rel_local := inv_basis * (rb.linear_velocity - surface_vel)

		# 2. Inertia reaction: Van mudne / brake / accelerate par item left-right & aage-peeche slide karega
		rel_local.x = lerpf(rel_local.x, 0.0, damp)
		rel_local.z = lerpf(rel_local.z, 0.0, damp)
		rb.angular_velocity = rb.angular_velocity.lerp(_vehicle.angular_velocity, ang_damp)

		# 3. Strict Box Clamp: Sirf Area3D ke BoxShape3D collision ke andar hi rahega
		var lp := _box_col.to_local(rb.global_position)
		var clamped := false

		if lp.x > limit.x:
			lp.x = limit.x
			if rel_local.x > 0.0: rel_local.x = -rel_local.x * wall_bounce
			clamped = true
		elif lp.x < -limit.x:
			lp.x = -limit.x
			if rel_local.x < 0.0: rel_local.x = -rel_local.x * wall_bounce
			clamped = true

		if lp.y > limit.y:
			lp.y = limit.y
			if rel_local.y > 0.0: rel_local.y = -rel_local.y * wall_bounce
			clamped = true
		elif lp.y < -limit.y:
			lp.y = -limit.y
			if rel_local.y < 0.0: rel_local.y = -rel_local.y * wall_bounce
			clamped = true

		if lp.z > limit.z:
			lp.z = limit.z
			if rel_local.z > 0.0: rel_local.z = -rel_local.z * wall_bounce
			clamped = true
		elif lp.z < -limit.z:
			lp.z = -limit.z
			if rel_local.z < 0.0: rel_local.z = -rel_local.z * wall_bounce
			clamped = true

		rb.linear_velocity = surface_vel + (box_basis * rel_local)
		if clamped:
			rb.global_position = _box_col.to_global(lp)
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, rb.global_transform)
