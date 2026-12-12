extends Node

const SAVE_PATH = "user://SaveGame.json"


func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout



# Saves the position of the latest checkpoint.
# TODO: also save the nodes in the "save" group (the player is already in it)
func save_all(l_checkpoint: Node):
	var checkpoint_position: Vector2 = l_checkpoint.global_position

	var save_variables = load_all()
	# JSON can't store a Vector2 (it would turn into the text "(x, y)"), so x and y are stored separately
	save_variables["latest_checkpoint"] = {"x": checkpoint_position.x, "y": checkpoint_position.y}

	var save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	save_file.store_line(JSON.stringify(save_variables))

# Returns what save_all() wrote, or an empty Dictionary if there is no (valid) save yet.
# "latest_checkpoint" comes back as a Vector2.
func load_all() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(save_file.get_as_text())
	if not (data is Dictionary):
		return {}

	var checkpoint = data.get("latest_checkpoint")
	if checkpoint is Dictionary:
		data["latest_checkpoint"] = Vector2(checkpoint.get("x", 0.0), checkpoint.get("y", 0.0))
	else:
		data.erase("latest_checkpoint")
	return data

# Works with .mp3, .ogg and .wav files in the project, e.g. play_sound("res://sfx/hit.mp3")
func play_sound(sound_path: String, pitch: float = 1.0):
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = load(sound_path)
	audio_player.pitch_scale = pitch
	# the player has to be in the scene tree, otherwise it can't play anything
	add_child(audio_player)
	# and it removes itself when the sound is done, so they don't pile up
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()

func shake_screen(cam: Camera2D, intensity: float, shake_time: float):
	var elapsed = 0.0
	while elapsed < shake_time:
		# stop if the camera is gone in the meantime (scene change, player removed)
		if not is_instance_valid(cam):
			return
		cam.offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		elapsed += get_process_delta_time()
		await get_tree().process_frame

	if is_instance_valid(cam):
		cam.offset = Vector2.ZERO
