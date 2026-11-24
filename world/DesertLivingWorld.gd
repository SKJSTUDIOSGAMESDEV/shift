extends Node3D
class_name DesertLivingWorld

# ==========================================
# ALL-IN-ONE PROCEDURAL WILDLIFE, TORNADOES, NIGHT GHOSTS & AUDIO
# ==========================================

enum CreatureKind {
	SNAKE,        # Saanp: S-wave slither + Venom Bite
	SCORPION,     # Bichhu: 6-leg scuttle + tail sting + Venom Bite
	LION,         # Sher: Stalk & Pounce + Roar + Heavy Melee
	WOLF,         # Bhediya: Fast Pack Chase + Howl + Bite
	DESERT_BIRD,  # Registani Baaz/Bird: Wing-flap + Circular Soaring
	GHOST_MONSTER # Raat ka Bhoot/Monster: Floating + Wail + Chill/Damage (Night Only!)
}

class ProceduralCreature extends CharacterBody3D:
	var kind: CreatureKind = CreatureKind.SNAKE
	var hp: int = 80
	var move_speed: float = 3.2
	var aggro_range: float = 18.0
	var attack_range: float = 1.8
	var attack_cd: float = 0.0
	var anim_t: float = 0.0
	var home_pos: Vector3 = Vector3.ZERO
	var wander_target: Vector3 = Vector3.ZERO

	var body_root: Node3D = null
	var parts: Array[Node3D] = []
	var wing_l: Node3D = null
	var wing_r: Node3D = null
	var tail_pivot: Node3D = null
	var jaw_pivot: Node3D = null
	var sfx_player: AudioStreamPlayer3D = null

	func setup(p_kind: CreatureKind, spawn_p: Vector3, sfx_bank: Dictionary) -> void:
		kind = p_kind
		home_pos = spawn_p
		wander_target = spawn_p
		global_position = spawn_p
		add_to_group("creature")
		add_to_group("enemy")

		sfx_player = AudioStreamPlayer3D.new()
		sfx_player.max_distance = 36.0
		sfx_player.unit_size = 6.0
		add_child(sfx_player)

		body_root = Node3D.new()
		add_child(body_root)

		var col := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = 0.45
		col.shape = sph
		col.position.y = 0.45
		add_child(col)

		_build_mesh(sfx_bank)

	func _mat(c: Color, rough: float = 0.75, emit: Color = Color.BLACK, emit_p: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c.r, c.g, c.b, alpha)
		m.roughness = rough
		if alpha < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if emit_p > 0.0:
			m.emission_enabled = true
			m.emission = emit
			m.emission_energy_multiplier = emit_p
		return m

	func _box(sz: Vector3) -> BoxMesh:
		var b := BoxMesh.new(); b.size = sz; return b

	func _sph(r: float, h: float) -> SphereMesh:
		var s := SphereMesh.new(); s.radius = r; s.height = h; return s

	func _add_part(parent: Node3D, m: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = m; mi.material_override = mat; mi.position = pos; mi.rotation_degrees = rot
		parent.add_child(mi)
		return mi

	func _build_mesh(sfx_bank: Dictionary) -> void:
		match kind:
			CreatureKind.SNAKE:
				add_to_group("snake")
				hp = 45; move_speed = 3.8; aggro_range = 14.0; attack_range = 1.6
				var m_snk := _mat(Color(0.32, 0.44, 0.18), 0.55)
				var m_stripe := _mat(Color(0.14, 0.16, 0.10), 0.6)
				for i in range(7):
					var seg := Node3D.new()
					seg.position = Vector3(0.0, 0.08, float(i) * 0.22)
					body_root.add_child(seg)
					var rad := lerpf(0.08, 0.025, float(i) / 6.0)
					_add_part(seg, _sph(rad, rad * 2.2), m_snk if i % 2 == 0 else m_stripe, Vector3.ZERO)
					parts.append(seg)
				if sfx_bank.has("hiss"): sfx_player.stream = sfx_bank["hiss"]

			CreatureKind.SCORPION:
				add_to_group("scorpion")
				hp = 55; move_speed = 3.4; aggro_range = 14.0; attack_range = 1.6
				var m_sc := _mat(Color(0.18, 0.12, 0.08), 0.42)
				var m_stinger := _mat(Color(0.85, 0.22, 0.15), 0.3, Color(0.9, 0.2, 0.1), 1.8)
				_add_part(body_root, _box(Vector3(0.24, 0.10, 0.36)), m_sc, Vector3(0, 0.14, 0))
				# Claws
				_add_part(body_root, _box(Vector3(0.08, 0.06, 0.22)), m_sc, Vector3(-0.18, 0.14, -0.24), Vector3(0, 22, 0))
				_add_part(body_root, _box(Vector3(0.08, 0.06, 0.22)), m_sc, Vector3(0.18, 0.14, -0.24), Vector3(0, -22, 0))
				# Legs
				for lx in [-0.18, 0.18]:
					for lz in [-0.10, 0.0, 0.10]:
						var leg := _add_part(body_root, _box(Vector3(0.16, 0.03, 0.03)), m_sc, Vector3(lx, 0.10, lz))
						parts.append(leg)
				# Curved Stinger Tail
				tail_pivot = Node3D.new(); tail_pivot.position = Vector3(0, 0.18, 0.16); body_root.add_child(tail_pivot)
				_add_part(tail_pivot, _box(Vector3(0.06, 0.24, 0.06)), m_sc, Vector3(0, 0.12, 0.04), Vector3(-25, 0, 0))
				_add_part(tail_pivot, _sph(0.04, 0.09), m_stinger, Vector3(0, 0.24, -0.04))
				if sfx_bank.has("hiss"): sfx_player.stream = sfx_bank["hiss"]

			CreatureKind.LION:
				hp = 220; move_speed = 6.2; aggro_range = 26.0; attack_range = 2.3
				var m_fur := _mat(Color(0.82, 0.62, 0.32), 0.85)
				var m_mane := _mat(Color(0.36, 0.20, 0.08), 0.92)
				_add_part(body_root, _box(Vector3(0.56, 0.54, 1.15)), m_fur, Vector3(0, 0.68, 0))
				_add_part(body_root, _sph(0.36, 0.68), m_mane, Vector3(0, 0.82, -0.52))
				jaw_pivot = Node3D.new(); jaw_pivot.position = Vector3(0, 0.82, -0.74); body_root.add_child(jaw_pivot)
				_add_part(jaw_pivot, _box(Vector3(0.28, 0.24, 0.30)), m_fur, Vector3.ZERO)
				for lx in [-0.20, 0.20]:
					for lz in [-0.38, 0.38]:
						var leg := _add_part(body_root, _box(Vector3(0.14, 0.48, 0.14)), m_fur, Vector3(lx, 0.24, lz))
						parts.append(leg)
				if sfx_bank.has("roar"): sfx_player.stream = sfx_bank["roar"]

			CreatureKind.WOLF:
				hp = 120; move_speed = 6.8; aggro_range = 24.0; attack_range = 2.0
				var m_wolf := _mat(Color(0.42, 0.44, 0.48), 0.85)
				_add_part(body_root, _box(Vector3(0.38, 0.38, 0.88)), m_wolf, Vector3(0, 0.52, 0))
				_add_part(body_root, _box(Vector3(0.24, 0.24, 0.32)), m_wolf, Vector3(0, 0.68, -0.48))
				for lx in [-0.14, 0.14]:
					for lz in [-0.30, 0.30]:
						var leg := _add_part(body_root, _box(Vector3(0.10, 0.40, 0.10)), m_wolf, Vector3(lx, 0.20, lz))
						parts.append(leg)
				if sfx_bank.has("howl"): sfx_player.stream = sfx_bank["howl"]

			CreatureKind.DESERT_BIRD:
				hp = 35; move_speed = 7.5; aggro_range = 0.0
				var m_b := _mat(Color(0.32, 0.22, 0.14), 0.75)
				_add_part(body_root, _box(Vector3(0.22, 0.18, 0.45)), m_b, Vector3.ZERO)
				wing_l = Node3D.new(); wing_l.position = Vector3(-0.11, 0.04, 0); body_root.add_child(wing_l)
				_add_part(wing_l, _box(Vector3(0.65, 0.03, 0.24)), m_b, Vector3(-0.32, 0, 0))
				wing_r = Node3D.new(); wing_r.position = Vector3(0.11, 0.04, 0); body_root.add_child(wing_r)
				_add_part(wing_r, _box(Vector3(0.65, 0.03, 0.24)), m_b, Vector3(0.32, 0, 0))
				if sfx_bank.has("bird"): sfx_player.stream = sfx_bank["bird"]

			CreatureKind.GHOST_MONSTER:
				add_to_group("ghost")
				hp = 180; move_speed = 4.6; aggro_range = 34.0; attack_range = 2.1
				var m_gh := _mat(Color(0.15, 0.85, 0.95), 0.2, Color(0.10, 0.75, 0.95), 2.4, 0.62)
				var m_eye := _mat(Color(1.0, 0.12, 0.12), 0.1, Color(1.0, 0.1, 0.1), 5.0)
				_add_part(body_root, _sph(0.45, 1.45), m_gh, Vector3(0, 1.15, 0))
				_add_part(body_root, _sph(0.06, 0.12), m_eye, Vector3(-0.14, 1.35, -0.36))
				_add_part(body_root, _sph(0.06, 0.12), m_eye, Vector3(0.14, 1.35, -0.36))
				if sfx_bank.has("ghost"): sfx_player.stream = sfx_bank["ghost"]

	func take_damage(dmg: float) -> void:
		hp -= int(round(dmg))
		if hp <= 0:
			queue_free()

	func _physics_process(delta: float) -> void:
		anim_t += delta
		if attack_cd > 0.0:
			attack_cd -= delta

		# Bird circular soaring animation
		if kind == CreatureKind.DESERT_BIRD:
			var ang := anim_t * 0.85
			global_position = home_pos + Vector3(cos(ang) * 16.0, 11.0 + sin(anim_t * 1.6) * 1.5, sin(ang) * 16.0)
			rotation.y = -ang
			var flap := sin(anim_t * 9.5) * 0.55
			if is_instance_valid(wing_l): wing_l.rotation.z = flap
			if is_instance_valid(wing_r): wing_r.rotation.z = -flap
			if randf() < 0.004 and is_instance_valid(sfx_player) and not sfx_player.playing:
				sfx_player.play()
			return

		var player := get_tree().get_first_node_in_group("P") as Node3D
		var target_pos := wander_target
		var chasing := false

		if is_instance_valid(player) and player.visible:
			var d := global_position.distance_to(player.global_position)
			if d <= aggro_range:
				target_pos = player.global_position
				chasing = true
				if randf() < 0.008 and is_instance_valid(sfx_player) and not sfx_player.playing:
					sfx_player.play()

				if d <= attack_range and attack_cd <= 0.0:
					attack_cd = 1.6
					if kind == CreatureKind.SNAKE and player.has_method("apply_venom_bite"):
						player.call("apply_venom_bite", "Desert Snake", 28.0, 18)
					elif kind == CreatureKind.SCORPION and player.has_method("apply_venom_bite"):
						player.call("apply_venom_bite", "Scorpion", 32.0, 20)
					elif kind == CreatureKind.LION and player.has_method("take_damage"):
						player.call("take_damage", 42.0, "Desert Lion Attack")
					elif kind == CreatureKind.WOLF and player.has_method("take_damage"):
						player.call("take_damage", 26.0, "Wild Wolf Bite")
					elif kind == CreatureKind.GHOST_MONSTER and player.has_method("take_damage"):
						player.call("take_damage", 35.0, "Night Ghost Curse")

		if not chasing and global_position.distance_to(wander_target) < 1.8:
			wander_target = home_pos + Vector3(randf_range(-12.0, 12.0), 0.0, randf_range(-12.0, 12.0))

		var dir := (target_pos - global_position)
		dir.y = 0.0
		if dir.length_squared() > 0.05:
			dir = dir.normalized()
			var spd := move_speed if chasing else (move_speed * 0.45)
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
			look_at(global_position + dir, Vector3.UP)

		if kind != CreatureKind.GHOST_MONSTER:
			if not is_on_floor():
				velocity.y -= 18.0 * delta
		else:
			body_root.position.y = sin(anim_t * 3.2) * 0.25

		move_and_slide()
		_animate_limbs()

	func _animate_limbs() -> void:
		var spd := Vector2(velocity.x, velocity.z).length()
		if kind == CreatureKind.SNAKE:
			for i in range(parts.size()):
				parts[i].position.x = sin(anim_t * 10.0 - float(i) * 0.9) * 0.12
		elif kind == CreatureKind.SCORPION:
			for i in range(parts.size()):
				parts[i].rotation.y = sin(anim_t * 16.0 + float(i)) * 0.35 * clampf(spd, 0.0, 1.0)
			if is_instance_valid(tail_pivot):
				tail_pivot.rotation.x = sin(anim_t * 4.5) * 0.25
		elif kind == CreatureKind.LION or kind == CreatureKind.WOLF:
			for i in range(parts.size()):
				var phase := 1.0 if (i == 0 or i == 3) else -1.0
				parts[i].rotation.x = sin(anim_t * 12.0) * 0.48 * phase * clampf(spd * 0.25, 0.0, 1.0)


# ==========================================
# DUST DEVIL / LITTLE SAND TORNADO (WIND SWIRL + SAND PARTICLES + PUSH)
# ==========================================
class SandTornado extends Node3D:
	var drift_dir: Vector3 = Vector3(1, 0, 0.5)
	var life_t: float = 0.0
	var swirl_meshes: Array[MeshInstance3D] = []
	var wind_sfx: AudioStreamPlayer3D = null

	func setup(pos: Vector3, wind_stream: AudioStream) -> void:
		global_position = pos
		drift_dir = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()

		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.84, 0.68, 0.44, 0.34)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.95

		# Funnel rings + Flying Sand Cubes
		for i in range(7):
			var mi := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			var r := lerpf(0.45, 2.6, float(i) / 6.0)
			cyl.top_radius = r * 1.15
			cyl.bottom_radius = r * 0.85
			cyl.height = 1.1
			cyl.radial_segments = 12
			mi.mesh = cyl
			mi.material_override = mat
			mi.position.y = 0.5 + float(i) * 1.05
			add_child(mi)
			swirl_meshes.append(mi)

		for j in range(18):
			var speck := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.16, 0.12, 0.16)
			speck.mesh = bm; speck.material_override = mat
			var ang := float(j) * 0.7
			var rad := randf_range(0.6, 2.8)
			speck.position = Vector3(cos(ang) * rad, randf_range(0.3, 6.5), sin(ang) * rad)
			add_child(speck)
			swirl_meshes.append(speck)

		wind_sfx = AudioStreamPlayer3D.new()
		wind_sfx.max_distance = 45.0
		wind_sfx.stream = wind_stream
		add_child(wind_sfx)
		wind_sfx.play()

	func _process(delta: float) -> void:
		life_t += delta
		global_position += drift_dir * 2.8 * delta
		global_position.y = WorldRoadMath.get_terrain_height(global_position.x, global_position.z)

		for i in range(swirl_meshes.size()):
			swirl_meshes[i].rotate_y(delta * (6.5 + float(i % 4)))
			if i >= 7:
				swirl_meshes[i].position.y = fmod(swirl_meshes[i].position.y + delta * 3.2, 7.0)

		# Player ya loose items ko hawa se thoda dhakka aur sand effect
		var p := get_tree().get_first_node_in_group("P") as CharacterBody3D
		if is_instance_valid(p):
			var d := global_position.distance_to(p.global_position)
			if d < 4.5:
				var push := (p.global_position - global_position).normalized()
				p.velocity += Vector3(push.x, 0.25, push.z) * 14.0 * delta

		if life_t > 45.0:
			queue_free()


# ==========================================
# WORLD CONTROLLER & PROCEDURAL AUDIO BANK
# ==========================================
var _sfx_bank: Dictionary = {}

func _ready() -> void:
	_build_wildlife_sfx()


func _make_wav(samples: PackedFloat32Array, rate: int = 22050) -> AudioStreamWAV:
	var buf := PackedByteArray(); buf.resize(samples.size() * 2)
	for i in range(samples.size()):
		buf.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = rate; w.data = buf
	return w


func _build_wildlife_sfx() -> void:
	var rate := 22050
	var rng := RandomNumberGenerator.new()

	# 1. Hiss (Snake/Scorpion)
	var s1 := PackedFloat32Array(); s1.resize(int(0.55 * rate))
	for i in range(s1.size()):
		var t := float(i) / float(rate)
		s1[i] = rng.randf_range(-0.6, 0.6) * sin((t / 0.55) * PI)
	_sfx_bank["hiss"] = _make_wav(s1, rate)

	# 2. Lion Roar
	var s2 := PackedFloat32Array(); s2.resize(int(1.1 * rate))
	for i in range(s2.size()):
		var t := float(i) / float(rate)
		var f := lerpf(130.0, 68.0, t / 1.1)
		s2[i] = (sin(TAU * f * t) * 0.65 + rng.randf_range(-0.35, 0.35)) * sin((t / 1.1) * PI)
	_sfx_bank["roar"] = _make_wav(s2, rate)

	# 3. Wolf Howl
	var s3 := PackedFloat32Array(); s3.resize(int(1.3 * rate))
	for i in range(s3.size()):
		var t := float(i) / float(rate)
		var f := lerpf(280.0, 440.0, sin((t / 1.3) * PI))
		s3[i] = sin(TAU * f * t) * 0.5 * sin((t / 1.3) * PI)
	_sfx_bank["howl"] = _make_wav(s3, rate)

	# 4. Desert Bird Chirp
	var s4 := PackedFloat32Array(); s4.resize(int(0.35 * rate))
	for i in range(s4.size()):
		var t := float(i) / float(rate)
		var f := lerpf(1600.0, 2400.0, fmod(t * 8.0, 1.0))
		s4[i] = sin(TAU * f * t) * 0.35 * exp(-t * 6.0)
	_sfx_bank["bird"] = _make_wav(s4, rate)

	# 5. Night Ghost Wail
	var s5 := PackedFloat32Array(); s5.resize(int(1.6 * rate))
	for i in range(s5.size()):
		var t := float(i) / float(rate)
		var f := 340.0 + sin(t * 9.0) * 65.0
		s5[i] = (sin(TAU * f * t) * 0.45 + sin(TAU * (f * 1.48) * t) * 0.25) * sin((t / 1.6) * PI)
	_sfx_bank["ghost"] = _make_wav(s5, rate)

	# 6. Wind / Tornado Swirl Loop
	var s6 := PackedFloat32Array(); s6.resize(int(3.0 * rate))
	var prev := 0.0
	for i in range(s6.size()):
		var t := float(i) / float(rate)
		prev = lerpf(prev, rng.randf_range(-0.7, 0.7), 0.12)
		s6[i] = prev * (0.5 + 0.3 * sin(TAU * 0.7 * t))
	var w_wind := _make_wav(s6, rate)
	w_wind.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_sfx_bank["wind"] = w_wind


func populate_chunk_living_entities(holder: Node3D, coord: Vector2i, center_x: float, center_z: float, half: float, is_night: bool) -> void:
	for ch in holder.get_children():
		ch.queue_free()

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(coord.x, coord.y, 9091))

	# 1. Spawn Coconut & Wild Fruit (SimpleItem)
	var fruit_count := rng.randi_range(1, 3)
	for f in range(fruit_count):
		var wx := center_x + rng.randf_range(-half * 0.85, half * 0.85)
		var wz := center_z + rng.randf_range(-half * 0.85, half * 0.85)
		var wy := WorldRoadMath.get_terrain_height(wx, wz)
		var item := SimpleItem.new()
		item.item_type = SimpleItem.ItemType.COCONUT if rng.randf() < 0.5 else SimpleItem.ItemType.WILD_FRUIT
		holder.add_child(item)
		item.global_position = Vector3(wx, wy + 0.35, wz)

	# 2. Spawn Wildlife (Snake, Scorpion, Lion, Wolf, Desert Bird)
	if rng.randf() < 0.65:
		var wx2 := center_x + rng.randf_range(-half * 0.7, half * 0.7)
		var wz2 := center_z + rng.randf_range(-half * 0.7, half * 0.7)
		var wy2 := WorldRoadMath.get_terrain_height(wx2, wz2)
		var c := ProceduralCreature.new()
		var roll := rng.randf()
		var k := CreatureKind.SNAKE
		if roll < 0.28: k = CreatureKind.SNAKE
		elif roll < 0.54: k = CreatureKind.SCORPION
		elif roll < 0.72: k = CreatureKind.WOLF
		elif roll < 0.86: k = CreatureKind.LION
		else: k = CreatureKind.DESERT_BIRD
		holder.add_child(c)
		c.setup(k, Vector3(wx2, wy2 + 0.2, wz2), _sfx_bank)

	# 3. Spawn Little Sand Tornado (Dust Devil)
	if rng.randf() < 0.28:
		var tx := center_x + rng.randf_range(-half * 0.6, half * 0.6)
		var tz := center_z + rng.randf_range(-half * 0.6, half * 0.6)
		var ty := WorldRoadMath.get_terrain_height(tx, tz)
		var torn := SandTornado.new()
		holder.add_child(torn)
		torn.setup(Vector3(tx, ty, tz), _sfx_bank.get("wind"))

	# 4. Night Ghost / Monster (Sirf Raat Ko Spawn Hoga!)
	if is_night and rng.randf() < 0.55:
		var gx := center_x + rng.randf_range(-half * 0.7, half * 0.7)
		var gz := center_z + rng.randf_range(-half * 0.7, half * 0.7)
		var gy := WorldRoadMath.get_terrain_height(gx, gz)
		var ghost := ProceduralCreature.new()
		holder.add_child(ghost)
		ghost.setup(CreatureKind.GHOST_MONSTER, Vector3(gx, gy + 0.5, gz), _sfx_bank)
