extends Node

signal coins_changed(coins: int)

var coins := 0
var checkpoint_level: PackedScene = null  # null = start of the game
var checkpoint_coins := 0

func _ready() -> void:
	Events.coin_collected.connect(add_coins)

func add_coins(value: int) -> void:
	coins += value
	coins_changed.emit(coins)

func gun_buff_bought() -> void:
	coins -= 8
	coins_changed.emit(coins)

func hp_buff_bought() -> void:
	coins -= 5
	coins_changed.emit(coins)

func heal_bought() -> void:
	coins -= 3
	coins_changed.emit(coins)

func set_checkpoint(level: PackedScene) -> void:
	checkpoint_level = level
	checkpoint_coins = coins

func restore_checkpoint() -> void:
	coins = checkpoint_coins

func reset() -> void:  # call when starting a new game / going back to the main menu
	coins = 0
	checkpoint_level = null
	checkpoint_coins = 0
