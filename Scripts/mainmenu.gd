extends Control


@onready var start_button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button = $CenterContainer/VBoxContainer/QuitButton
@onready var help_button = $CenterContainer/VBoxContainer/HelpButton

const HelpMenu = preload("res://Scenes/helpmenu.tscn")

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	help_button.pressed.connect(_on_help_pressed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_help_pressed() -> void:
	add_child(HelpMenu.instantiate())
