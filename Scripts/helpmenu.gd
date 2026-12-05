extends CanvasLayer


@onready var resume_button = $CenterContainer/ResumeButton

func _ready() -> void:
	resume_button.pressed.connect(_on_resume_pressed)

func _on_resume_pressed() -> void:
	print("resume pressed")
	get_tree().paused = false
	queue_free()
