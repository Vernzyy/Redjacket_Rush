extends Node2D

const ForestLevel = preload("res://Scenes/forest_level.tscn")
const DesertLevel = preload("res://Scenes/desert_level.tscn")
# Called when the node enters the scene tree for the first time.
var forest_instance = ForestLevel.instantiate()
var forest_loaded: bool = false
var desert_instance = DesertLevel.instantiate()
var desert_loaded: bool = false 

func _ready() -> void:
	add_child(forest_instance)
	forest_loaded = true

func _process(_delta):
	if not desert_loaded and Input.is_action_just_pressed("desert_debug"):
		desert_loaded = true
		forest_loaded = false
		remove_child(forest_instance)
		add_child(desert_instance)
	elif not forest_loaded and Input.is_action_just_pressed("forest_debug"):
		forest_loaded = true
		desert_loaded = false
		remove_child(desert_instance)
		add_child(forest_instance)
