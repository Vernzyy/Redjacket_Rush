extends Sprite2D

var speed := 20.0



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	position.x -= speed * delta
	var cam = get_viewport().get_camera_2d()
	var left_edge = cam.get_screen_center_position().x - 2000.0 if cam else -400.0
	if position.x < left_edge:
		queue_free()
