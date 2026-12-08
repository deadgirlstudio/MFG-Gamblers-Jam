extends State

class_name WallJumpingState

# Called when the node enters the scene tree for the first time.
func enter():
	print("entered walljumping state")

func handle_input(event: InputEvent):
	if Input.is_action_just_pressed("dash"):
		state_machine.change_state("dashingstate")
		
	elif Input.is_action_just_pressed("attack"):
		state_machine.change_state("attackingstate")
		
	elif Input.is_action_just_pressed("parry"):
		state_machine.change_state("parrytimestate")
	
