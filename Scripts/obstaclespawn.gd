extends Marker2D


@onready var main = get_tree().current_scene
@onready var timer = $Timer
@onready var timer2 = $Timer2

func _ready() -> void:
	pass
	
const CACTUS_SCENE = preload("res://Scenes/cactus.tscn")

func _on_timer_timeout() -> void:
	timer.start(randi_range(3, 6))
	
	# Tarkistetaan taso ja luodaan este sen mukaan
	if main.current_level == main.ForestLevel:
		# Voit lisätä puun rungolle tai kivelle oman .tscn-tiedoston myöhemmin samalla tavalla
		return
	elif main.current_level == main.DesertLevel:
		var new_cactus = CACTUS_SCENE.instantiate()
		get_tree().current_scene.add_child(new_cactus)
		new_cactus.global_position = global_position

func _on_timer_2_timeout() -> void:
	timer2.start(randi_range(3, 5))
	
	var new_enemy = $Enemy.duplicate()
	new_enemy.visible = true
	new_enemy.process_mode = Node.PROCESS_MODE_INHERIT
	main.add_child(new_enemy)
	new_enemy.global_position = global_position
