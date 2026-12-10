extends State

class_name MovingState

@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

func enter():
	print("entered moving state")
	lit_animated_sprite_2d.play("run")

func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept"):
		state_machine.change_state("jumpingstate")
	else:
		handle_common_input(event)
		
	if event.is_action_pressed("parry"):
		state_machine.change_state("parrystate")
