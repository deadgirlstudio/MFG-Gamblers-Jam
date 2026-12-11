extends Control

var musicvolume = 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://node_2d.tscn")
	pass # Replace with function body.


func _on_quit_button_pressed() -> void:
	print("Quit")
	get_tree().quit()
	pass # Replace with function body.




func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://creditscene.tscn")
	pass # Replace with function body.


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://settingsmenu.tscn")
	pass # Replace with function body.
