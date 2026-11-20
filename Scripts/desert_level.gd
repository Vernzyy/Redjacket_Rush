extends Node2D

signal pyramid_arrived
signal load_point_reached

@export var stop_offset := 560.0
@export var pyramid_spawn_distance := 1500.0

var watching := false

@onready var pyramid: Node2D = $Background/Transition
@onready var door: AnimatedSprite2D = $Background/Transition/AnimatedSprite2D
@onready var load_point: Area2D = $Background/Transition/Loadpoint

func _ready() -> void:
	load_point.monitoring = false
	load_point.body_entered.connect(_on_load_point_body_entered)

func _process(_delta: float) -> void:
	if not watching:
		return
	var cam := get_viewport().get_camera_2d()
	print("door distance: ", door.global_position.x - cam.global_position.x)
	if door.global_position.x <= cam.global_position.x + stop_offset:
		watching = false
		pyramid_arrived.emit()
	
	var p := get_tree().get_first_node_in_group("player")
	if p:
		print("player x: ", p.global_position.x, "  load point x: ", load_point.global_position.x)
		
func show_pyramid () -> void:
	print("show_pyramid called")
	var cam := get_viewport().get_camera_2d()
	var current_distance := door.global_position.x - cam.global_position.x
	pyramid.position.x += pyramid_spawn_distance - current_distance
	pyramid.visible = true
	watching = true
	
func open_door() -> void:
	door.play("default")
	await door.animation_finished
	print("door finished, enabling load point at x: ", load_point.global_position.x)
	load_point.monitoring = true
	
func _on_load_point_body_entered(body: Node2D) -> void:
	print("load point touched by: ", body.name)
	if body.is_in_group("player"):
		load_point.set_deferred("monitoring", false)
		load_point_reached.emit()

func on_level_timer_finished() -> void:
	show_pyramid()
	
