extends State

class_name JumpingState

@export var player: CharacterBody2D
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"


func enter():
	print("entered jumping state")
	lit_animated_sprite_2d.play("jump")

func handle_input(event: InputEvent):
	if event.is_action_pressed("ui_accept") and player.is_on_wall_only():
		state_machine.change_state("walljumpingstate")

	else:
		handle_common_input(event)

func _on_lit_animated_sprite_2d_animation_finished() -> void:
	# This signal fires for EVERY animation that finishes (dash too),
	# so only react if we really are in the jumping state
	if state_machine.current_state != self:
		return

	# In the air the last jump frame simply stays on screen,
	# and the state machine switches to falling once the player goes down
	if player.is_on_floor():
		state_machine.change_state("idlestate")
