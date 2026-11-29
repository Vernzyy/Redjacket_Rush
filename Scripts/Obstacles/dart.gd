extends StaticBody2D

@export var speed := 800
@onready var hurtbox: Area2D = $Hurtbox

func _ready() -> void:
	hurtbox.body_entered.connect(_on_body_entered)
	hurtbox.area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	position.x -= speed * delta

	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 1000:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	print("arrow hitbox hit")
	queue_free()

func _on_area_entered(_area: Node2D) -> void:
	if _area.get_parent() == self:
		return
	print("arrow hitbox hit")
	queue_free()
