extends State

class_name AttackingState

@onready var player = self.get_parent().get_parent()
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

# TODO: once the attack has its animation, set locks_auto_transitions = true in _ready()
# and switch back yourself when the attack is done (see dashing_state.gd for how).
# Until then, the state machine switches back to idle/moving/falling on the next physics frame.

func _ready() -> void:
	# The dash ends itself when the dash timer runs out,
	# so the state machine must not switch to idle/moving/falling in between
	locks_auto_transitions = true
	
func enter():
	print("entered attacking state")
	if player.is_on_floor() == false and Input.is_action_pressed("ui_down"):
		lit_animated_sprite_2d.play("pogo")
		print("pogo")
	elif player.is_on_floor() == false and Input.is_action_pressed("ui_up"):
		lit_animated_sprite_2d.play("air up")
		print("air attack up")
	elif player.is_on_floor() == false :
		lit_animated_sprite_2d.play("attack air")
		print("air attack")
	elif Input.is_action_pressed("ui_up"):
		lit_animated_sprite_2d.play("attack up")
		print("attack up")
	else:
		lit_animated_sprite_2d.play("attack")
		print(" attack")

func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept"):
		state_machine.change_state("jumpingstate")

	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		state_machine.change_state("movingstate")

	else:
		handle_common_input(event)


func _on_lit_animated_sprite_2d_animation_finished() -> void:
	if state_machine.current_state != self:
		return 
	if player.is_on_floor():
		state_machine.change_state("idlestate")
	else:
		state_machine.change_state("fallingstate")
	
