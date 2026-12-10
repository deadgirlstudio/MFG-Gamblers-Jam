extends Node

class_name StateMachine
@onready var player: CharacterBody2D = $".."
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../LitAnimatedSprite2D"
@export var init_state: State
@export var enabled: bool = true
var current_state: State
var states: Dictionary = {}
var previous_state: State

# names of missing states we already warned about, so the warning only shows once
var warned_missing_states: Dictionary = {}


func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self

	if init_state:
		change_state(init_state.name)

func _process(delta: float) -> void:
	if current_state:
		current_state.update()

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

	update_auto_transitions()

# Picks idle / moving / falling depending on how the player moves.
# This runs in _physics_process, because is_on_floor() and velocity only change there.
# The player node runs its own _physics_process before this one (parents go first),
# so this always sees the player after move_and_slide().
func update_auto_transitions() -> void:
	# states like dashing end themselves, so don't interrupt them
	if current_state and current_state.locks_auto_transitions:
		return

	if !player.is_on_floor():
		if player.velocity.y > 0:
			change_state("fallingstate")
		elif lit_animated_sprite_2d.animation == "fall":
			# going up (e.g. after a walljump) while the fall animation is still showing
			lit_animated_sprite_2d.stop()
	elif player.velocity.x == 0:
		change_state("idlestate")
	else:
		change_state("movingstate")

func _input(event: InputEvent) -> void:
	if enabled:
		if current_state:
			current_state.handle_input(event)

func change_state(new_state_name: String):
	var new_state: State = states.get(new_state_name.to_lower())

	if new_state == null:
		# e.g. a typo, or a state that isn't added to the StateMachine node yet
		if !warned_missing_states.has(new_state_name):
			warned_missing_states[new_state_name] = true
			push_warning("StateMachine: there is no state called '" + new_state_name + "'")
		return

	# already in this state: do nothing (before, exit() and enter() ran every frame)
	if new_state == current_state:
		return

	if current_state:
		current_state.exit()
		previous_state = current_state

	current_state = new_state
	current_state.enter()

func return_to_previous_state():
	if previous_state:
		change_state(previous_state.name)
