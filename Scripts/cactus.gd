extends StaticBody2D

@export var damage: int = 1

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _ready() -> void:
	$Hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	$AnimatedSprite2D.play("default")
<<<<<<< HEAD
	
func take_damage(amount: int) -> void:
	# Estetään se, että kaktus voi ottaa vahinkoa monta kertaa saman kuoleman aikana
	$Hurtbox.set_deferred("monitoring", false)
	$CactusCollision.set_deferred("disabled", true)
	
	# Soitetaan kuolema-/osuma-animaatio
	$AnimatedSprite2D.play("shot")
	
	# Odotetaan, että animaatio pyörii loppuun asti ennen kuin poistetaan kaktus pelistä
	await $AnimatedSprite2D.animation_finished
	queue_free()
	
func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
=======

func _on_hurtbox_area_entered(area: Node2D) -> void:
	if area.is_in_group("bullet"):
>>>>>>> main
		$Hurtbox.set_deferred("monitoring", false)
		$AnimatedSprite2D.play("shot")
		await $AnimatedSprite2D.animation_finished
		$CactusCollision.set_deferred("disabled", true)
<<<<<<< HEAD
		hide()
		
=======
		queue_free()
>>>>>>> main
