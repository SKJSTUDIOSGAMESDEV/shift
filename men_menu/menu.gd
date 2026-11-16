extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$cut_scens/AnimationPlayer.play("SceneAnimation")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	LoadingManager.load_scene("res://world/world.scn")
