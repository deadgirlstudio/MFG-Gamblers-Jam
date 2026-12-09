extends Node2D

@onready var char_body = $CharacterBody2D
@onready var enemy_sprite = $CharacterBody2D/AnimatedSprite2D

@export var starting_direction: String = "left"


var direction: Vector2 = Vector2.LEFT
var can_turn = true
var wait_time = 1
var turn_speed = 0.3
var is_moving = true

var SPEED: float = 200

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if starting_direction == "left":
		enemy_sprite.flip_h = false
		direction = Vector2.LEFT
	else:
		enemy_sprite.flip_h = true
		direction = Vector2.RIGHT
	enemy_sprite.play("default")

# _physics_process instead of _process, because move_and_slide() belongs to the physics step
func _physics_process(_delta: float) -> void:
	if is_moving:
		char_body.velocity = direction * SPEED
	else:
		char_body.velocity = Vector2.ZERO

	char_body.move_and_slide()

func _on_ground_checker_area_l_area_exited(area: Area2D) -> void:
	if starting_direction == "left":
		turn(area, -90.0)

func _on_ground_checker_area_r_area_exited(area: Area2D) -> void:
	if starting_direction == "right":
		turn(area, 90.0)

# Walks around the edge of the platform: rotates the enemy by `angle` degrees
# and turns the walking direction by the same angle.
# Left walkers turn by -90, right walkers by +90 (same result as the old turn_number tables).
func turn(area: Area2D, angle: float) -> void:
	if not can_turn or area.name != "GroundArea":
		return
	can_turn = false
	is_moving = false

	var tween = create_tween()
	tween.tween_property(char_body, "rotation_degrees", char_body.rotation_degrees + angle, turn_speed)
	await tween.finished

	# round() removes tiny float errors, so the direction stays exactly (1, 0), (0, 1) and so on
	direction = direction.rotated(deg_to_rad(angle)).round()
	is_moving = true

	# short pause before it can turn again, so one edge doesn't trigger two turns
	await get_tree().create_timer(wait_time).timeout
	can_turn = true
