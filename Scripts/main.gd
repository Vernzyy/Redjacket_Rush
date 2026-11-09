extends Node2D

const ForestLevel = preload("res://Scenes/forest_level.tscn")
const DesertLevel = preload("res://Scenes/desert_level.tscn")
const CityLevel = preload("res://Scenes/city_level.tscn")

var forest_instance = ForestLevel.instantiate()
var forest_loaded: bool = false
var desert_instance = DesertLevel.instantiate()
var desert_loaded: bool = false 
var city_instance = CityLevel.instantiate()
var city_loaded: bool = false 

func _ready() -> void:
	add_child(forest_instance)
	forest_loaded = true

func _process(_delta):
	if not desert_loaded and Input.is_action_just_pressed("desert_debug"):
		desert_loaded = true
		forest_loaded = false
		city_loaded = false
		remove_child(forest_instance)
		remove_child(city_instance)
		add_child(desert_instance)
	elif not forest_loaded and Input.is_action_just_pressed("forest_debug"):
		forest_loaded = true
		desert_loaded = false
		city_loaded = false
		remove_child(desert_instance)
		remove_child(city_instance)
		add_child(forest_instance)
	elif not city_loaded and Input.is_action_just_pressed("city_debug"):
		forest_loaded = false
		desert_loaded = false
		city_loaded = true
		remove_child(desert_instance)
		remove_child(forest_instance)
		add_child(city_instance)
