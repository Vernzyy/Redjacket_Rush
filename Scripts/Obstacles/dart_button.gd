extends StaticBody2D

signal dart
@onready var detector: Area2D = $Detector
var triggered := false

func _ready() -> void:
	$AnimatedSprite2D.play("static")
	detector.body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	if triggered:
		return
	triggered = true
	Events.dart_requested.emit()
	$AnimatedSprite2D.play("default")
	$AudioStreamPlayer2D.play()
	
