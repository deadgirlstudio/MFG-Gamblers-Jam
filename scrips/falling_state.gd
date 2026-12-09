extends State

class_name FallingState

@onready var player = self.get_parent().get_parent()
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

func enter():
	print("entered falling state")
	lit_animated_sprite_2d.play("fall")

func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept") and player.is_on_wall_only():
		state_machine.change_state("walljumpingstate")

	elif event.is_action_pressed("ui_accept") and player.is_on_floor():
		state_machine.change_state("jumpingstate")

	else:
		handle_common_input(event)
