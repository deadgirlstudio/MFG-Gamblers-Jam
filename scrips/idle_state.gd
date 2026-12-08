extends State

class_name IdleState

@onready var player = self.get_parent().get_parent()

func enter():
	print("entered idle state")

func _process(delta: float) -> void:
	var player_velocity = player.velocity.y
	if !player.is_on_floor():
		if player_velocity > 0:
			state_machine.change_state("fallingstate")
			
	
func handle_input(event: InputEvent):
	if Input.is_action_just_pressed("ui_accept"):
		state_machine.change_state("jumpingstate")
		
	elif Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right"):
		state_machine.change_state("movingstate")
		
	elif Input.is_action_just_pressed("dash"):
		state_machine.change_state("dashingstate")
		
	elif Input.is_action_just_pressed("attack"):
		state_machine.change_state("attackingstate")
		
	elif Input.is_action_just_pressed("parry"):
		state_machine.change_state("parrytimestate")
		
	elif Input.is_action_just_pressed("interact"):
		state_machine.change_state("interactingstate")
		
