extends Camera2D


@export var SCROLL_SPEED := 100.0


func _process(delta: float) -> void:
	position.x += SCROLL_SPEED * delta
