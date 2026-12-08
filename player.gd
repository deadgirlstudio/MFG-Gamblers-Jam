extends CharacterBody2D

@onready var anim_player = $AnimationPlayer
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $LitAnimatedSprite2D
@export var dash_timer: Node
@export var dash_cooldown: Timer


var DASH_DURATION = 0.1
var SPEED = 300.0
var DASH_SPEED = 900.0
var WALLJUMP_PUSHBACK = 400.0
var JUMP_VELOCITY = -400.0
var health: int = 100
var ignore_input: bool = false

var is_dashing = false

var last_direction: float
var gravity_enabled: bool = true
var can_dash: bool = true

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

func _ready() -> void:
	dash_timer.wait_time = DASH_DURATION
	
	

	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if not is_on_floor() and gravity_enabled:
		velocity += get_gravity() * delta
		if velocity.y < 0:
			pass
			
		elif velocity.y > 0:
			pass
			
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction != 0.0:
		last_direction = direction
		
	if direction and !ignore_input:
		velocity.x = direction * SPEED
		if direction == -1:
			lit_animated_sprite_2d.flip_h = true
		elif direction == 1:
			lit_animated_sprite_2d.flip_h = false
		#change_state(1)
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		#change_state(6)
	
	if Input.is_action_just_pressed("dash") and not is_dashing and can_dash:
		dash_timer.start()
		dash_cooldown.start()
		is_dashing = true
		can_dash = false
		if !is_on_floor():
			gravity_enabled = false
			velocity.y = 0
			
	if is_dashing:
		velocity.x = direction * DASH_SPEED
		
	if Input.is_action_just_pressed("ui_accept") and is_on_wall_only():
		print("walljumped")
		if Input.is_action_pressed("ui_left"):
			print("left")
			velocity.y = JUMP_VELOCITY
			velocity.x = WALLJUMP_PUSHBACK
		
		if Input.is_action_pressed("ui_right"):
			velocity.y = JUMP_VELOCITY
			velocity.x = -WALLJUMP_PUSHBACK

		
	move_and_slide()
	
func _on_dash_timer_timeout() -> void:
	gravity_enabled = true
	is_dashing = false

func _on_dash_cooldown_timeout() -> void:
	can_dash = true
	
func take_damage(damage: int):
	health -= damage
	print("taken damage, health: " + str(health))
	
	if health == 0 or health < 0:
		die()
		
func die():
	pass


func _on_player_hitbox_area_entered(area: Area2D) -> void:
	if area.get_meta("hitbox_type") == "harmful":
		print("ya")
		take_damage(area.get_meta("damage"))
		
