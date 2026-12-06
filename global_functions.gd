extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout

func save(variables: Array):
	var file = FileAccess.open("user://SaveGame.json", FileAccess.WRITE)
	for i in variables:
		file.store_string(str(variables.get(i)))
		
func play_sound(sound_path: String, pitch: float):
	var wav_stream = AudioStreamWAV.new()
	wav_stream.load_from_file(sound_path)
	
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = wav_stream
	audio_player.pitch_scale = pitch
	audio_player.play()
	
	
	
	
	
	
	
