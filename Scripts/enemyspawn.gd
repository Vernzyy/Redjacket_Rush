extends Marker2D

@onready var main = get_tree().current_scene
@onready var timer = $EnemyTimer
@onready var leveltimer = $"../LevelTimer"
@export var enemy_scene: PackedScene

@export var forest_frames: SpriteFrames
@export var desert_frames: SpriteFrames
@export var pyramid_frames: SpriteFrames
@export var city_frames: SpriteFrames

var levelstarted = false

func _ready() -> void:
	leveltimer.timeout.connect(_on_level_ended)

func _get_frames() -> SpriteFrames:
	match main.LEVEL_NAMES.get(main.current_level, ""):
		"forest":
			return forest_frames
		"desert":
			return desert_frames
		"pyramid":
			return pyramid_frames
		"city":
			return city_frames
	return null

func _on_enemy_timer_timeout() -> void:
	if not levelstarted:
		return
	timer.start(randi_range(3, 5))
	var new_enemy = enemy_scene.instantiate()
	var frames := _get_frames()
	if frames:
		new_enemy.get_node("AnimatedSprite2D").sprite_frames = frames
	new_enemy.visible = true
	new_enemy.process_mode = Node.PROCESS_MODE_INHERIT
	main.add_child(new_enemy)
	new_enemy.global_position = global_position
	main.level_changed.connect(new_enemy._on_main_level_changed)
	print ("Enemy spawned")

func _on_start_camera_body_entered(body: Node2D) -> void:
	if levelstarted:
		return
	levelstarted = true
	timer.start(randi_range(3, 5))

func _on_level_ended() -> void:
	levelstarted = false
	timer.stop()

func _on_main_level_changed(level_name: String) -> void:
	levelstarted = false
	timer.stop()
