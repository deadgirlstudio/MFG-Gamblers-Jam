extends State

class_name DashingState

@onready var dash_timer = $DashTimer


func enter():
	print("entered dashing state")
	
func handle_input(event: InputEvent):
	#add thingy to return to idle after timer runs out for the dash
	if Input.is_action_just_pressed("ui_accept"):
		state_machine.change_state("jumpstate")
		
	elif Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right"):
		state_machine.change_state("movingstate")
		
	elif Input.is_action_just_pressed("attack"):
		state_machine.change_state("attackingstate")
		
	elif Input.is_action_just_pressed("parry"):
		state_machine.change_state("parrytimestate")
		
	#walljumping

	#falling
func _on_dash_timer_timeout() -> void:
	state_machine.change_state("")
