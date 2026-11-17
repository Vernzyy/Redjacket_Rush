extends Camera2D


@export var SCROLL_SPEED := 100.0

var startcamera = false

func _process(delta: float) -> void:
	if startcamera == true:
		position.x += SCROLL_SPEED * delta


func _on_start_camera_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		startcamera = true
		$LevelTimer.start()

func _on_timer_2_timeout() -> void:
	startcamera = false


func _on_main_level_changed(level_name: String) -> void:
	startcamera = false
	position.x = 0
