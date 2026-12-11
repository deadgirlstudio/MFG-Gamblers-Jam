extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# (removed the jump/left/right input from Godot's template here,
	# otherwise the enemy moves along with the player's controls)

	move_and_slide()
