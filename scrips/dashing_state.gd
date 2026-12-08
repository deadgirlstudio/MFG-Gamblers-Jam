extends State

class_name DashingState

@export var dash_timer: Node
@onready var player = self.get_parent().get_parent()

@export var lit_animated_sprite_2d: AnimatedSprite2D

var timer_running = false

func enter():
	dash_timer.start()
	timer_running = true
	print("entered dashing state")
	lit_animated_sprite_2d.play("dash")
	
func handle_input(event: InputEvent):
	#add thingy to return to idle after timer runs out for the dash
	if !timer_running:
		if Input.is_action_just_pressed("ui_accept"):
			state_machine.change_state("jumpstate")
			
		elif Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right"):
			state_machine.change_state("movingstate")
			
		elif Input.is_action_just_pressed("attack"):
			state_machine.change_state("attackingstate")
			
		elif Input.is_action_just_pressed("parry"):
			state_machine.change_state("parrytimestate")
			
		elif Input.is_action_just_pressed("ui_accept") and !player.is_on_floor():
			state_machine.change_state("walljumpingstate")
		
	#walljumping

	#falling
func _on_dash_timer_timeout() -> void:
	timer_running = false
