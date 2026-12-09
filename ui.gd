extends Control
@onready var health_bar: ProgressBar = $CanvasLayer/PlayerUi/HealthBar
@onready var player: CharacterBody2D = $"../Player"


func _ready() -> void:
	health_bar.value = player.health
	# only update the bar when the health actually changes, instead of every frame
	player.health_changed.connect(_on_player_health_changed)

func _on_player_health_changed(new_health: int) -> void:
	health_bar.value = new_health
