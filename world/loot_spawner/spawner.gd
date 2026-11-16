extends Node3D
class_name POILootSpawner

@export_group("Loot Pools")
@export var car_part_scenes: Array[PackedScene] = []          # Tyres, Doors, Engine, Battery, Bumper
@export var fuel_and_survival_scenes: Array[PackedScene] = [] # Fuel can, Food, Medkit, Gun/Ammo

@export_group("Spawn Balance (Mobile Budget)")
@export_range(0.0, 1.0) var spawn_chance_per_slot: float = 0.65
@export_range(0.0, 1.0) var car_part_weight: float = 0.45     # 45% car parts, 55% fuel/survival
@export var max_items_per_poi: int = 6                        # Low-end mobile par extra RigidBodies se bachayega
@export var random_yaw: bool = true
@export var deterministic_by_location: bool = true            # Same POI par wapas aane par same loot pattern

func _ready() -> void:
	call_deferred("_spawn_loot")

func _spawn_loot() -> void:
	var slots: Array[Marker3D] = []
	for child in get_children():
		if child is Marker3D:
			slots.append(child as Marker3D)

	if slots.is_empty():
		return

	var rng := RandomNumberGenerator.new()
	if deterministic_by_location:
		var gx: int = roundi(global_position.x / 10.0)
		var gz: int = roundi(global_position.z / 10.0)
		var seed_base: int = WorldRoadMath.world_seed if Engine.has_singleton("WorldRoadMath") else 104729
		if get_node_or_null("/root/WorldRoadMath") != null:
			seed_base = WorldRoadMath.world_seed
		rng.seed = absi((gx * 73856093) ^ (gz * 19349663) ^ (seed_base * 83492791))
	else:
		rng.randomize()

	# Slots shuffle karo taaki max_items_per_poi limit par random jagah loot aaye
	for i in range(slots.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Marker3D = slots[i]
		slots[i] = slots[j]
		slots[j] = tmp

	var spawned: int = 0
	for slot in slots:
		if spawned >= max_items_per_poi:
			break
		if rng.randf() > spawn_chance_per_slot:
			continue

		var scene: PackedScene = _pick_loot_scene(rng)
		if scene == null:
			continue

		var item: Node3D = scene.instantiate() as Node3D
		if item == null:
			continue

		add_child(item)
		item.global_position = slot.global_position
		if random_yaw:
			item.rotation.y = rng.randf_range(0.0, TAU)
		else:
			item.global_rotation = slot.global_rotation

		# Zero-physics-lag sleep setup (aapke mount_slot & cargo_zone rules ke hisaab se)
		if item is RigidBody3D:
			var rb: RigidBody3D = item as RigidBody3D
			rb.freeze = false
			rb.can_sleep = true
			rb.sleeping = true

		spawned += 1

func _pick_loot_scene(rng: RandomNumberGenerator) -> PackedScene:
	var has_parts: bool = not car_part_scenes.is_empty()
	var has_survival: bool = not fuel_and_survival_scenes.is_empty()

	if has_parts and has_survival:
		if rng.randf() < car_part_weight:
			return car_part_scenes[rng.randi_range(0, car_part_scenes.size() - 1)]
		return fuel_and_survival_scenes[rng.randi_range(0, fuel_and_survival_scenes.size() - 1)]
	elif has_parts:
		return car_part_scenes[rng.randi_range(0, car_part_scenes.size() - 1)]
	elif has_survival:
		return fuel_and_survival_scenes[rng.randi_range(0, fuel_and_survival_scenes.size() - 1)]
	return null
