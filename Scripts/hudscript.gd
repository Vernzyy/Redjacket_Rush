extends CanvasLayer

var coins := 12
var _max := 3
var _health := 3

@onready var label: Label = $CoinsNumber
@onready var hearts: Array[Node2D] = [$Heart1, $Heart2, $Heart3, $Heart4, $Heart5]

func _ready() -> void:
	Events.coin_collected.connect(_on_coin_collected)
	Events.health_changed.connect(_on_health_changed)
	Events.max_hp_changed.connect(_on_max_hp_changed)
	Events.healed.connect(_on_healed)
	get_tree().current_scene.level_changed.connect(_on_level_changed)
	_refresh()
	_update_label()

func _on_health_changed(health: int) -> void:
	_health = health
	_refresh()

func _on_max_hp_changed(new_max: int) -> void:
	_max = new_max
	coins -= 5
	_update_label()
	_refresh()
	
func _on_healed(new_hp: int) -> void:
	_health = new_hp
	coins -= 3
	_refresh()
	_update_label()
	
func _refresh() -> void:
	var shown := mini(_health, _max)
	for i in hearts.size():
		hearts[i].visible = i < shown

func _on_coin_collected(value: int) -> void:
	coins += value
	_update_label()

func _update_label() -> void:
	label.text = str(coins)

func _on_level_changed(level_name: String) -> void:
	visible = level_name != "fd_cutscene"

func _on_main_gun_buffed() -> void:
	coins -= 8
	_update_label()
	
