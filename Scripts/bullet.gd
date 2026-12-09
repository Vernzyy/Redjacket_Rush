extends Area2D

const DEFAULT_FX: PackedScene = preload("res://Scenes/Obstacles/impact_effects.tscn")

@onready var obstacle_detector: Area2D = $ObstacleDetector
@onready var hit_sound: AudioStreamPlayer2D = $HitSound
@export var speed: float = 600.0
var direction := 1
var damage := 1
var hit := false

func _ready() -> void:
	Events.restart_pressed.connect(_on_restart_pressed)
	area_entered.connect(_on_area_entered)
	obstacle_detector.body_entered.connect(_on_obstacle_hit)
	obstacle_detector.area_entered.connect(_on_obstacle_hit)

func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta

func _get_fx_scene(other: Node) -> PackedScene:
	for n in [other, other.get_parent()]:
		if n and "impact_fx" in n and n.impact_fx:
			return n.impact_fx
	return DEFAULT_FX

func _on_restart_pressed() -> void:
	queue_free()

func _spawn_impact(other: Node) -> void:
	var fx := _get_fx_scene(other).instantiate()
	fx.global_position = global_position
	if other.is_in_group("player"):
		fx.scale.x *= -1
	get_parent().add_child.call_deferred(fx)
	
func _is_in_group_or_parent(group: String, other: Node) -> bool:
	for n in [other, other.get_parent()]:
		if n and n.is_in_group(group):
			return true
	return false

func _play_hit_sound(other: Node) -> bool:
	if not _is_in_group_or_parent("bullet_sound", other):
		return false
	hit_sound.play()
	return true

func _on_obstacle_hit(other: Node) -> void:
	if hit:
		return
	hit = true
	_spawn_impact(other)
	hide()
	set_process(false)
	set_physics_process(false)
	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)
	obstacle_detector.set_deferred("monitoring", false)
	if _play_hit_sound(other):
		await hit_sound.finished
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if hit:
		return
	hit = true
	_spawn_impact(area)
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if hit:
		return
	queue_free()
