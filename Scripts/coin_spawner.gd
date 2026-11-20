extends Node2D

const COIN = preload("res://Scenes/coin.tscn")

@export var spawn_ahead := 1400.0
@export var min_y := 480.0
@export var max_y := 620.0

@onready var timer: Timer =$Timer

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	
func start() -> void:
	timer.start(randf_range(1.0, 4.0))

func stop() -> void:
	timer.stop()

func _spawn_coin() -> void:
	var cam := get_viewport().get_camera_2d()
	var coin := COIN.instantiate()
	coin.global_position = Vector2(cam.global_position.x + spawn_ahead, randf_range(min_y, max_y))
	get_parent().add_child(coin)

func _on_timer_timeout() -> void:
	_spawn_coin()
	timer.start(randf_range(3.0, 8.0))
