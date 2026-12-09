extends Node

signal coin_collected(value: int)
signal dart_requested
signal health_changed(health: int)
signal healed(new_hp: int)
signal max_hp_changed(new_max: int)
signal restart_pressed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
