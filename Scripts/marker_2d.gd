extends Marker2D

@onready var obstacle = $Treetrunk

func _on_timer_timeout() -> void:
	var new_obstacle = obstacle.duplicate()
	new_obstacle.visible = true
	get_tree().current_scene.add_child(new_obstacle)
	new_obstacle.global_position = global_position
