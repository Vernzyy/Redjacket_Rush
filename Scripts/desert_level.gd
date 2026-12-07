extends Node2D

signal pyramid_arrived
signal load_point_reached_d
signal shop_range_changed(in_range: bool)

@export var enemy_frames: SpriteFrames
@export var stop_offset := 560.0
@export var pyramid_spawn_distance := 1500.0

var watching := false

@onready var pyramid: Node2D = $Background/Transition
@onready var door: AnimatedSprite2D = $Background/Transition/AnimatedSprite2D
@onready var load_point: Area2D = $Background/Transition/Loadpoint
@onready var blocker: StaticBody2D = $Background/Transition/Blocker
@onready var blocker_shape: CollisionShape2D = $Background/Transition/Blocker/CollisionShape2D

func _ready() -> void:
	load_point.monitoring = false
	load_point.body_entered.connect(_on_load_point_body_entered)
	blocker_shape.set_deferred("disabled", true)

func _process(_delta: float) -> void:
	if not watching:
		return
	var cam := get_viewport().get_camera_2d()
	if door.global_position.x <= cam.global_position.x + stop_offset:
		watching = false
		pyramid_arrived.emit()

func show_pyramid () -> void:
	print("show_pyramid called")
	var cam := get_viewport().get_camera_2d()
	var current_distance := door.global_position.x - cam.global_position.x
	pyramid.position.x += pyramid_spawn_distance - current_distance
	pyramid.visible = true
	watching = true
	blocker_shape.set_deferred("disabled", false)
	
func open_door() -> void:
	door.play("default")
	await door.animation_finished
	blocker_shape.set_deferred("disabled", true)
	load_point.monitoring = true
	
func _on_load_point_body_entered(body: Node2D) -> void:
	print("load point touched by: ", body.name)
	if body.is_in_group("player"):
		load_point.set_deferred("monitoring", false)
		load_point_reached_d.emit()

func on_level_timer_finished() -> void:
	show_pyramid()
	
func _on_shop_area_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(true)
		$Sprite2D/InteractHint.visible = true

func _on_shop_area_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(false)
		$Sprite2D/InteractHint.visible = false
	
