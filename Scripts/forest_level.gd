extends Node2D


@export var clouds_scene: PackedScene

const CLOUD_DX := 31.0
const CLOUD_DY := -42.0

func _ready():
	for i in 2:
		spawn_cloud(true)

func _on_timer_timeout():
	spawn_cloud(false)
	$Backgroud/Timer.wait_time = randf_range(6.0, 10.0)
	
func spawn_cloud(on_screen: bool):
	var cam = get_viewport().get_camera_2d()
	var half = get_viewport_rect().size / 2.0
	var center = half
	if cam:
		center = cam.get_screen_center_position()
		half = half / cam.zoom
	var factor = randf_range(0.8, 2.0)
	var s = round(7.2 * factor)	
	var target_x
	if on_screen:
		target_x = randf_range(center.x - half.x, center.x + half.x)
	else:
		target_x = center.x + half.x + randf_range(100.0, 600.0)
	var target_y = randf_range(18.0, 148.0)
	var cloud = clouds_scene.instantiate()
	cloud.scale = Vector2(s, s)
	cloud.position.x = target_x - s * CLOUD_DX
	cloud.position.y = target_y - s * CLOUD_DY
	cloud.speed = randf_range(30.0, 40.0) / (factor * factor)
	add_child(cloud)


func _on_cutscene_trigger_body_entered(body: Node2D) -> void:
	print("trigger entered")
	if body.is_in_group("player"):
		emit_signal("fd_cutscene_trigger")
		print("player entered trigger")


func _on_cutscene_trigger_area_entered(area: Area2D) -> void:
	print("trigger entered")
	if area.is_in_group("player"):
		emit_signal("fd_cutscene_trigger")
		print("player entered trigger")
