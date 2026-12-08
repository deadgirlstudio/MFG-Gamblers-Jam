extends CharacterBody2D

@onready var anim_player = $AnimationPlayer
@onready var dash_timer = $DashTimer


var SPEED = 300.0
var DASH_SPEED := 2000.0
var JUMP_VELOCITY = -400.0

var last_direction: float
var gravity_enabled: bool = true


#todo: add all states and asssign numbers
var player_states = {
"moving": 1, 
"dashing": 2, 
"parry time": 3, 
"walljumping": 4, 
"attacking": 5, 
"idle": 6, 
"jumping": 7, 
"falling": 8, 
"interaction": 9,
"recovery": 10,
"running": 11
}
var current_player_state: String
var player_save_data = {}


func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if not is_on_floor() and gravity_enabled:
		velocity += get_gravity() * delta
		if velocity.y < 0:
			pass
			change_state(7)
		elif velocity.y > 0:
			pass
			change_state(8)
		
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	
		
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction != 0.0:
		last_direction = direction
		
	if direction:
		velocity.x = direction * SPEED
		#change_state(1)
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		#change_state(6)
	
	if Input.is_action_just_pressed("dash"):
		change_state(2)
		dash_timer.start()
		velocity.x += direction * DASH_SPEED
		if !is_on_floor():
			gravity_enabled = false
			velocity.y = 0
		
	move_and_slide()
	
func _on_dash_timer_timeout() -> void:
	gravity_enabled = true	

func change_state(state_key: int):
	var state = player_states.find_key(state_key)
	current_player_state = state
	print("changed state to: " + str(current_player_state))
	##trigger_animation()
	
#func change_state(state_key: int):
	#var state = player_states.find_key(state_key)
	#current_player_state = state
	#print("changed state to: " + str(current_player_state))
	#trigger_animation()
	
#func player_state_changed():
	#pass

#func trigger_animation():
#
	#var anim_name = str(current_player_state)
	#if !anim_player.has_animation(anim_name):
		##push_warning("animation " + str(anim_name) + " hasnt been added yet.")
		#pass
	#else:
		#anim_player.play(anim_name)
		
