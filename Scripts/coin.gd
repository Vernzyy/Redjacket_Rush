extends Area2D

@export var value := 1

var collected := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	print(body.name)
	if collected:
		return
	if body.is_in_group("player"):
		$Sprite2D.hide()
		$AnimatedSprite2D.show()
		$AnimatedSprite2D.play()
		collected = true
		Events.coin_collected.emit(value)
		await $AnimatedSprite2D.animation_finished
		queue_free()
