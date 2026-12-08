extends Node2D

@onready var char_body = $CharacterBody2D
@onready var enemy_sprite = $CharacterBody2D/AnimatedSprite2D
@onready var ground_checker_r = $CharacterBody2D/GroundCheckerAreaL
@onready var ground_checker_l = $CharacterBody2D/GroundCheckerAreaR

@export var starting_direction: String = "left"

var current_direction_x: float
var current_direction_y: float
var turn_number: int = 0
var gc_r_enabled = true
var gc_l_enabled = true
var wait_time = 1
var turn_speed = 0.3
var is_moving = true


var SPEED: float = 200

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !starting_direction == "left":
		enemy_sprite.flip_h = true
		current_direction_x = 1.0
		enemy_sprite.play("default")
	else:
		enemy_sprite.flip_h = false
		current_direction_x = -1.0
		enemy_sprite.play("default")
		
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if current_direction_x != 0.0 and is_moving:
		char_body.velocity.x = current_direction_x * SPEED
	else:
		char_body.velocity.x = 0.0
	
	if current_direction_y != 0.0 and is_moving:
		char_body.velocity.y = current_direction_y * SPEED
	else:
		char_body.velocity.y = 0.0
		
	char_body.move_and_slide()

func _on_ground_checker_area_l_area_exited(area: Area2D) -> void:
	if gc_l_enabled == true and starting_direction == "left":
		print("area exited: " + str(area.name))
		match area.name:
			"GroundArea":
				is_moving = false
				print(turn_number)
				if turn_number == 4:
					turn_number = 0
				turn_number += 1

				var tween = get_tree().create_tween()
				tween.tween_property(char_body, "rotation_degrees", char_body.rotation_degrees - 90.0, turn_speed)
				tween.play()
				await GlobalFunctions.wait(turn_speed)
				is_moving = true
				
				match turn_number:
					1:
						current_direction_x = 0
						current_direction_y = 1
					2:
						current_direction_x = 1
						current_direction_y = 0
					3:
						current_direction_x = 0
						current_direction_y = -1
					4:
						current_direction_x = -1
						current_direction_y = 0
				
				gc_l_enabled = false
				print("Turning left")
				await GlobalFunctions.wait(wait_time)
				gc_l_enabled = true
	else:
		pass

func _on_ground_checker_area_r_area_exited(area: Area2D) -> void:
	if gc_r_enabled == true and starting_direction == "right":
		print("area exited: " + str(area.name))
		match area.name:
			"GroundArea":
				is_moving = false
				
				print(turn_number)
				if turn_number == 4:
					turn_number = 0
				turn_number += 1

				var tween = get_tree().create_tween()
				tween.tween_property(char_body, "rotation_degrees", char_body.rotation_degrees + 90.0, turn_speed)
				tween.play()
				await GlobalFunctions.wait(turn_speed)
				is_moving = true
				
				match turn_number:
					1:
						current_direction_x = 0
						current_direction_y = 1
					2:
						current_direction_x = -1
						current_direction_y = 0
					3:
						current_direction_x = 0
						current_direction_y = -1
					4:
						current_direction_x = 1
						current_direction_y = 0
				
				gc_r_enabled = false
				print("Turning right")
				await GlobalFunctions.wait(wait_time)
				print("enable")
				gc_r_enabled = true
	else:
		pass
