extends Node2D
@onready var label: Label = $Control/Panel/Label
@onready var control: Control = $Control
@onready var panel: Panel = $Control/Panel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://node_2d.tscn")
