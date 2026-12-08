extends StaticBody2D

@export var impact_fx: PackedScene

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	$AnimatedSprite2D2.play("default")

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 2000:
		queue_free()
