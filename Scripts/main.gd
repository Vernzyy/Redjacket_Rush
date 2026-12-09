extends Node2D


@onready var camera: Camera2D =$Camera
@onready var shop_window = $HUD/ShopUI
@onready var items = $HUD/ShopUI/Items
@onready var gunbuff = $HUD/ShopUI/Items/DMGincrease
@onready var hpbuff = $HUD/ShopUI/Items/HPincrease
@onready var heal = $HUD/ShopUI/Items/HPrestore

@export var dart_spawn_ahead := 1400.0
@export var dart_heights: Array[float] = [560.0, 580.0, 600.0]

var current_scene: Node = null
var current_level: PackedScene = null
var player_in_shop_range: bool = false
var shop_functioning = false
var coins := 0

const Dart = preload("res://Scenes/Obstacles/dart.tscn")
const ForestLevel = preload("res://Scenes/Levels/forest_level.tscn")
const DesertLevel = preload("res://Scenes/Levels/desert_level.tscn")
const PyramidLevel = preload("res://Scenes/Levels/pyramid_level.tscn")
const CityLevel = preload("res://Scenes/Levels/city_level.tscn")
const ForestDesertCutscene = preload("res://Scenes/forest_desert_cutscene.tscn")
const PauseMenu = preload("res://Scenes/PauseMenu.tscn")
const HelpMenu = preload("res://Scenes/helpmenu.tscn")
const LEVELS := {
	"desert_debug"		: DesertLevel,
	"forest_debug"		: ForestLevel,
	"pyramid_debug"		: PyramidLevel,
	"city_debug"		: CityLevel,
	"fd_cutscene_debug"	: ForestDesertCutscene,
}
const LEVEL_NAMES := {
	ForestLevel			: "forest",
	DesertLevel			: "desert",
	PyramidLevel		: "pyramid",
	CityLevel			: "city",
	ForestDesertCutscene: "fd_cutscene"
}

signal level_changed(level_name: String)
signal gun_buffed
signal healed
signal hp_buffed


func _ready() -> void:
	gun_buffed.connect(GameState.gun_buff_bought)
	hp_buffed.connect(GameState.hp_buff_bought)
	healed.connect(GameState.heal_bought)
	Events.coin_collected.connect(_on_coin_collected)
	camera.level_timer_finished.connect(_on_level_timer_finished)
	switch_to(GameState.checkpoint_level if GameState.checkpoint_level else ForestLevel)
	Events.dart_requested.connect(_on_dart_requested)
	if shop_window:
		shop_window.visible = false
		items.hide()
		shop_functioning = false
	$DeathScreen/GameOverText.visible = false
	$DeathScreen/RestartButton.visible = false
	$DeathScreen/QuitButton.visible = false

func _process(_delta):
	for action in LEVELS:
		if Input.is_action_just_pressed(action):
			switch_to(LEVELS[action])
			break
	if Input.is_action_just_pressed("interact"):
		print("E painettu | alueella: ", player_in_shop_range, " | window: ", shop_window)
	if player_in_shop_range and Input.is_action_just_pressed("interact") and shop_window:
		shop_window.visible = not shop_window.visible
		shop_functioning = true
		items.show()
	if not shop_window.visible:
		items.hide()
		shop_functioning = false
	if Input.is_action_just_pressed("pause"):
		_on_quit_button_pressed()

var current_level_name := ""

func switch_to(level: PackedScene, force := false) -> void:
	if level == current_level and not force:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.can_fall = false
	if current_scene:
		remove_child(current_scene)
		current_scene.queue_free()
	current_level = level
	current_level_name = LEVEL_NAMES[level]
	if level != ForestDesertCutscene:  # cutscene isn't a place you can die in
		GameState.set_checkpoint(level)
	current_scene = level.instantiate()
	add_child(current_scene)
	if current_scene.has_signal("pyramid_arrived"):
		current_scene.pyramid_arrived.connect(_on_pyramid_arrived)
	if current_scene.has_signal("exit_arrived"):
		current_scene.exit_arrived.connect(_on_exit_arrived)
	if current_scene.has_signal("load_point_reached_d"):
		current_scene.load_point_reached_d.connect(_on_load_point_reached_d)
	if current_scene.has_signal("load_point_reached_p"):
		current_scene.load_point_reached_p.connect(_on_load_point_reached_p)
	if current_scene.has_signal("fd_cutscene_trigger"):
		current_scene.fd_cutscene_trigger.connect(_on_fd_cutscene_trigger)
	if current_scene.has_signal("cutscene_finished"):
		current_scene.cutscene_finished.connect(_on_cutscene_finished)
		_enter_cutscene()
	if current_scene.has_signal("shop_range_changed"):
		current_scene.shop_range_changed.connect(_on_shop_range_changed)
	if player:
		player.restore_collision()
		var spawn := current_scene.get_node_or_null("PlayerSpawn")
		if spawn:
			player.global_position = spawn.global_position
			player.velocity = Vector2.ZERO

	level_changed.emit(LEVEL_NAMES[level])
	if player:
		await get_tree().physics_frame
		await get_tree().physics_frame
		player.can_fall = true
	level_changed.emit(current_level_name)

func _enter_cutscene() -> void:
	camera.stop_scrolling()
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
	var cut_cam := current_scene.get_node_or_null("%CutsceneCamera") as Camera2D
	if cut_cam:
		cut_cam.make_current()
		
func _on_cutscene_finished() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.visible = true
		player.process_mode = Node.PROCESS_MODE_INHERIT
	camera.make_current()
	switch_to.call_deferred(DesertLevel)

func _on_level_timer_finished() -> void:
	if current_scene.has_method("on_level_timer_finished"):
		current_scene.on_level_timer_finished()
	else:
		camera.stop_scrolling()

func _on_pyramid_arrived() -> void:
	camera.stop_scrolling()
	current_scene.open_door()

func _on_exit_arrived() -> void:
	camera.stop_scrolling()

func _on_load_point_reached_d() -> void:
	switch_to.call_deferred(PyramidLevel)

func _on_load_point_reached_p() -> void:
	switch_to.call_deferred(CityLevel)
	$Player.global_position.y -= 40

func _on_fd_cutscene_trigger() -> void:
	switch_to.call_deferred(ForestDesertCutscene)

func _on_player_died() -> void:
	$DeathScreen/GameOverText.visible = true
	$DeathScreen/RestartButton.visible = true
	$DeathScreen/QuitButton.visible = true
	get_tree().paused = true

func _on_dart_requested() -> void:
	_spawn_dart.call_deferred()

func _spawn_dart() -> void:
	var cam := get_viewport().get_camera_2d()
	var dart := Dart.instantiate()
	dart.global_position = Vector2(cam.global_position.x + dart_spawn_ahead, dart_heights.pick_random())
	current_scene.add_child(dart)

func _on_shop_range_changed(in_range: bool) -> void:
	player_in_shop_range = in_range
	if not in_range and shop_window:
		shop_window.visible = false
		items.hide()
		shop_functioning = false

func _on_shop_area_body_entered(body: Node2D) -> void:
	print("ShopArea body_entered: ", body.name)
	if body.name == "Player" or body.is_in_group("player"):
		player_in_shop_range = true

func _on_shop_area_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_shop_range = false
		if shop_window:
			shop_window.visible = false
			items.hide()
			shop_functioning = false

func _on_restart_button_pressed() -> void:
	Events.restart_pressed.emit()
	GameState.restore_checkpoint()
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_game_over_quit_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/mainmenu.tscn")
	GameState.reset()
	
func _on_quit_button_pressed() -> void:
	get_tree().paused = true
	add_child(PauseMenu.instantiate())
	
func _on_help_button_pressed() -> void:
	get_tree().paused = true
	add_child(HelpMenu.instantiate())

func _on_gunbuff_button_down() -> void:
	if shop_functioning and GameState.coins >= 8:
		gunbuff.disabled = true
		gun_buffed.emit()
		$Player.increase_bullet_damage()

func _on_hpbuff_button_down() -> void:
	if shop_functioning and GameState.coins >= 5:
		hpbuff.disabled = true
		$Player.max_health += 1
		Events.max_hp_changed.emit($Player.max_health)
		hp_buffed.emit()
		

func _on_heal_button_down() -> void:
	if shop_functioning and GameState.coins >= 3 and $Player.health != $Player.max_health:
		heal.disabled = true
		$Player.health = mini($Player.health + 2, $Player.max_health)
		Events.healed.emit($Player.health)
		healed.emit()

func _on_coin_collected(value: int) -> void:
	print(coins)


func _on_level_changed(level_name: String) -> void:
	hpbuff.disabled = false
	heal.disabled = false
