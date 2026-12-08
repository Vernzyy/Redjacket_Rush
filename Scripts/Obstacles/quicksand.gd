extends StaticBody2D

@export var slow_factor := 0.4
@export var damage := 1
@export var damage_interval := 1.0
@export var sink_depth := 12.0
@export var sink_time := 2.0
@export var rise_time := 0.25

var _player: Node = null
var _timer: Timer

@onready var hurtbox: Area2D = $Hurtbox

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	_timer = Timer.new()
	_timer.wait_time = damage_interval
	_timer.one_shot = false
	_timer.timeout.connect(_on_damage_tick)
	add_child(_timer)
	hurtbox.body_entered.connect(_on_body_entered)
	hurtbox.body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player = body
	_player.speed_multiplier = slow_factor
	_player.set_sink(sink_depth, sink_time)
	_timer.start()
	
func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_release()
	
func _on_damage_tick() -> void:
	if _player and _player.health > 0:
		_player.take_damage(damage)

func _release() -> void:
	_timer.stop()
	if is_instance_valid(_player):
		_player.speed_multiplier = 1.0
		_player.set_sink(0.0, rise_time)
	_player = null

func _exit_tree() -> void:
	_release()
