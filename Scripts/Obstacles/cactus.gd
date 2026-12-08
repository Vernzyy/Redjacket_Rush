extends StaticBody2D

@export var health: int = 3
@export var damage: int = 1

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _ready() -> void:
	$Hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	$AnimatedSprite2D.play("default")

func _on_hurtbox_area_entered(area: Node2D) -> void:
	if area.is_in_group("bullet"):
		$Hurtbox.set_deferred("monitoring", false)
		$CactusCollision.set_deferred("disabled", true)
		$AudioStreamPlayer2D.play()
		$AnimatedSprite2D.play("shot")
		await $AnimatedSprite2D.animation_finished
		
		# Jos ääni soi vielä animaation jälkeen, piilotetaan kaktus ja odotetaan loppuun
		if $AudioStreamPlayer2D.playing:
			$AnimatedSprite2D.hide()
			await $AudioStreamPlayer2D.finished
			
		queue_free()
