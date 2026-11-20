extends CanvasLayer

var coins := 0

@onready var label: Label = $CoinsNumber

func _ready() -> void:
	Events.coin_collected.connect(_on_coin_collected)
	_update_label()

func _on_coin_collected(value: int) -> void:
	coins += value
	_update_label()

func _update_label() -> void:
	label.text = str(coins)
