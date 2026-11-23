extends Area2D



func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:
	print(body)
	if body.has_method("fall_through"):
		body.fall_through()
