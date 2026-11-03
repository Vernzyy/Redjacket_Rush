extends Marker2D


@onready var obstacle = $Treetrunk
@onready var timer = $Timer


func _on_timer_timeout() -> void:
	timer.start(randi_range(2,6))
	var new_obstacle = obstacle.duplicate()
	new_obstacle.visible = true
	get_tree().current_scene.add_child(new_obstacle)
	new_obstacle.global_position = global_position
