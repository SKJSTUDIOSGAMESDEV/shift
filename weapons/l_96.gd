extends RigidBody3D

const BULLET_SCENE = preload("res://bullet/bullet.scn")
@onready var sc = $TextureRect
# ==========================================
# AMMO SETTINGS
# ==========================================
var max_ammo = 5        # Gun ki magazine ka size
var current_ammo = 5    # Gun ke andar abhi kitni goliyaan hain
var is_reloading: bool = false # Check karne ke liye ki reload chal raha hai ya nahi

# ==========================================
# FIRE RATE SETTINGS
# ==========================================
var fire_rate: float = 1.5 
var can_shoot: bool = true   

func _ready() -> void:
	$Label.hide()
	
func pp():
	freeze = true
	$CollisionShape3D.set_deferred("disabled", true)
	$Label.show()
	
func dp():
	Bag.add_item("l96", 1)
	$Label.hide()
	queue_free()

func shoot():
	if is_reloading:
		return

	if can_shoot and current_ammo > 0:
		if BULLET_SCENE != null:
			current_ammo -= 1
			can_shoot = false
			
			var bullet_p = BULLET_SCENE.instantiate()
			get_tree().current_scene.add_child(bullet_p)
			bullet_p.global_transform = $RayCast3D.global_transform
			bullet_p.l96 = true
			$AnimationPlayer.play("fire")
			$CPUParticles3D2.emitting = true
			$CPUParticles3D.emitting = true
			$CPUParticles3D2.rotation.z = randf_range(0, 360)
			
			await $AnimationPlayer.animation_finished
			can_shoot = true
			
	elif current_ammo <= 0:
		reload()

# ==========================================
# RELOAD LOGIC (BAG KE SATH LINKED)
# ==========================================
func reload():
	if current_ammo == max_ammo or is_reloading:
		return
		
	# Bag script mein 'Items' dictionary se check karo ki "hb_ammo" kitna hai
	var reserve_ammo = 0
	if Bag.Items.has("l96_ammo") and Bag.Items["l96_ammo"]["has_i"] == true:
		reserve_ammo = Bag.Items["l96_ammo"]["much"]
	
	if reserve_ammo > 0:
		print("Reloading...")
		is_reloading = true
		can_shoot = false
		
		# Yahan reload animation/sound daal sakte hain
		$AnimationPlayer.stop()
		$AnimationPlayer.play("reload")
		
		await $AnimationPlayer.animation_finished
		
		var ammo_needed = max_ammo - current_ammo
		
		if reserve_ammo < ammo_needed:
			current_ammo += reserve_ammo
			Bag.use_item("l96_ammo", reserve_ammo) # Bag se ammo kam karo
		else:
			current_ammo = max_ammo
			Bag.use_item("l96_ammo", ammo_needed) # Bag se ammo kam karo
			
		print("Reload Complete!")
		is_reloading = false
		can_shoot = true
	else:
		print("Out of Ammo! Bag mein goliyaan nahi hain.")

func _process(delta: float) -> void:
	# Bag se real-time ammo count nikal kar label mein dikhao
	var reserve_ammo = 0
	if Bag.Items.has("l96_ammo") and Bag.Items["l96_ammo"]["has_i"] == true:
		reserve_ammo = Bag.Items["l96_ammo"]["much"]
		
	$Label.text = str(current_ammo, " / ", reserve_ammo)
	

func SP():
	pass
