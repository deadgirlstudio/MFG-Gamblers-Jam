extends State

class_name ParryState

@onready var player = self.get_parent().get_parent()
@onready var parry_timer: Timer = $"../../parry timer"


func _ready() -> void:
	locks_auto_transitions = true


# Called when the node enters the scene tree for the first time.
func enter():
	print("entered parry state")

func _on_lit_animated_sprite_2d_animation_finished() -> void:
	if state_machine.current_state != self:
		return 
	if player.is_on_floor():
		state_machine.change_state("idlestate")
	else:
		state_machine.change_state("fallingstate")


func _on_parry_timer_timeout() -> void:
	if state_machine.current_state != self:
		return

	if player.is_on_floor():
		state_machine.change_state("idlestate")
	else:
		state_machine.change_state("fallingstate")
