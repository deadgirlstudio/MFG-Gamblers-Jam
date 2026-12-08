extends State

class_name FallingState

@onready var player = self.get_parent().get_parent()
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"

func enter():
	print("entered falling state")
	lit_animated_sprite_2d.play("fall")
	
func handle_input(event: InputEvent):
	if Input.is_action_just_pressed("ui_accept") and player.is_on_floor():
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
	
	elif Input.is_action_just_pressed("ui_accept") and player.is_on_wall_only():
		state_machine.change_state("walljumpingstate")
