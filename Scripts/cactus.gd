extends StaticBody2D

@export var damage: int = 1

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _ready() -> void:
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	$AnimatedSprite2D.play("default")

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		$Hurtbox.set_deferred("monitoring", false)
		$AnimatedSprite2D.play("shot")
		await $AnimatedSprite2D.animation_finished
		$CactusCollision.set_deferred("disabled", true)
		hide()
