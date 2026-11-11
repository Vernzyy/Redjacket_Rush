extends Area2D

@export var speed: float = 600.0

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta

func _on_body_entered(body: Node2D) -> void:
	# Jos kohteella on "take_damage"- tai "destroy"-funktio, kutsutaan sitä
	if body.has_method("take_damage"):
		body.take_damage(1)
	elif body.has_method("destroy"):
		body.destroy()
	else:
		# Jos kohteella ei ole omaa koodia, tuhotaan se suoraan koodista
		# (toimii jos kaktus tai vihollinen on nimeltään "Enemy" tai "Cactus" tai kuuluu ryhmään)
		if body.is_in_group("destructible") or body.name.begins_with("cactus") or body.name.begins_with("enemy"):
			body.queue_free()
	

	# Tuhotaan luoti itse aina törmäyksessä
	queue_free()
