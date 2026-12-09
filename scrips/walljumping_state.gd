extends State

class_name WallJumpingState

func enter():
	print("entered walljumping state")

func handle_input(event: InputEvent):
	handle_common_input(event)
