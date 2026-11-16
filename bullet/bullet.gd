extends Node3D

@onready var ray_cast = $RayCast3D
@onready var cpu_particle = $CPUParticles3D

var speed: float = 153.0
var has_hit: bool = false # Check karne ke liye ki goli takra chuki hai ya nahi

var l96: bool = false
var is_usp: bool = false
var hb_gun: bool = false
func _ready() -> void:
	# Goli nikalte hi agar particles on hain, toh usko rokne ke liye
	# (Par acha hoga ki Inspector mein jaakar CPUParticles3D ka 'Emitting' band (false) kar dein)
	cpu_particle.emitting = false
	# 5 second baad goli automatically delete ho jayegi agar kisi cheez se na takraye
	# Isko _ready mein dalna chahiye, _process mein nahi
	get_tree().create_timer(5.0).timeout.connect(queue_free)

func _process(delta: float) -> void:
	# Agar goli takra gayi hai, toh aage ki movement aur raycast rok do
	if has_hit:
		return 

	var frame_movement = Vector3(0, 0, speed * delta)
	
	# Z axis mein aage badhne ke liye humesha -speed leni chahiye
	# (Godot mein Forward = -Z hota hai, isliye frame_movement.z ko negative kiya gaya hai)
	ray_cast.target_position = Vector3(0, 0, speed * delta) 
	ray_cast.force_raycast_update()
	
	if ray_cast.is_colliding():
		has_hit = true # Takrav confirm hua, ab process aage move nahi karega
		
		var collider = ray_cast.get_collider()
		var collision_point = ray_cast.get_collision_point()
		
		# Bullet ki position wahi set kar do jahan wo takrayi hai (taaki particle sahi jagah nikle)
		global_position = collision_point 
		
		# ==========================================
		#             TAKE DAMAGE ARE
		# ==========================================
		#             TAKE DAMAGE AREA
		# ==========================================
		if collider != null:
			if l96 and collider.has_method("DMG"):
				collider.DMG(200)
			if is_usp and collider.has_method("DMG"):
				collider.DMG(randf_range(6,20))
			if hb_gun and collider.has_method("DMG"):
				collider.DMG(randf_range(25,30))
		# ==========================================

			
			
		# ==========================================
		
		# Particle ko on karo
		cpu_particle.emitting = true
		
		# Goli ke mesh/visual ko chupa do taaki takrane ke baad goli na dikhe, sirf particle dikhe
		# (Agar bullet mein koi MeshInstance3D hai, toh uska reference dekar usko hide karein)
		# $MeshInstance3D.hide() 
		
		# 0.5 second baad (jab particle animation khatam ho jaye) puri goli delete kar do
		await get_tree().create_timer(0.5).timeout
		queue_free()
	else:
		# Agar collision nahi hua, toh bullet ko -Z (aage) move karo
		position += transform.basis * Vector3(0, 0, speed * delta)
