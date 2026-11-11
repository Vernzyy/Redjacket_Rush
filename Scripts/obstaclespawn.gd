extends Marker2D


@onready var main = get_tree().current_scene
@onready var timer = $Timer
@onready var timer2 = $Timer2

func _ready() -> void:
	pass

func _on_timer_timeout() -> void:
	timer.start(randi_range(3, 6))
	var obstacles: Array
	if main.current_level == main.ForestLevel:
		obstacles = [$Treetrunk, $Rocks]
	elif main.current_level == main.DesertLevel:
		obstacles = [$Cactus, $Quicksand]
	else:
		return

	var new_obstacle = obstacles.pick_random().duplicate()
	new_obstacle.visible = true
	main.add_child(new_obstacle)
	new_obstacle.global_position = global_position

func _on_timer_2_timeout() -> void:
	timer2.start(randi_range(3, 5))
	
	var new_enemy = $Enemy.duplicate()
	new_enemy.visible = true
	new_enemy.process_mode = Node.PROCESS_MODE_INHERIT
	main.add_child(new_enemy)
	new_enemy.global_position = global_position
