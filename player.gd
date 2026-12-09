extends CharacterBody2D

signal health_changed(new_health: int)

@onready var anim_player = $AnimationPlayer
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $LitAnimatedSprite2D
@export var dash_timer: Timer
@export var dash_cooldown: Timer
@onready var proximity_prompt_panel: Panel = $ProximityUi/ProximityPromptPanel
@onready var label: Label = $ProximityUi/ProximityPromptPanel/Label
@onready var camera: Camera2D = $Camera2D
@onready var flip_pivot: Node2D = $FlipPivot


var DASH_DURATION = 0.1 # overrides the wait time of DashTimer in the scene
var SPEED = 300.0
var DASH_SPEED = 900.0
var WALLJUMP_PUSHBACK = 400.0
var WALLJUMP_LOCK_TIME = 0.15 # how long you can't steer after a walljump, so the pushback is actually felt
var JUMP_VELOCITY = -400.0
var health: int = 100
var ignore_input: bool = false
var current_interaction_type

var is_dashing = false

var last_direction: float = 1.0 # 1 = facing right, -1 = facing left
var gravity_enabled: bool = true
var can_dash: bool = true
var is_in_area: bool = false
var latest_checkpoint
var walljump_lock_left: float = 0.0


func _ready() -> void:
	dash_timer.wait_time = DASH_DURATION
	dash_cooldown.one_shot = true


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and gravity_enabled:
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")

	if walljump_lock_left > 0.0:
		# right after a walljump: keep the pushback, no steering for a moment
		walljump_lock_left -= delta

	elif direction and !ignore_input:
		velocity.x = direction * SPEED
		face(direction)

	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_just_pressed("dash") and not is_dashing and can_dash:
		dash_timer.start()
		dash_cooldown.start()
		is_dashing = true
		can_dash = false
		if !is_on_floor():
			gravity_enabled = false
			velocity.y = 0

	if is_dashing:
		# last_direction instead of direction, so the dash also works without holding left/right
		velocity.x = last_direction * DASH_SPEED

	if Input.is_action_just_pressed("ui_accept") and is_on_wall_only():
		# the wall normal points away from the wall, so this always pushes off the right way
		var away_from_wall := get_wall_normal().x
		velocity.y = JUMP_VELOCITY
		velocity.x = away_from_wall * WALLJUMP_PUSHBACK
		walljump_lock_left = WALLJUMP_LOCK_TIME
		face(away_from_wall)

	move_and_slide()

# Turns the sprite (and the attack hitbox) left or right and remembers the direction for the dash.
# Works with analog sticks too (before, it only flipped at exactly -1 or 1).
func face(dir: float) -> void:
	if dir < 0:
		lit_animated_sprite_2d.flip_h = true
		flip_pivot.scale.x = -1
		last_direction = -1.0

	elif dir > 0:
		lit_animated_sprite_2d.flip_h = false
		flip_pivot.scale.x = 1
		last_direction = 1.0

func _on_dash_timer_timeout() -> void:
	gravity_enabled = true
	is_dashing = false

func _on_dash_cooldown_timeout() -> void:
	can_dash = true

func take_damage(damage: int):
	health = maxi(health - damage, 0)
	health_changed.emit(health)
	print("taken damage, health: " + str(health))

	GlobalFunctions.shake_screen(camera, 2.0, 0.2)

	if health <= 0:
		die()

func die():
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and is_in_area:
		interact()

func _on_player_hitbox_area_entered(area: Area2D) -> void:
	# get_meta with a default value, so areas without this metadata don't throw an error
	var hitbox_type = area.get_meta("hitbox_type", "")

	if hitbox_type == "harmful":
		take_damage(area.get_meta("damage", 0))

	elif hitbox_type == "interaction":
		is_in_area = true
		var node = area.get_parent()
		var prompt_description = str(node.get_meta("proximity_prompt_description", ""))
		var interaction_type = node.get_meta("interaction_type", "")
		current_interaction_type = interaction_type
		show_proximity_prompt(prompt_description)

		if interaction_type == "save":
			latest_checkpoint = node

func _on_player_hitbox_area_exited(area: Area2D) -> void:
	# only for interaction areas, otherwise e.g. an enemy hitbox leaving would hide the "Save" prompt
	if area.get_meta("hitbox_type", "") == "interaction":
		hide_proximity_prompt()
		is_in_area = false
		current_interaction_type = null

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
