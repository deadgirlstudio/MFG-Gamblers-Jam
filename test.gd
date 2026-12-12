extends Node2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !(get_tree().current_scene == self):
		get_tree().change_scene_to_file("res://node_2d.tscn")
	#GlobalFunctions.save({"test": 1})
#this does nothing :3
#fairs
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
