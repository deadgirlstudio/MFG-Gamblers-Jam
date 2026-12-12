extends Node

@export var time: float = 1.0 
@onready var realtime_timer: Timer = $realtime_timer

func _ready() -> void:
	var now = Time.get_time_dict_from_system()
	time = (now.hour * 60 + now.minute) /4 + 1
	print(time)
	get_tree().set_group("sky", "rotation_degrees", time)

func _process(delta: float) -> void:
	pass


func _on_realtime_timer_timeout() -> void:
	var now = Time.get_time_dict_from_system()
	time = (now.hour * 60 + now.minute) /4 + 1
	print(time)
	get_tree().set_group("sky", "rotation_degrees", time)
