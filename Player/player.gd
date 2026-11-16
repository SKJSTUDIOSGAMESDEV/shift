extends CharacterBody3D

const SPEED = 5.0
const CARRY_SPEED = 3.2
const JUMP_VELOCITY = 4.5
const CARRY_GROUPS: Array[String] = ["carry", "item", "car_part", "tyre", "wheel"]

@export var carry_offset: Vector3 = Vector3.ZERO
@export var drop_throw_force: float = 2.5
@export var vehicle_button_hide_dist: float = 5.0
@export var auto_attach_dist: float = 1.5   # Itne paas jaate hi apne aap attach
@export var ghost_show_dist: float = 3.8    # Itni doori se green ghost dikhega

@onready var head: Node3D = $head
@onready var body: CollisionShape3D = $body
@onready var hud: Control = $HUD
@onready var hand_ray_cast: RayCast3D = $head/RayCast3D
@onready var hand_for_gun_only: Node3D = $head/gun_hand
@onready var item_hand: Node3D = find_child("Item_hand", true, false) as Node3D
@onready var camera: Camera3D = $head/Camera3D
@onready var V_enter_button = get_node_or_null("HUD/enter_v") if has_node("HUD/enter_v") else get_node_or_null("HUD/Bag_pack/enter_v")

@onready var cross_top = $HUD/cross/Line2D
@onready var cross_bottom = $HUD/cross/Line2D2
@onready var cross_right = $HUD/cross/Line2D3
@onready var cross_left = $HUD/cross/Line2D4

var hand_btn_cd_ms: int = 0
var current_gun: Node3D = null
var carried_item: Node3D = null
var carried_original_parent: Node = null
var _carried_mesh_center: Vector3 = Vector3.ZERO
var hovered_slot: PartSlot = null
var nearby_vehicle: Node3D = null
var is_aiming: bool = false
var is_moving: bool = false
var is_driving: bool = false
var cross_tween: Tween

var inspect_hud_label: Label = null
var inspect_timer: float = 0.0
var last_inspect_text: String = ""

var HP: int = 500
var huger: float = 100.0
var water: float = 100.0

var drag_sensitivity: float = 0.005


func _input(event: InputEvent) -> void:
	if is_driving:
		return
	if event is InputEventScreenDrag and event.position.x > 400:
		rotate_y(-event.relative.x * drag_sensitivity)
		head.rotate_x(-event.relative.y * drag_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-60), deg_to_rad(70))
		_sync_carried_item_transform()


func _ready() -> void:
	add_to_group("P")

	if is_instance_valid(hand_ray_cast):
		hand_ray_cast.collision_mask |= 8   # Layer 4 (Mounted parts & PartSlots)
		hand_ray_cast.collide_with_areas = true

	if V_enter_button:
		if V_enter_button.get_parent() == $HUD/Bag_pack:
			V_enter_button.reparent(hud, true)
		V_enter_button.hide()
		if V_enter_button.has_signal("pressed") and not V_enter_button.pressed.is_connected(_on_enter_v_pressed):
			V_enter_button.pressed.connect(_on_enter_v_pressed)

	inspect_hud_label = get_node_or_null("HUD/PartInspectLabel") as Label
	if inspect_hud_label == null and is_instance_valid(hud):
		inspect_hud_label = Label.new()
		inspect_hud_label.name = "PartInspectLabel"
		inspect_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inspect_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inspect_hud_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		inspect_hud_label.anchor_left = 0.5
		inspect_hud_label.anchor_right = 0.5
		inspect_hud_label.anchor_top = 0.5
		inspect_hud_label.anchor_bottom = 0.5
		inspect_hud_label.offset_left = -220.0
		inspect_hud_label.offset_right = 220.0
		inspect_hud_label.offset_top = 48.0
		inspect_hud_label.offset_bottom = 120.0
		inspect_hud_label.add_theme_font_size_override("font_size", 26)
		inspect_hud_label.add_theme_color_override("font_outline_color", Color.BLACK)
		inspect_hud_label.add_theme_constant_override("outline_size", 6)
		inspect_hud_label.visible = false
		hud.add_child(inspect_hud_label)

	$HUD/Bag_pack.hide()
	animate_crosshair(false)

	Bag.add_item("hb_ammo", 300)
	Bag.add_item("l96_ammo", 120)
	Bag.add_item("l96", 1)
	Bag.add_item("hb_gun", 1)
	Bag.add_item("food1", 5)
	Bag.add_item("food2", 5)
	Bag.add_item("food3", 5)
	Bag.add_item("food4", 5)
	Bag.add_item("water_bottle", 5)
	Bag.add_item("medkit", 5)
	Bag.add_item("USP_AMMO", 90)
	Bag.add_item("USP", 1)

	update_bag_ui()


# Player ke mudne par haath ka har item (SimplePart + normal items) 100% saath rotate karega
func _sync_carried_item_transform() -> void:
	if is_driving or not is_instance_valid(carried_item):
		return
	var use_hand: bool = is_instance_valid(item_hand) and head.is_ancestor_of(item_hand)
	var look_basis: Basis = (item_hand.global_basis if use_hand else camera.global_basis).orthonormalized()
	var anchor_pos: Vector3 = item_hand.to_global(carry_offset) if use_hand else (camera.global_position + (-look_basis.z * 1.55) + (-look_basis.y * 0.22) + (look_basis * carry_offset))
	var target_tf := Transform3D(look_basis, anchor_pos - (look_basis * _carried_mesh_center))
	carried_item.global_transform = target_tf
	if carried_item is RigidBody3D:
		PhysicsServer3D.body_set_state((carried_item as RigidBody3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target_tf)


func _process(_delta: float) -> void:
	_sync_carried_item_transform()


func _physics_process(delta: float) -> void:
	if carried_item != null and not is_instance_valid(carried_item):
		_clear_carry_state()

	$Label.text = str(Engine.get_frames_per_second())
	$HUD/HP.value = HP
	$HUD/huger.value = huger
	$HUD/water.value = water

	inspect_timer -= delta
	if inspect_timer <= 0.0:
		inspect_timer = 0.08
		_update_part_inspect()

	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY

	if carried_item == null and Input.is_action_pressed("ui_menu"):
		if is_instance_valid(current_gun) and current_gun.has_method("shoot"):
			current_gun.shoot()
			animate_crosshair(true, 0.1)

	var active_speed: float = CARRY_SPEED if carried_item != null else SPEED
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * active_speed
		velocity.z = direction.z * active_speed
		if not is_moving and not Input.is_action_pressed("ui_menu"):
			is_moving = true
			animate_crosshair(true, 0.3)
	else:
		velocity.x = move_toward(velocity.x, 0, active_speed)
		velocity.z = move_toward(velocity.z, 0, active_speed)
		if is_moving and not Input.is_action_pressed("ui_menu"):
			is_moving = false
			animate_crosshair(false, 0.3)

	move_and_slide()
	_sync_carried_item_transform()
	_check_vehicle_touch()


# ==========================================
# AUTO-ATTACH + GREEN GHOST + PART INSPECT
# ==========================================

func _clear_hovered_slot() -> void:
	if is_instance_valid(hovered_slot):
		hovered_slot.set_ghost_visible(false)
	hovered_slot = null


func _find_nearest_slot(part: SimplePart) -> PartSlot:
	if not is_instance_valid(part):
		return null

	var part_pos := part.to_global(_carried_mesh_center)
	var best_slot: PartSlot = null
	var best_dist := ghost_show_dist

	for node in get_tree().get_nodes_in_group("part_slots"):
		var slot := node as PartSlot
		if slot == null or not slot.can_attach(part):
			continue
		var d := part_pos.distance_to(slot.get_snap_position())
		if d < best_dist:
			best_dist = d
			best_slot = slot

	return best_slot



func _update_part_inspect() -> void:
	if not is_instance_valid(inspect_hud_label):
		return
	if is_driving or $HUD/Bag_pack.visible:
		_clear_hovered_slot()
		inspect_hud_label.visible = false
		last_inspect_text = ""
		return

	# 1. Haath mein SimplePart hai -> slot ke paas le jaate hi AUTO-ATTACH
	if carried_item is SimplePart:
		var sp := carried_item as SimplePart
		var slot := _find_nearest_slot(sp)
		if slot != null:
			var dist := sp.to_global(_carried_mesh_center).distance_to(slot.get_snap_position())

			if dist <= auto_attach_dist:
				sp.top_level = false
				if slot.attach(sp):
					PhysicsServer3D.body_set_state(sp.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, sp.global_transform)
					_clear_hovered_slot()
					_clear_carry_state()
					inspect_hud_label.visible = false
					last_inspect_text = ""
					return
				else:
					sp.top_level = true

			if hovered_slot != slot:
				_clear_hovered_slot()
				hovered_slot = slot
			slot.set_ghost_visible(true)

			var tip := "PAAS LE JAO: " + sp.part_name.to_upper()
			if tip != last_inspect_text:
				last_inspect_text = tip
				inspect_hud_label.text = tip
				inspect_hud_label.modulate = Color(0.28, 1.0, 0.35)
			inspect_hud_label.visible = true
			return

	_clear_hovered_slot()

	# 2. Haath khali hai -> RayCast se SimplePart dekho (Pickup / Detach)
	if is_instance_valid(hand_ray_cast) and hand_ray_cast.is_colliding():
		var col: Object = hand_ray_cast.get_collider()
		if col is SimplePart:
			var sp := col as SimplePart
			var info: Dictionary = sp.get_inspect_info()
			var txt: String = str(info.get("text", ""))
			if carried_item == null:
				txt += "\n[HAND: DETACH]" if sp.is_mounted else "\n[HAND: PICKUP]"

			if txt != last_inspect_text:
				last_inspect_text = txt
				inspect_hud_label.text = txt
				inspect_hud_label.modulate = info.get("color", Color.WHITE)
			inspect_hud_label.visible = true
			return

	inspect_hud_label.visible = false
	last_inspect_text = ""


func _find_vehicle_from_node(n: Node) -> Node3D:
	var cur: Node = n
	while cur != null:
		if cur is VehicleBody3D or cur.is_in_group("vehicle"):
			return cur as Node3D
		cur = cur.get_parent()
	return null


# ==========================================
# VEHICLE TOUCH DETECT (enter_v Button)
# ==========================================

func _check_vehicle_touch() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i).get_collider()
		var veh: Node3D = _find_vehicle_from_node(col as Node)
		if veh != null and veh.has_method("enter_vehicle"):
			nearby_vehicle = veh
			if V_enter_button and not $HUD/Bag_pack.visible:
				V_enter_button.show()
			return

	if nearby_vehicle != null:
		if not is_instance_valid(nearby_vehicle) or global_position.distance_squared_to(nearby_vehicle.global_position) > (vehicle_button_hide_dist * vehicle_button_hide_dist):
			nearby_vehicle = null
			if V_enter_button:
				V_enter_button.hide()


func _on_enter_v_pressed() -> void:
	if is_driving or not is_instance_valid(nearby_vehicle):
		return
	if nearby_vehicle.has_method("enter_vehicle"):
		var target_vehicle := nearby_vehicle
		nearby_vehicle = null
		if V_enter_button:
			V_enter_button.hide()
		target_vehicle.enter_vehicle(self)


func enter_vehicle_mode() -> void:
	_clear_hovered_slot()
	nearby_vehicle = null
	if V_enter_button: V_enter_button.hide()
	if is_instance_valid(inspect_hud_label): inspect_hud_label.visible = false
	if is_instance_valid(carried_item): _drop_carry_item()
	if $HUD/Bag_pack.visible: _on_bag_pressed()

	is_driving = true
	is_aiming = false
	velocity = Vector3.ZERO
	camera.fov = 75
	head.rotation = Vector3.ZERO

	if is_instance_valid(current_gun):
		current_gun.hide()
		if current_gun.get("sc"): current_gun.sc.hide()

	body.set_deferred("disabled", true)
	hud.hide()
	set_process(false)
	set_physics_process(false)


func exit_vehicle_mode() -> void:
	is_driving = false
	nearby_vehicle = null
	velocity = Vector3.ZERO
	head.rotation = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	camera.current = true

	hud.show()
	if V_enter_button: V_enter_button.hide()
	$HUD/cross.show()
	if is_instance_valid(current_gun):
		hand_for_gun_only.position = Vector3(0.125, -0.115, -0.371)
		current_gun.show()

	body.set_deferred("disabled", false)
	set_process(true)
	set_physics_process(true)


# ==========================================
# HAND INTERACTION (DETACH / PICKUP / DROP)
# ==========================================

func _on_hand_button_pressed() -> void:
	if is_driving:
		return

	var now: int = Time.get_ticks_msec()
	if now < hand_btn_cd_ms:
		return
	hand_btn_cd_ms = now + 300

	# 1. Agar haath mein koi item/part hai -> Drop kar do
	if is_instance_valid(carried_item):
		_drop_carry_item()
		return
	else:
		carried_item = null

	# 2. Agar haath mein gun hai -> Drop gun
	if is_instance_valid(current_gun):
		current_gun.dp()
		current_gun = null
		is_aiming = false
		camera.fov = 75
		return
	else:
		current_gun = null

	# 3. RayCast se saamne wali cheez uthao / detach karo
	hand_ray_cast.force_raycast_update()
	var hit_object = hand_ray_cast.get_collider() if hand_ray_cast.is_colliding() else null
	if hit_object == null:
		return

	if hit_object.is_in_group("gun") and hit_object.has_method("pp") and hit_object.has_method("dp"):
		current_gun = hit_object
		current_gun.reparent(hand_for_gun_only)
		current_gun.global_transform = hand_for_gun_only.global_transform
		current_gun.position = Vector3.ZERO
		current_gun.rotation = Vector3.ZERO
		current_gun.pp()
		return

	if hit_object is SimplePart:
		var sp := hit_object as SimplePart
		if sp.is_mounted and is_instance_valid(sp.current_slot):
			sp = sp.current_slot.detach(get_tree().current_scene)
		if is_instance_valid(sp):
			_pickup_carry_item(sp)
		return

	if _is_carriable(hit_object):
		_pickup_carry_item(hit_object)


func _on_door_button_pressed() -> void:
	if is_driving or not is_instance_valid(hand_ray_cast):
		return
	hand_ray_cast.force_raycast_update()
	if hand_ray_cast.is_colliding():
		var col = hand_ray_cast.get_collider()
		if col is SimplePart and (col as SimplePart).is_door:
			(col as SimplePart).toggle_door()


func repair_looking_part(amount: float = 25.0) -> bool:
	if is_driving or not is_instance_valid(hand_ray_cast):
		return false
	hand_ray_cast.force_raycast_update()
	if hand_ray_cast.is_colliding():
		var col = hand_ray_cast.get_collider()
		if col is SimplePart:
			(col as SimplePart).repair(amount)
			return true
	return false


func _clear_carry_state() -> void:
	carried_item = null
	carried_original_parent = null
	_carried_mesh_center = Vector3.ZERO
	camera.fov = 75
	$HUD/cross.show()


func _is_carriable(node: Node) -> bool:
	for grp in CARRY_GROUPS:
		if node.is_in_group(grp):
			return true
	return false


func _get_item_mesh_center(item: Node3D) -> Vector3:
	for ch in item.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = ch as MeshInstance3D
		if mi.mesh != null:
			var rel_tf := Transform3D.IDENTITY
			var cur: Node = mi
			while cur != null and cur != item:
				if cur is Node3D:
					rel_tf = (cur as Node3D).transform * rel_tf
				cur = cur.get_parent()
			return rel_tf * mi.mesh.get_aabb().get_center()
	return Vector3.ZERO


func _pickup_carry_item(item: Node3D) -> void:
	if is_instance_valid(carried_item):
		return

	carried_item = item
	carried_original_parent = item.get_parent()
	_carried_mesh_center = _get_item_mesh_center(item)

	if item is SimplePart:
		var hand_target: Node3D = item_hand if is_instance_valid(item_hand) else camera
		(item as SimplePart).hold_in_hand(hand_target, carry_offset)
		item.top_level = true
	else:
		if item is RigidBody3D:
			item.freeze = true
			item.linear_velocity = Vector3.ZERO
			item.angular_velocity = Vector3.ZERO
		item.top_level = true
		_set_item_collisions_disabled(item, true)

	_sync_carried_item_transform()
	is_aiming = false
	camera.fov = 85
	$HUD/cross.hide()


func _drop_carry_item() -> void:
	if not is_instance_valid(carried_item):
		_clear_carry_state()
		return

	_clear_hovered_slot()
	var item: Node3D = carried_item
	var mc: Vector3 = _carried_mesh_center
	var look_basis: Basis = camera.global_basis.orthonormalized()
	var drop_pos: Vector3 = camera.global_position + (-look_basis.z * 1.9)
	var drop_tf := Transform3D(look_basis, drop_pos - (look_basis * mc))
	var world_root: Node = get_tree().current_scene
	var throw_impulse: Vector3 = -look_basis.z * drop_throw_force

	_clear_carry_state()

	if item is SimplePart:
		var sp := item as SimplePart
		sp.top_level = false
		sp.detach(world_root)
		sp.global_transform = drop_tf
		PhysicsServer3D.body_set_state(sp.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, drop_tf)
		sp.linear_velocity = Vector3.ZERO
		sp.angular_velocity = Vector3.ZERO
		sp.apply_central_impulse(throw_impulse)
		return

	item.top_level = false
	if item.get_parent() != world_root:
		item.reparent(world_root, true)
	item.global_transform = drop_tf
	_set_item_collisions_disabled(item, false)
	if item is RigidBody3D:
		var rb := item as RigidBody3D
		rb.freeze = false
		PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, drop_tf)
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.apply_central_impulse(throw_impulse)


func _set_item_collisions_disabled(item: Node, disabled: bool) -> void:
	for child in item.get_children():
		if child is CollisionShape3D or child is CollisionPolygon3D:
			child.set_deferred("disabled", disabled)


# ==========================================
# CROSSHAIR & INVENTORY (BAG) UI
# ==========================================

func animate_crosshair(expand: bool, duration: float = 0.3) -> void:
	if cross_tween: cross_tween.kill()
	cross_tween = create_tween()
	cross_tween.set_parallel(true)
	if expand:
		cross_tween.tween_property(cross_top, "position", Vector2(20, -15), duration)
		cross_tween.tween_property(cross_bottom, "position", Vector2(20, 50), duration)
		cross_tween.tween_property(cross_right, "position", Vector2(60, 16), duration)
		cross_tween.tween_property(cross_left, "position", Vector2(-20, 16), duration)
	else:
		cross_tween.tween_property(cross_top, "position", Vector2(20, -8), duration)
		cross_tween.tween_property(cross_bottom, "position", Vector2(20, 41), duration)
		cross_tween.tween_property(cross_right, "position", Vector2(48, 16), duration)
		cross_tween.tween_property(cross_left, "position", Vector2(-8, 16), duration)
	cross_tween.set_parallel(false)
	if expand and Input.is_action_pressed("ui_menu"):
		cross_tween.tween_callback(func(): animate_crosshair(is_moving, 0.2)).set_delay(0.1)


func update_bag_ui() -> void:
	var item_list = $HUD/Bag_pack/ItemList
	item_list.clear()
	for key in Bag.Items:
		if Bag.Items[key]["has_i"] == true:
			var i_amount = Bag.Items[key]["much"]
			var item_index = item_list.add_item(Bag.Items[key]["name"] + " x" + str(i_amount), Bag.Items[key]["icon"])
			item_list.set_item_metadata(item_index, key)


func _on_item_list_item_clicked(index: int, _at_position: Vector2, _mouse_button_index: int) -> void:
	$HUD/Bag_pack/TextureRect.texture = $HUD/Bag_pack/ItemList.get_item_icon(index)
	$HUD/Bag_pack/TextureRect/Label.text = str(Bag.get_details($HUD/Bag_pack/ItemList.get_item_metadata(index)))


func _on_item_list_item_selected(index: int) -> void:
	$HUD/Bag_pack/TextureRect.texture = $HUD/Bag_pack/ItemList.get_item_icon(index)
	$HUD/Bag_pack/TextureRect/Label.text = str(Bag.get_details($HUD/Bag_pack/ItemList.get_item_metadata(index)))


func _on_item_list_item_activated(index: int) -> void:
	var item_key = $HUD/Bag_pack/ItemList.get_item_metadata(index)
	match item_key:
		"hb_gun":
			if current_gun == null and not is_instance_valid(carried_item): equip_gun("res://weapons/hb_gun.scn", "hb_gun")
		"l96":
			if current_gun == null and not is_instance_valid(carried_item): equip_gun("res://weapons/l_96.scn", "l96")
		"USP":
			if current_gun == null and not is_instance_valid(carried_item): equip_gun("res://weapons/pistol.scn", "USP")
		"medkit":
			if HP < 500: Bag.use_item("medkit", 1); HP = clampi(HP + 100, 0, 500)
		"water_bottle":
			if water < 100.0: Bag.use_item("water_bottle", 1); water = clampf(water + 50.0, 0.0, 100.0)
		"food1", "food2", "food3", "food4":
			if huger < 100.0:
				Bag.use_item(item_key, 1)
				water = clampf(water + 40.0, 0.0, 100.0)
				huger = clampf(huger + randf_range(30.0, 60.0), 0.0, 100.0)
	update_bag_ui()


func equip_gun(scene_path: String, item_name: String) -> void:
	Bag.use_item(item_name, 1)
	var gun = load(scene_path).instantiate()
	hand_for_gun_only.add_child(gun)
	gun.position = Vector3.ZERO; gun.rotation = Vector3.ZERO
	if gun.has_method("pp"): gun.pp()
	current_gun = gun
	_on_bag_pressed()


func _on_bag_pressed() -> void:
	if is_driving: return
	var is_open = not $HUD/Bag_pack.visible
	$HUD/Bag_pack.visible = is_open
	$HUD/VirtualJoystick.visible = not is_open
	$HUD/Hand_button.visible = not is_open
	$HUD/TouchScreenButton.visible = not is_open
	$HUD/cross.visible = not is_open and (carried_item == null)
	$HUD/aim.visible = not is_open
	$HUD/HP.visible = not is_open
	$HUD/huger.visible = not is_open
	$HUD/water.visible = not is_open
	if V_enter_button: V_enter_button.visible = (not is_open) and is_instance_valid(nearby_vehicle)
	$Label.visible = true
	if is_open: update_bag_ui()


func _on_aim_pressed() -> void:
	if is_driving or carried_item != null or not is_instance_valid(current_gun):
		is_aiming = false; return
	var tow = create_tween()
	is_aiming = not is_aiming
	if not is_aiming:
		tow.tween_property(hand_for_gun_only, "position", Vector3(0.125, -0.115, -0.371), 0.3)
		if current_gun.is_in_group("l96"):
			camera.fov = 75; current_gun.show()
			if current_gun.get("sc"): current_gun.sc.hide()
			$HUD/cross.show()
	else:
		tow.tween_property(hand_for_gun_only, "position", Vector3(0, -0.08, -0.196), 0.3)
		if current_gun.is_in_group("l96"):
			current_gun.hide()
			if current_gun.get("sc"): current_gun.sc.show()
			camera.fov = 20; $HUD/cross.hide()


func DMG(d: int) -> void:
	HP -= d
	if HP <= 1: queue_free()


func SDMG(SD: int) -> void:
	HP -= SD
	if HP <= 1: queue_free()


func _on_timer_timeout() -> void:
	huger = clampf(huger - randf_range(1.0, 5.0), 0.0, 100.0)
	water = clampf(water - randf_range(1.0, 4.0), 0.0, 100.0)
