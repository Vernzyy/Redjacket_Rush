extends Node2D

signal cutscene_finished
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("cutscene_animation")
	$StaticBody2D/AnimatedSprite2D.play("walk")

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	cutscene_finished.emit()


func _on_timer_timeout() -> void:
	$AudioStreamPlayer2D.stop()
	$AudioStreamPlayer2D2.play()
