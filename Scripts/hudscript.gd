extends CanvasLayer

var coins := 0

@onready var label: Label = $CoinsNumber
@onready var hearts: Array[Node2D] = [$Heart1, $Heart2, $Heart3]

func _ready() -> void:
	Events.coin_collected.connect(_on_coin_collected)
	Events.health_changed.connect(_on_health_changed)
	get_tree().current_scene.level_changed.connect(_on_level_changed)
	_update_label()

func _on_health_changed(health: int) -> void:
	for i in hearts.size():
		hearts[i].visible = i < health

func _on_coin_collected(value: int) -> void:
	coins += value
	_update_label()

func _update_label() -> void:
	label.text = str(coins)

func _on_level_changed(level_name: String) -> void:
	visible = level_name != "fd_cutscene"
