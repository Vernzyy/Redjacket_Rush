extends Node2D

signal exit_arrived
signal load_point_reached_p
signal shop_range_changed(in_range: bool)

@export var stop_offset := 660.0
@export var exit_spawn_distance := 1600.0

var watching := false

@onready var exit: Node2D = $Background/Transition
@onready var load_point: Area2D = $Background/Transition/Loadpoint

@export var enemy_frames: SpriteFrames
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_point.monitoring = false
	load_point.body_entered.connect(_on_load_point_body_entered)


func _process(delta: float) -> void:
	if not watching:
		return
	var cam := get_viewport().get_camera_2d()
	if exit.global_position.x <= cam.global_position.x + stop_offset:
		watching = false
		exit_arrived.emit()

func show_exit () -> void:
	var cam := get_viewport().get_camera_2d()
	var current_distance := exit.global_position.x - cam.global_position.x
	exit.position.x += exit_spawn_distance - current_distance
	exit.visible = true
	watching = true
	load_point.monitoring = true

func _on_load_point_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		load_point.set_deferred("monitoring", false)
		load_point_reached_p.emit()

func on_level_timer_finished() -> void:
	show_exit()
	
func _on_shop_area_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(true)
		$Sprite2D/InteractHint.visible = true

func _on_shop_area_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		shop_range_changed.emit(false)
		$Sprite2D/InteractHint.visible = false
