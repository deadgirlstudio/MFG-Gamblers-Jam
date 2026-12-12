extends CharacterBody2D

signal health_changed(new_health: int)

@onready var anim_player = $AnimationPlayer
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $LitAnimatedSprite2D
@onready var shader_material 
@export var dash_timer: Timer
@export var dash_cooldown: Timer
@onready var parry_cooldown: Timer = $ParryCooldown
@onready var proximity_prompt_panel: Panel = $ProximityUi/ProximityPromptPanel
@onready var label: Label = $ProximityUi/ProximityPromptPanel/Label
@onready var camera: Camera2D = $Camera2D
@onready var flip_pivot: Node2D = $FlipPivot
@onready var parry_timer: Timer = $"parry timer"
@onready var attack_hitbox: Area2D = $FlipPivot/AttackHitbox
@onready var state_machine: StateMachine = $StateMachine

const SPRITE_TINT_SHADER = preload("uid://i1myi3gffali")
const PARRY_TINT = Color(1, 1, 1)
const DAMAGE_TINT = Color(10, 0, 0)


var DASH_DURATION = 0.1 # overrides the wait time of DashTimer in the scene
var SPEED = 300.0
var OVERCLOCK_STATES = []
var OVERCLOCK_STATES_SLICES: int
var DASH_SPEED = 900.0
var WALLJUMP_PUSHBACK = 400.0
var WALLJUMP_LOCK_TIME = 0.15 # how long you can't steer after a walljump, so the pushback is actually felt
var JUMP_VELOCITY = -400.0
var health: int = 100
var ignore_input: bool = false
var current_interaction_type
var can_parry: bool = true
var is_parrying: bool = false
var is_dashing = false
var is_attacking: bool = false
var attack_time: float = 0.2
var attack_damage: float = 10
var damage_time: float = 0.1
var is_dead: bool = false


var last_direction: float = 1.0 # 1 = facing right, -1 = facing left
var gravity_enabled: bool = true
var can_dash: bool = true
var is_in_area: bool = false
var latest_checkpoint
var walljump_lock_left: float = 0.0


func _ready() -> void:
	var checkpoint = GlobalFunctions.load_all()
	if !OVERCLOCK_STATES.is_empty():
		OVERCLOCK_STATES_SLICES = 360 / OVERCLOCK_STATES.size()
	if checkpoint.has("latest_checkpoint"):
		print(checkpoint)
		global_position = Vector2(checkpoint.get("latest_checkpoint"))
	shader_material = lit_animated_sprite_2d.material as ShaderMaterial
	
	if !OVERCLOCK_STATES.is_empty():
		OVERCLOCK_STATES_SLICES = 360 / OVERCLOCK_STATES.size()
	if checkpoint.has("latest_checkpoint"):
		print(checkpoint)
		
>>>>>>> Stashed changes
	shader_material = lit_animated_sprite_2d.material as ShaderMaterial
	dash_timer.wait_time = DASH_DURATION
	dash_cooldown.one_shot = true
	


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and gravity_enabled:
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_attacking:
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")

	if walljump_lock_left > 0.0:
		# right after a walljump: keep the pushback, no steering for a moment
		walljump_lock_left -= delta

	elif direction and !ignore_input:
		velocity.x = direction * SPEED
		if not is_attacking:
			face(direction)

	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_just_pressed("dash") and not is_dashing and can_dash and not is_parrying:
		dash_timer.start()
		dash_cooldown.start()
		is_dashing = true
		can_dash = false
		if !is_on_floor():
			gravity_enabled = false
			velocity.y = 0

	if is_dashing:
		# uses last_direction, so the dash also works without holding left/right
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
# Works with analog sticks too.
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
	if !is_parrying:
		health = maxi(health - damage, 0)
		health_changed.emit(health)
		print("taken damage, health: " + str(health))

		GlobalFunctions.shake_screen(camera, 2.0, 0.2)
		if health == 0 or health < 0:
			die()
			
		lit_animated_sprite_2d.material.set_shader_parameter("enabled", true)
		lit_animated_sprite_2d.material.set_shader_parameter("tint_color", DAMAGE_TINT)
		await GlobalFunctions.wait(damage_time)
		lit_animated_sprite_2d.material.set_shader_parameter("enabled", false)
	else:
		print("parried damage")

func die():
	if is_dead: # e.g. killbox and damage in the same frame
		return
	is_dead = true
	ignore_input = true
	state_machine.enabled = false
	get_tree().change_scene_to_file("res://death_scene.tscn")
	
func draw_ui():
	pass

func _input(event: InputEvent) -> void:
	if !ignore_input:
		if event.is_action_pressed("interact") and is_in_area:
			interact()
		elif event.is_action_pressed("parry") and can_parry:
			parry()

func _on_player_hitbox_area_entered(area: Area2D) -> void:
	# get_meta with a default value, so areas without this metadata don't throw an error
	var hitbox_type = area.get_meta("hitbox_type", "")

	match hitbox_type:
		"harmful":
			take_damage(area.get_meta("damage", 0))
		"interaction":
			is_in_area = true
			var node = area.get_parent()
			var prompt_description = str(node.get_meta("proximity_prompt_description", ""))
			var interaction_type = node.get_meta("interaction_type", "")
			current_interaction_type = interaction_type
			show_proximity_prompt(prompt_description)
			match interaction_type:
				"save":
					latest_checkpoint = node
		"killbox":
			die()
		



func _on_player_hitbox_area_exited(area: Area2D) -> void:
	# only for interaction areas, otherwise e.g. an enemy hitbox leaving would hide the "Save" prompt
	if area.get_meta("hitbox_type", "") == "interaction":
		hide_proximity_prompt()
		is_in_area = false
		current_interaction_type = null
		
func attack():
	is_attacking = true
	attack_hitbox.set_deferred("monitoring", true)
	attack_hitbox.visible = true
	print(attack_hitbox.monitoring)

	await GlobalFunctions.wait(attack_time)
	
	attack_hitbox.set_deferred("monitoring", false)
	print(attack_hitbox.monitoring)
	attack_hitbox.visible = false
		
func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	if not area.get_meta("hittable", false):
		return
	var target_node = area.get_parent().get_parent()

	
	match target_node.get_meta("enemy_type", ""):
		"dummy", "walker":
			deal_damage(attack_damage, target_node)
	

func deal_damage(damage: int, target: Node):
	if target.has_meta("health"):
		var new_health = target.get_meta("health", "") - damage
		var shader_mat: ShaderMaterial
		target.set_meta("health", new_health)
		if new_health <= 0:
			target.queue_free()
			return
		for child in target.get_child(0).get_children():
			if child is MeshInstance2D or child is Sprite2D or child is AnimatedSprite2D:
				shader_mat = ShaderMaterial.new()
				shader_mat.shader = SPRITE_TINT_SHADER
				child.material = shader_mat
				
				shader_mat.set_shader_parameter("enabled", true)
				shader_mat.set_shader_parameter("tint_color", DAMAGE_TINT)
				await GlobalFunctions.wait(damage_time)
				shader_mat.set_shader_parameter("enabled", false)
				
	print("dealt " + str(damage) + " damage to " + str(target))

func parry():
	is_parrying = true
	can_parry = false
	parry_cooldown.start()
	parry_timer.start()
	lit_animated_sprite_2d.material.set_shader_parameter("enabled", true)
	lit_animated_sprite_2d.material.set_shader_parameter("tint_color", PARRY_TINT)
	
func _on_parry_timer_timeout() -> void:
	is_parrying = false
	lit_animated_sprite_2d.material.set_shader_parameter("enabled", false)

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


func _on_parry_cooldown_timeout() -> void:
	can_parry = true
