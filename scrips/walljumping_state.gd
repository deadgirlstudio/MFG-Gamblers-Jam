extends State

class_name WallJumpingState
@onready var lit_animated_sprite_2d: AnimatedSprite2D = $"../../LitAnimatedSprite2D"


func enter():
	print("entered walljumping state")
	lit_animated_sprite_2d.play("wall jump")

func handle_input(event: InputEvent):
	handle_common_input(event)
