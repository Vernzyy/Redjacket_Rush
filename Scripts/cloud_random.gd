extends Sprite2D

var speed := 40.0
 
func _ready():
	position.y = randf_range(320.0, 450.0)
	speed = randf_range(20.0, 60.0)
	var s = randf_range(7.0, 7.5)
	scale = Vector2(s, s)


func _process(delta):
	position.x -= speed * delta
	if position.x < -300:
		queue_free()
