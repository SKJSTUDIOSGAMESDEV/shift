extends CharacterBody3D

# ==========================================
# SETTINGS (Inspector se adjust kar sakte ho)
# ==========================================
@export var walk_speed: float = 1.2
@export var run_speed: float = 4.0
@export var rotation_speed: float = 7.0
@export var max_hp: int = 1000
@export var min_attack_damage: int = 50
@export var max_attack_damage: int = 100
@export var attack_range: float = 2.0
@export var lose_target_range: float = 25.0
@export var wander_radius: float = 8.0
@export var attack_cooldown: float = 1.4
@export var attack_hit_delay: float = 0.45

# Hit Reaction & Ragdoll Knockback Settings
@export var hit_stagger_force: float = 5.5      # Zinda hone par halka jhatka
@export var death_knockback_force: float = 40.0 # Marne par kitna door fekega

# ==========================================
# NODES
# ==========================================
@onready var zombie_mesh: Node3D = $"Zombie Idle"
@onready var physical_bone_simulator_3d: PhysicalBoneSimulator3D = $"Zombie Idle/Skeleton3D/PhysicalBoneSimulator3D"
@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@onready var target_ray: RayCast3D = $RayCast3D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var damage_label: Label3D = $Label3D

# ==========================================
# STATES & VARIABLES
# ==========================================
enum State { IDLE, WANDER, CHASE, DEAD }
var current_state: State = State.IDLE

var hp: int = 1000
var target_player: Node3D = null
var spawn_pos: Vector3

# Squared distances (mobile friendly - no sqrt)
var attack_range_sq: float
var lose_target_range_sq: float

# Lightweight Float Timers
var state_timer: float = 0.0
var nav_update_timer: float = 0.0
var vision_timer: float = 0.0
var attack_timer: float = 0.0
var hit_delay_timer: float = -1.0

# Animation Blend Cache
var walk_blend: float = 0.0
var run_blend: float = 0.0
var idle2_blend: float = 0.0
var target_idle2: float = 0.0
var use_first_attack: bool = true

# Damage Indicator, Hit Reaction & Ragdoll Cache
const DMG_COLORS: Array[Color] = [Color.RED, Color.YELLOW, Color.GREEN]
var dmg_tween: Tween
var hit_tween: Tween
var label_start_pos: Vector3
var mesh_base_rot: Vector3
var mesh_base_scale: Vector3
var ragdoll_bones: Array[PhysicalBone3D] = []

func _ready() -> void:
	hp = max_hp
	spawn_pos = global_position
	attack_range_sq = attack_range * attack_range
	lose_target_range_sq = lose_target_range * lose_target_range
	
	# Mesh ki original rotation/scale save karo taaki hit reaction ke baad wapas sahi ho
	if zombie_mesh:
		mesh_base_rot = zombie_mesh.rotation
		mesh_base_scale = zombie_mesh.scale
	
	# Damage Label setup (hamesha camera ki taraf dekhega)
	if damage_label:
		label_start_pos = damage_label.position
		damage_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		damage_label.hide()
	
	# Audio loop fix (bina await bug ke)
	if audio_player:
		audio_player.finished.connect(_on_audio_finished)
	
	# Ragdoll band rakho aur sabhi PhysicalBone3D ko ek baar cache kar lo
	if physical_bone_simulator_3d:
		physical_bone_simulator_3d.active = false
		for child in physical_bone_simulator_3d.get_children():
			if child is PhysicalBone3D:
				ragdoll_bones.append(child)
	
	target_ray.enabled = false
	target_player = get_tree().get_first_node_in_group("P")
	
	animation_tree.active = true
	animation_tree.set("parameters/walk/blend_amount", 0.0)
	animation_tree.set("parameters/run/blend_amount", 0.0)
	animation_tree.set("parameters/Idle2/blend_amount", 0.0)
	
	_enter_idle()

func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return
	
	# 1. Gravity
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	else:
		velocity.y = 0.0
	
	# 2. Attack Cooldown & Delayed Hit Check
	if attack_timer > 0.0:
		attack_timer -= delta
	
	if hit_delay_timer > 0.0:
		hit_delay_timer -= delta
		if hit_delay_timer <= 0.0:
			_apply_attack_damage()
	
	# 3. State Machine
	match current_state:
		State.IDLE:
			_process_idle(delta)
		State.WANDER:
			_process_wander(delta)
		State.CHASE:
			_process_chase(delta)
	
	# 4. Smooth Animation Update
	_update_animations(delta)
	
	move_and_slide()

# ==========================================
# STATE 1: IDLE
# ==========================================
func _enter_idle() -> void:
	current_state = State.IDLE
	state_timer = randf_range(2.0, 4.5)
	velocity.x = 0.0
	velocity.z = 0.0
	target_idle2 = 0.0 if randf() < 0.5 else 1.0

func _process_idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, walk_speed)
	velocity.z = move_toward(velocity.z, 0.0, walk_speed)
	
	_check_vision(delta)
	
	state_timer -= delta
	if state_timer <= 0.0:
		_enter_wander()

# ==========================================
# STATE 2: WANDER
# ==========================================
func _enter_wander() -> void:
	current_state = State.WANDER
	state_timer = randf_range(4.0, 8.0)
	
	var random_offset = Vector3(
		randf_range(-wander_radius, wander_radius),
		0.0,
		randf_range(-wander_radius, wander_radius)
	)
	navigation_agent_3d.set_target_position(spawn_pos + random_offset)

func _process_wander(delta: float) -> void:
	_check_vision(delta)
	
	state_timer -= delta
	var next_pos = navigation_agent_3d.get_next_path_position()
	if navigation_agent_3d.is_navigation_finished() or state_timer <= 0.0:
		_enter_idle()
		return
	
	_move_toward_point(next_pos, walk_speed, delta)

# ==========================================
# STATE 3: CHASE & ATTACK
# ==========================================
func _enter_chase(target: Node3D) -> void:
	if current_state == State.DEAD:
		return
	target_player = target
	current_state = State.CHASE
	nav_update_timer = 0.0
	if audio_player and not audio_player.playing:
		audio_player.play()

func _on_audio_finished() -> void:
	if current_state == State.CHASE and audio_player:
		audio_player.play()

func _process_chase(delta: float) -> void:
	if not is_instance_valid(target_player):
		target_player = get_tree().get_first_node_in_group("P")
		_enter_idle()
		if audio_player:
			audio_player.stop()
		return
	
	var dist_sq = global_position.distance_squared_to(target_player.global_position)
	
	if dist_sq > lose_target_range_sq:
		_enter_idle()
		if audio_player:
			audio_player.stop()
		return
	
	if dist_sq <= attack_range_sq:
		velocity.x = move_toward(velocity.x, 0.0, run_speed)
		velocity.z = move_toward(velocity.z, 0.0, run_speed)
		_face_position(target_player.global_position, delta)
		
		if attack_timer <= 0.0:
			_perform_attack()
		return
	
	nav_update_timer -= delta
	if nav_update_timer <= 0.0:
		nav_update_timer = 0.25
		navigation_agent_3d.set_target_position(target_player.global_position)
	
	_move_along_path(run_speed, delta)

# ==========================================
# RAYCAST VISION
# ==========================================
func _check_vision(delta: float) -> void:
	vision_timer -= delta
	if vision_timer > 0.0:
		return
	vision_timer = 0.15
	
	target_ray.force_raycast_update()
	if target_ray.is_colliding():
		var col = target_ray.get_collider()
		if col and col.is_in_group("P"):
			_enter_chase(col)

# ==========================================
# MOVEMENT & ROTATION
# ==========================================
func _move_along_path(move_speed: float, delta: float) -> void:
	var next_pos = navigation_agent_3d.get_next_path_position()
	_move_toward_point(next_pos, move_speed, delta)

func _move_toward_point(next_pos: Vector3, move_speed: float, delta: float) -> void:
	var dir = next_pos - global_position
	dir.y = 0.0
	
	if dir.length_squared() > 0.01:
		dir = dir.normalized()
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		_face_position(next_pos, delta)

func _face_position(pos: Vector3, delta: float) -> void:
	var dir = pos - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		var target_yaw = atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, rotation_speed * delta)

# ==========================================
# MULTIPLE ATTACKS
# ==========================================
func _perform_attack() -> void:
	attack_timer = attack_cooldown
	hit_delay_timer = attack_hit_delay
	
	if randf() < 0.7:
		use_first_attack = not use_first_attack
	else:
		use_first_attack = randf() < 0.5
	
	if use_first_attack:
		animation_tree.set("parameters/attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	else:
		animation_tree.set("parameters/attack2/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _apply_attack_damage() -> void:
	if current_state == State.DEAD or not is_instance_valid(target_player):
		return
	
	var hit_range_sq = (attack_range + 3.0) * (attack_range + 3.0)
	if global_position.distance_squared_to(target_player.global_position) <= hit_range_sq:
		if target_player.has_method("DMG"):
			target_player.DMG(randi_range(min_attack_damage, max_attack_damage))

# ==========================================
# ANIMATION TREE BLENDING
# ==========================================
func _update_animations(delta: float) -> void:
	var horizontal_speed_sq = velocity.x * velocity.x + velocity.z * velocity.z
	var is_moving = horizontal_speed_sq > 0.05
	
	var target_walk = 1.0 if (current_state == State.WANDER and is_moving) else 0.0
	var target_run = 1.0 if (current_state == State.CHASE and is_moving) else 0.0
	var active_idle2 = target_idle2 if (current_state == State.IDLE and not is_moving) else 0.0
	
	var new_walk = move_toward(walk_blend, target_walk, 6.0 * delta)
	if new_walk != walk_blend:
		walk_blend = new_walk
		animation_tree.set("parameters/walk/blend_amount", walk_blend)
	
	var new_run = move_toward(run_blend, target_run, 8.0 * delta)
	if new_run != run_blend:
		run_blend = new_run
		animation_tree.set("parameters/run/blend_amount", run_blend)
	
	var new_idle2 = move_toward(idle2_blend, active_idle2, 6.0 * delta)
	if new_idle2 != idle2_blend:
		idle2_blend = new_idle2
		animation_tree.set("parameters/Idle2/blend_amount", idle2_blend)

# ==========================================
# DAMAGE, INDICATOR, HIT REACTION & KNOCKBACK
# ==========================================
# hit_dir optional hai: bullet se pass karo ya khali chhod do (player se auto calculate ho jayega)
func DMG(amount: int, hit_dir: Vector3 = Vector3.ZERO) -> void:
	_take_damage(amount, hit_dir, 1.0)

func SDMG(amount: int, hit_dir: Vector3 = Vector3.ZERO) -> void:
	# Sniper se marne par 1.8x zyada zor se piche fekega
	_take_damage(amount, hit_dir, 1.8)

func _take_damage(amount: int, hit_dir: Vector3, force_mult: float) -> void:
	if current_state == State.DEAD:
		return
	
	# Agar bullet ne direction nahi bheji, toh player ke opposite direction nikal lo
	var knock_dir = _resolve_hit_direction(hit_dir)
	
	# 1. Floating Damage Number (Red / Yellow / Green)
	_show_damage_indicator(amount)
	
	hp -= amount
	if hp <= 0:
		_die(knock_dir, force_mult)
		return
	
	# 2. Procedural Hit Reaction (jhatka + body tilt, bina animation ke)
	_play_hit_reaction(knock_dir)
	
	# 3. Aggro: Goli lagte hi player par hamla
	if current_state != State.CHASE:
		if not is_instance_valid(target_player):
			target_player = get_tree().get_first_node_in_group("P")
		if is_instance_valid(target_player):
			_enter_chase(target_player)

func _resolve_hit_direction(hit_dir: Vector3) -> Vector3:
	var dir = hit_dir
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		if not is_instance_valid(target_player):
			target_player = get_tree().get_first_node_in_group("P")
		if is_instance_valid(target_player):
			dir = global_position - target_player.global_position
			dir.y = 0.0
		else:
			dir = global_transform.basis.z
	return dir.normalized()

func _show_damage_indicator(amount: int) -> void:
	if not damage_label:
		return
	
	if dmg_tween:
		dmg_tween.kill()
	
	# Har baar start position se thode random side offset par pop hoga
	var start_pos = label_start_pos + Vector3(randf_range(-0.25, 0.25), 0.0, randf_range(-0.25, 0.25))
	damage_label.position = start_pos
	damage_label.text = str(amount)
	
	# Red, Yellow ya Green color (Agar damage-based chahiye toh niche comment dekho)
	var chosen_color: Color = DMG_COLORS.pick_random()
	chosen_color.a = 1.0
	damage_label.modulate = chosen_color
	damage_label.show()
	
	dmg_tween = create_tween()
	dmg_tween.set_parallel(true)
	dmg_tween.tween_property(damage_label, "position:y", start_pos.y + 1.5, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	dmg_tween.tween_property(damage_label, "modulate:a", 0.0, 0.55)
	dmg_tween.set_parallel(false)
	dmg_tween.tween_callback(damage_label.hide)

func _play_hit_reaction(knock_dir: Vector3) -> void:
	# Halka sa peeche/side stagger dhakka
	velocity.x += knock_dir.x * hit_stagger_force
	velocity.z += knock_dir.z * hit_stagger_force
	
	if not zombie_mesh:
		return
	
	if hit_tween:
		hit_tween.kill()
	
	# World direction ko mesh ke local space mein badlo taaki side/back hit sahi taraf jhuke
	var local_dir = zombie_mesh.global_transform.basis.inverse() * knock_dir
	local_dir.y = 0.0
	if local_dir.length_squared() > 0.001:
		local_dir = local_dir.normalized()
	
	var tilt_rad = deg_to_rad(18.0) # Kitna jhukega (18 degree)
	var target_rot = mesh_base_rot + Vector3(local_dir.z * tilt_rad, 0.0, -local_dir.x * tilt_rad)
	var punch_scale = Vector3(mesh_base_scale.x * 1.06, mesh_base_scale.y * 0.94, mesh_base_scale.z * 1.06)
	
	hit_tween = create_tween()
	hit_tween.set_parallel(true)
	hit_tween.tween_property(zombie_mesh, "rotation", target_rot, 0.07)
	hit_tween.tween_property(zombie_mesh, "scale", punch_scale, 0.07)
	hit_tween.set_parallel(false)
	
	hit_tween.set_parallel(true)
	hit_tween.tween_property(zombie_mesh, "rotation", mesh_base_rot, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hit_tween.tween_property(zombie_mesh, "scale", mesh_base_scale, 0.18)

func _die(knock_dir: Vector3, force_mult: float) -> void:
	current_state = State.DEAD
	set_physics_process(false) # Dead monster ab 0% CPU lega
	
	if hit_tween:
		hit_tween.kill()
	if zombie_mesh:
		zombie_mesh.rotation = mesh_base_rot
		zombie_mesh.scale = mesh_base_scale
	if audio_player:
		audio_player.stop()
	
	var col = get_node_or_null("CollisionShape3D")
	if col:
		col.set_deferred("disabled", true)
	
	animation_tree.active = false
	
	# Ragdoll ON + goli ke opposite direction mein zor ka dhakka (impulse)
	if physical_bone_simulator_3d:
		physical_bone_simulator_3d.active = true
		physical_bone_simulator_3d.physical_bones_start_simulation()
		
		# Thoda upar (+0.35 Y) utha kar fekega taaki zameen par ghiste hue na ruke
		var impulse = (knock_dir + Vector3(0.0, 0.35, 0.0)).normalized() * (death_knockback_force * force_mult)
		for bone in ragdoll_bones:
			bone.apply_central_impulse(impulse)
	
	get_tree().create_timer(5.0).timeout.connect(queue_free)
