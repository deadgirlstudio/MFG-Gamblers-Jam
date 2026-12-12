extends Control
@onready var health_bar: ProgressBar = $CanvasLayer/PlayerUi/HealthBar
@onready var player: CharacterBody2D = $"../Player"
@onready var overdrive: Control = $CanvasLayer/PlayerUi/Overdrive

var hovering: Control
var is_hovering: bool = false

func _ready() -> void:
	health_bar.value = player.health
	# update the bar whenever the health changes
	player.health_changed.connect(_on_player_health_changed)
	for child in overdrive.get_children():
<<<<<<< Updated upstream
		if child is Control and !child.name == "Frame":
			child.mouse_entered.connect(mouse_enter_overdrive.bind(child))
			child.mouse_exited.connect(mouse_exit_overdrive.bind(child))
			
=======
		if child is Control and !(child.name == "Frame"):
			child.mouse_entered.connect(mouse_enter_overdrive.bind(child))
			print(child)
			child.mouse_exited.connect(mouse_exit_overdrive.bind(child))
			
func _process(delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and is_hovering:
		print(hovering)
		print("hovering")
			
>>>>>>> Stashed changes
func _on_player_health_changed(new_health: int) -> void:
	health_bar.value = new_health
	
func mouse_enter_overdrive(selection: Control):
	is_hovering = true
<<<<<<< Updated upstream
=======
	print("ya")
>>>>>>> Stashed changes
	hovering = selection
	
func mouse_exit_overdrive(selection: Control):
	is_hovering = false
	hovering = null

func show_overdrive_menu():
	overdrive.visible = true
	
func _input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F):
		show_overdrive_menu()
		
<<<<<<< Updated upstream
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and is_hovering:
		print(hovering)
=======
>>>>>>> Stashed changes
