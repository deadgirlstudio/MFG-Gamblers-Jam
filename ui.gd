extends Control
@onready var health_bar: ProgressBar = $CanvasLayer/PlayerUi/HealthBar
@onready var player: CharacterBody2D = $"../Player"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	update_health_bar()
	
func update_health_bar():
	health_bar.value = player.health
