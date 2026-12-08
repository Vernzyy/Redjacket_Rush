extends CanvasLayer


@onready var label: Label = $CoinsNumber
@onready var hearts: Array[Node2D] = [$Heart1, $Heart2, $Heart3]

func _ready() -> void:
	GameState.coins_changed.connect(_on_coins_changed)
	Events.health_changed.connect(_on_health_changed)
	get_tree().current_scene.level_changed.connect(_on_level_changed)
	_on_coins_changed(GameState.coins)

func _on_health_changed(health: int) -> void:
	for i in hearts.size():
		hearts[i].visible = i < health


func _on_level_changed(level_name: String) -> void:
	visible = level_name != "fd_cutscene"

func _on_coins_changed(coins: int) -> void:
	label.text = str(coins)
