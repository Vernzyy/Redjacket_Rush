extends StaticBody2D

@export var damage: int = 99

func _ready() -> void:
	$AnimatedSprite2D.play("default")

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()
