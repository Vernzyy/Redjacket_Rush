extends Marker2D


@onready var main = get_tree().current_scene
@onready var timer = $Timer

func _ready() -> void:
	pass

func _on_timer_timeout() -> void:
	timer.start(randi_range(3,6))
	var obstacles: Array
	if main.forest_loaded:
		obstacles = [$Treetrunk, $Rocks]
	elif main.desert_loaded:
		obstacles = [$Cactus, $Quicksand]
	else:
		return
	
	var new_obstacle = obstacles.pick_random().duplicate()
	new_obstacle.visible = true
	main.add_child(new_obstacle)
	new_obstacle.global_position = global_position
