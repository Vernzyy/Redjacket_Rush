extends Node

var click_sound := AudioStreamPlayer.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	click_sound.stream = preload("res://Audio/SFX/677861__el_boss__ui-button-click.wav")
	click_sound.volume_db = 10.0
	add_child(click_sound)
	
	get_tree().node_added.connect(_on_node_added)
	_connect_existing_buttons(get_tree().root)

func _connect_existing_buttons(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)
	for child in node.get_children():
		_connect_existing_buttons(child)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)

func _connect_button(button: BaseButton) -> void:
	if not button.pressed.is_connected(_play_click):
		button.pressed.connect(_play_click)

func _play_click() -> void:
	click_sound.play()
