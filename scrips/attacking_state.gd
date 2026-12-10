extends State

class_name AttackingState

@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

# TODO: once the attack has its animation, set locks_auto_transitions = true in _ready()
# and switch back yourself when the attack is done (see dashing_state.gd for how).
# Until then, the state machine switches back to idle/moving/falling on the next physics frame.

func enter():
	print("entered attacking state")
	lit_animated_sprite_2d.play("attack up")

func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept"):
		state_machine.change_state("jumpingstate")

	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		state_machine.change_state("movingstate")

	else:
		handle_common_input(event)
