extends Marker2D


@onready var main = get_tree().current_scene
@onready var timer = $EnemyTimer
@onready var leveltimer = $"../LevelTimer"

var levelstarted = false

func _ready() -> void:
	pass

func _on_timer_2_timeout() -> void:
	if levelstarted == true:
		timer.start(randi_range(3, 5))
		var new_enemy = $Enemy.duplicate()
		new_enemy.visible = true
		new_enemy.process_mode = Node.PROCESS_MODE_INHERIT
		main.add_child(new_enemy)
		new_enemy.global_position = global_position
		await leveltimer.timeout
		timer.stop()

func _on_start_camera_body_entered(body: Node2D) -> void:
	levelstarted = true

func _on_main_level_changed(level_name: String) -> void:
	levelstarted = false
