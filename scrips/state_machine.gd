extends Node

class_name StateMachine
@onready var player: CharacterBody2D = $".."
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../LitAnimatedSprite2D"
@export var init_state: State
var current_state: State
var states: Dictionary = {}
var previous_state: State
var is_falling

var times = 0


func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self
			
	if init_state:
		change_state(init_state.name.to_lower())
	
func _process(delta: float) -> void:
	print(player.velocity.x)
	if current_state:
		current_state.update()
		
	var player_velocity = player.velocity.y
	if !player.is_on_floor():
		if player_velocity > 0:
			change_state("fallingstate")
		elif player_velocity == 0 or player_velocity < 0 and lit_animated_sprite_2d.animation == "fall":
			lit_animated_sprite_2d.stop()
	elif player.is_on_floor() and player.velocity.x == 0:
		change_state("idlestate")
		
	if player.is_on_floor():
		if player.velocity.x > 0:
			change_state("movingstate")
		elif player.velocity.x < 0:
			change_state("movingstate")
		
	
func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
	
func _input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)
	
func change_state(new_state_name: String):
	times += 1
	
	if current_state:
		current_state.exit()
		
	current_state = states.get(new_state_name.to_lower())
	
	if times == 2 and !new_state_name.to_lower() == "fallingstate":
		if previous_state:
			previous_state = current_state
			print("previous state: " + str(previous_state))
			times = 0
		else:
			previous_state = init_state
		
	
	if current_state:
		current_state.enter()

func return_to_previous_state():
	if current_state:
		current_state.exit()
	
	if previous_state:
		previous_state.enter()
		
