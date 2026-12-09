extends CharacterBody2D

@onready var anim_player = $AnimationPlayer
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $LitAnimatedSprite2D
@export var dash_timer: Node
@export var dash_cooldown: Timer
@onready var proximity_prompt_panel: Panel = $ProximityUi/ProximityPromptPanel
@onready var label: Label = $ProximityUi/ProximityPromptPanel/Label
@onready var camera: Camera2D = $Camera2D
@onready var flip_pivot: Node2D = $FlipPivot


var DASH_DURATION = 0.1
var SPEED = 300.0
var DASH_SPEED = 900.0
var WALLJUMP_PUSHBACK = 400.0
var JUMP_VELOCITY = -400.0
var health: int = 100
var ignore_input: bool = false
var current_interaction_type 

var is_dashing = false

var last_direction: float
var gravity_enabled: bool = true
var can_dash: bool = true
var is_in_area: bool = false
var latest_checkpoint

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
			flip_pivot.scale.x = -1
			
		elif direction == 1:
			lit_animated_sprite_2d.flip_h = false
			flip_pivot.scale.x = 1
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
		
	GlobalFunctions.shake_screen(camera, 2.0, 0.2)
		
func die():
	pass
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and is_in_area:
		interact()

func _on_player_hitbox_area_entered(area: Area2D) -> void:
	if area.get_meta("hitbox_type") == "harmful":
		take_damage(area.get_meta("damage"))
		
	elif area.get_meta("hitbox_type") == "interaction":
		is_in_area = true
		var node = area.get_parent()
		var prompt_description = str(node.get_meta("proximity_prompt_description"))
		var interaction_type = node.get_meta("interaction_type")
		current_interaction_type = interaction_type
		show_proximity_prompt(prompt_description)
		
		if interaction_type == "save":
			latest_checkpoint = node

func _on_player_hitbox_area_exited(area: Area2D) -> void:
	hide_proximity_prompt()
	is_in_area = false

func deal_damage(damage: int, target: Node):
	print("dealth " + str(damage) + " to " + str(target))
		
func interact():
	match current_interaction_type:
		"save":
			GlobalFunctions.save_all(latest_checkpoint)
			
	print("interacted")
	
		
func show_proximity_prompt(text: String):
	proximity_prompt_panel.visible = true
	label.text = text
	
func hide_proximity_prompt():
	proximity_prompt_panel.visible = false
	
