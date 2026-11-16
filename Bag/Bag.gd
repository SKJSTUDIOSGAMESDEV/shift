extends Node

# Yeh signal UI ko batayega ki bag mein kuch add ya remove hua hai
signal inventory_updated 

var Items = {
	# only weapon and ammo
	"hb_ammo": {"name": "hb Ammo", "icon": preload("res://ICONS/asslot.png"), "much": 0, "has_i": false},
	"l96_ammo": {"name": "l96_ammo", "icon": preload("res://ICONS/l96ammo.png"), "much": 0, "has_i": false},
	"USP_AMMO": {"name": "USP_AMMO", "icon": preload("res://ICONS/asslot.png"), "much": 0, "has_i": false},
	"hb_gun": {"name": "hb_gun", "icon": preload("res://ICONS/hb.png"), "much": 0, "has_i": false},
	"l96": {"name": "l96", "icon": preload("res://ICONS/l96.png"), "much": 0, "has_i": false},
	"USP": {"name": "USP", "icon": preload("res://ICONS/usp.png"), "much": 0, "has_i": false},
	
	# === food and medkit
	
	"medkit": {"name": "Health Kit", "icon": preload("res://ICONS/medkit.png"), "much": 0, "has_i": false},
	"food1": {"name": "", "icon": preload("res://ICONS/food1.png"), "much": 0, "has_i": false},
	"food2": {"name": "", "icon": preload("res://ICONS/food2.png"), "much": 0, "has_i": false},
	"food3": {"name": "", "icon": preload("res://ICONS/food3.png"), "much": 0, "has_i": false},
	"food4": {"name": "", "icon": preload("res://ICONS/food4.png"), "much": 0, "has_i": false},
	"water_bottle": {"name": "", "icon": preload("res://ICONS/water_botle.png"), "much": 0, "has_i": false},
	
}



# Item uthane ke liye
func add_item(item_name: String, amount: int):
	if Items.has(item_name):
		Items[item_name]["much"] += amount
		Items[item_name]["has_i"] = true
		print("✅ Added: ", amount, " ", Items[item_name]["name"], " | Total: ", Items[item_name]["much"])
		
		# UI ko refresh karne ka signal bhejein
		inventory_updated.emit()
	else:
		print("❌ Error: Item dictionary mein nahi hai!")

# Item use/shoot karne ke liye
func use_item(item_name: String, amount: int):
	if Items.has(item_name) and Items[item_name]["has_i"] == true:
		Items[item_name]["much"] -= amount
		
		# Agar item 0 ho gaya toh usko flush (bag se hatana) kar do
		if Items[item_name]["much"] <= 0:
			Items[item_name]["much"] = 0
			Items[item_name]["has_i"] = false
			print("🚨 ", Items[item_name]["name"], " khatam ho gaya!")
		else:
			print("🔫 Used: ", amount, " ", Items[item_name]["name"], " | Remaining: ", Items[item_name]["much"])
			
		# UI ko refresh karne ka signal bhejein
		inventory_updated.emit()


var items_details = {
	"USP": {"name": "USP 45", "fire_rate": 0.5, "clip": 12, "damage": 12},
	"l96": {"name": "L96 Sniper", "fire_rate": 1.5, "clip": 5, "damage": 200},
	"hb_gun": {"name": "HB Gun", "fire_rate": 0.15, "clip": 30, "damage": 25},
	"USP_AMMO": {"name": "usp ammo use for hand pistol", "fire_rate": 0, "clip": 0, "damage": 0},
	"l96_ammo": {"name": "l96 sniper rifle ammo", "fire_rate": 0, "clip": 0, "damage": 0},
	"hb_ammo": {"name": " Assault rifle ammo use ak47 m4a1 hb and etc", "fire_rate": 0, "clip": 0, "damage": 0},
	"medkit": {"name": "HP restore 100", "fire_rate": 0, "clip": 0, "damage": 0},
	"food1": {"name": "this is food only", "fire_rate": 0, "clip": 0, "damage": 0},
	"food2": {"name": "this is food only", "fire_rate": 0, "clip": 0, "damage": 0},
	"food3": {"name": "this is food only", "fire_rate": 0, "clip": 0, "damage": 0},
	"food4": {"name": "this is food only", "fire_rate": 0, "clip": 0, "damage": 0},
	"water_bottle": {"name": "this is water bottle ", "fire_rate": 0, "clip": 0, "damage": 0}
}

# Ye function item ki details ko text (String) bana kar Player ko wapas bhejega
func get_details(d_name: String) -> String:
	if items_details.has(d_name):
		var d = items_details[d_name]
		return "Name: %s\nDamage: %s\nClip: %s\nFire Rate: %ss" % [
			d["name"], d["damage"], d["clip"], d["fire_rate"]
		]
	else:
		return "No details available."
