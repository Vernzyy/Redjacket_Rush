extends Node2D

@export var enemy_frames: SpriteFrames
signal shop_range_changed(in_range: bool)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_shop_area_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(true)
		$Sprite2D/InteractHint.visible = true

func _on_shop_area_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(false)
		$Sprite2D/InteractHint.visible = false
