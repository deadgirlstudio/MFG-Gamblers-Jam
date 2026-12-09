extends State

class_name DashingState

# the timer is started by player.gd, this state only listens for its timeout
@export var dash_timer: Node
@onready var player = self.get_parent().get_parent()

@export var lit_animated_sprite_2d: AnimatedSprite2D

func _ready() -> void:
	# The dash ends itself when the dash timer runs out,
	# so the state machine must not switch to idle/moving/falling in between
	locks_auto_transitions = true

func enter():
	print("entered dashing state")
	lit_animated_sprite_2d.play("dash")

func handle_input(event: InputEvent):
	# No other actions during the dash. When it's over, the state machine is back
	# in idle/moving/falling and those states handle the input again.
	pass

func _on_dash_timer_timeout() -> void:
	if state_machine.current_state != self:
		return

	if player.is_on_floor():
		state_machine.change_state("idlestate")
	else:
		state_machine.change_state("fallingstate")
