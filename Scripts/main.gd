extends Node2D


@onready var camera: Camera2D =$Camera

@export var dart_spawn_ahead := 1400.0
@export var dart_min_y := 540.0
@export var dart_max_y := 600.0

var current_scene: Node = null
var current_level: PackedScene = null
var spawner: Node = null

const Dart = preload("res://Scenes/Obstacles/dart.tscn")
const CoinSpawner = preload("res://Scenes/coin_spawner.tscn")
const ForestLevel = preload("res://Scenes/Levels/forest_level.tscn")
const DesertLevel = preload("res://Scenes/Levels/desert_level.tscn")
const CityLevel = preload("res://Scenes/Levels/city_level.tscn")
const PyramidLevel = preload("res://Scenes/Levels/pyramid_level.tscn")
const ForestDesertCutscene = preload("res://Scenes/forest_desert_cutscene.tscn")
const LEVELS := {
	"desert_debug"		: DesertLevel,
	"forest_debug"		: ForestLevel,
	"pyramid_debug"		: PyramidLevel,
	"city_debug"		: CityLevel,
	"fd_cutscene_debug"	: ForestDesertCutscene,
}
const LEVEL_NAMES := {
	ForestLevel			: "forest",
	DesertLevel			: "desert",
	CityLevel			: "city",
	PyramidLevel		: "pyramid",
	ForestDesertCutscene: "fd_cutscene"
}

signal level_changed(level_name: String)

func _ready() -> void:
	camera.scrolling_started.connect(_on_scrolling_started)
	camera.level_timer_finished.connect(_on_level_timer_finished)
	switch_to(ForestLevel)
	get_tree().paused = true
	Events.dart_requested.connect(_on_dart_requested)

func _process(_delta):
	for action in LEVELS:
		if Input.is_action_just_pressed(action):
			switch_to(LEVELS[action])
			break

func switch_to(level: PackedScene) -> void:
	if level == current_level:
		return
	if current_scene:
		current_scene.queue_free()
	current_scene = level.instantiate()
	current_level = level
	add_child(current_scene)
	
	spawner = CoinSpawner.instantiate()
	current_scene.add_child(spawner)
	
	if current_scene.has_signal("pyramid_arrived"):
		current_scene.pyramid_arrived.connect(_on_pyramid_arrived)
	if current_scene.has_signal("load_point_reached"):
		current_scene.load_point_reached.connect(_on_load_point_reached)
	
	if current_scene.has_signal("fd_cutscene_trigger"):
		current_scene.fd_cutscene_trigger.connect(_on_fd_cutscene_trigger)
	
	level_changed.emit(LEVEL_NAMES[level])

func _on_scrolling_started() -> void:
	if spawner:
		spawner.start()

func _on_level_timer_finished() -> void:
	if spawner:
		spawner.stop()
	if current_scene.has_method("on_level_timer_finished"):
		current_scene.on_level_timer_finished()
	else:
		camera.stop_scrolling()

func _on_pyramid_arrived() -> void:
	camera.stop_scrolling()
	current_scene.open_door()

func _on_load_point_reached() -> void:
	switch_to.call_deferred(PyramidLevel)

func _on_fd_cutscene_trigger() -> void:
	switch_to.call_deferred(ForestDesertCutscene)

func _on_player_died() -> void:
	$Camera/GameOverText.visible = true

func _on_button_pressed() -> void:
	get_tree().paused = false
	$HUD/Button.visible = false

func _on_dart_requested() -> void:
	_spawn_dart.call_deferred()
	print("trying to spawn dart")

func _spawn_dart() -> void:
	print("dart spawned")
	var cam := get_viewport().get_camera_2d()
	var dart := Dart.instantiate()
	dart.global_position = Vector2(cam.global_position.x + dart_spawn_ahead, randf_range(dart_min_y, dart_max_y))
	current_scene.add_child(dart)
	
