extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)


func _on_main_level_changed(level_name: String) -> void:
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
