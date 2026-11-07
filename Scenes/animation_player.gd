extends AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("cutscene")

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "cutscene":
		fade_to_black()

func fade_to_black() -> void:
	# 1. Create a CanvasLayer to render on top of the screen
	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)
	
	# 2. Create a solid black ColorRect overlay
	var rect := ColorRect.new()
	rect.color = Color.BLACK
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0  # Start fully transparent
	
	# 3. Stretch the overlay to cover the whole screen
	rect.anchors_preset = Control.PRESET_FULL_RECT
	canvas_layer.add_child(rect)
	
	# 4. Animate the alpha transparency from 0.0 to 1.0 over 1 second
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 1.0, 1.0)
	
	# 5. Wait for the fade to finish before proceeding
	await tween.finished
