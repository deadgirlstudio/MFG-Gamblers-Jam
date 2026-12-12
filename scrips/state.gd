extends Node

class_name State

var state_machine: StateMachine

# Set this to true (in _ready) for states that end themselves, e.g. with a timer
# or when their animation is done, like DashingState. While such a state is active,
# the state machine does NOT switch to idle/moving/falling on its own.
var locks_auto_transitions: bool = false

func enter():
	pass

func exit():
	pass

func update():
	pass

func physics_update(delta: float) -> void:
	pass

func handle_input(event: InputEvent):
	pass

# The inputs that most states react to the same way, so every state
# doesn't have to repeat the same if/elif block.
# Call it at the end of handle_input. Returns true if it switched the state.
func handle_common_input(event: InputEvent) -> bool:
	var player = state_machine.player

	if event.is_action_pressed("dash") and player.can_dash and not player.is_dashing:
		state_machine.change_state("dashingstate")

	elif event.is_action_pressed("attack"):
		state_machine.change_state("attackingstate")

	elif event.is_action_pressed("parry") and player.can_parry:
		state_machine.change_state("parrystate")  

	elif event.is_action_pressed("interact") and player.is_in_area:
		state_machine.change_state("interactingstate")

	else:
		return false
	return true
