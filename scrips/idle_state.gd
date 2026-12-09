extends State

class_name IdleState

@onready var player = self.get_parent().get_parent()
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

func enter():
	#print("entered idle state")
	lit_animated_sprite_2d.play("idle")


func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept"):
		state_machine.change_state("jumpingstate")

	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		state_machine.change_state("movingstate")

	else:
		handle_common_input(event)
