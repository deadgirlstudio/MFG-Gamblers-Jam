extends Node

var times = 0
var pos_before_shake: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout

func save_specific(variables: Array):
	var file = FileAccess.open("user://SaveGame.json", FileAccess.WRITE)
	for i in variables:
		file.store_string(str(variables.get(i)))
		
func save_all(l_checkpoint: Node):
	var checkpoint_position = l_checkpoint.global_position
	var save_file = FileAccess.open("user://SaveGame.json", FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("save")
	
	var save_variables = {}
	save_variables.set("latest_checkpoint", checkpoint_position)
		
	var json_string = JSON.stringify(save_variables)
	save_file.store_line(json_string)
	
func load_all():
	var save_file = FileAccess.open("user://SaveGame.json", FileAccess.READ)
	
		
		
func play_sound(sound_path: String, pitch: float):
	var wav_stream = AudioStreamWAV.new()
	wav_stream.load_from_file(sound_path)
	
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = wav_stream
	audio_player.pitch_scale = pitch
	audio_player.play()
	
func shake_screen(cam: Camera2D, intensity: float, shake_time: float):
	var elapsed = 0.0
	while elapsed < shake_time:
		cam.offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		elapsed += get_process_delta_time()
		await get_tree().process_frame
	cam.offset = Vector2.ZERO
	
	
	
