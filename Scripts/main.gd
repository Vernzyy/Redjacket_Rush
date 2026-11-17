extends Node2D

signal level_changed(level_name: String)

const ForestLevel = preload("res://Scenes/Levels/forest_level.tscn")
const DesertLevel = preload("res://Scenes/Levels/desert_level.tscn")
const CityLevel = preload("res://Scenes/Levels/city_level.tscn")
const PyramidLevel = preload("res://Scenes/Levels/pyramid_level.tscn")

const LEVELS := {
	"desert_debug": DesertLevel,
	"forest_debug": ForestLevel,
	"pyramid_debug": PyramidLevel,
	"city_debug": CityLevel,
}

const LEVEL_NAMES := {
	ForestLevel: "forest",
	DesertLevel: "desert",
	CityLevel: "city",
	PyramidLevel: "pyramid",
}

var current_scene: Node = null
var current_level: PackedScene = null

func _ready() -> void:
	switch_to(ForestLevel)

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
	level_changed.emit(LEVEL_NAMES[level])

func _on_player_died() -> void:
	$Camera/GameOverText.visible = true
