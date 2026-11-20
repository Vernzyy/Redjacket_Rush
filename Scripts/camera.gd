extends Camera2D

signal level_timer_finished
signal scrolling_started

@export var SCROLL_SPEED := 100.0

var startcamera = false

func _process(delta: float) -> void:
	if startcamera == true:
		position.x += SCROLL_SPEED * delta


func _on_start_camera_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		startcamera = true
		scrolling_started.emit()
		$LevelTimer.start()

func _on_timer_2_timeout() -> void:
	print("level timer fired")
	level_timer_finished.emit()


func _on_main_level_changed(level_name: String) -> void:
	stop_scrolling()
	position.x = 0
	$LevelTimer.stop()

func restart_level_timer() -> void:
	$LevelTimer.stop()
	$LevelTimer.start()

func stop_scrolling() -> void:
	startcamera = false
