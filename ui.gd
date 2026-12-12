extends Control
@onready var health_bar: ProgressBar = $CanvasLayer/PlayerUi/HealthBar
@onready var player: CharacterBody2D = $"../Player"
@onready var overdrive: Control = $CanvasLayer/PlayerUi/Overdrive

func _input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F):
		select_overdrive()

func _ready() -> void:
	health_bar.value = player.health
	# update the bar whenever the health changes
	player.health_changed.connect(_on_player_health_changed)
	for child in overdrive:
		if child is Control and !child.name == "Frame":
			child.mouse_entered.connect(hover_overdrive(child.name))

func _on_player_health_changed(new_health: int) -> void:
	health_bar.value = new_health
	
func hover_overdrive():
	

func select_overdrive(number: int):
	
			
