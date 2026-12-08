extends StaticBody2D

@export var max_health: int = 5
@export var damage: int = 1
@export var impact_fx: PackedScene

var health: int
var dead := false
var damaged_shapes := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()

func _ready() -> void:
	health = max_health
	$Hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	sprite.animation = "stages"
	sprite.stop()
	_update_sprite()

func _on_hurtbox_area_entered(area: Node2D) -> void:
	if "damage" in area:
		take_damage(area.damage)
		return

func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	_update_sprite()
	_update_shapes()
	$AudioStreamPlayer2D.play()
	if health == 0:
		_cactus_die()

func _update_shapes() -> void:
	if damaged_shapes or health > 1 or health == 0:
		return
	damaged_shapes = true
	$CactusCollision.set_deferred("disabled", true)
	$Hurtbox/HurtboxShape.set_deferred("disabled", true)
	$CactusCollisionLow.set_deferred("disabled", false)
	$Hurtbox/HurtboxShapeLow.set_deferred("disabled", false)
	
func _update_sprite() -> void:
	var last_frame := sprite.sprite_frames.get_frame_count("stages") - 1
	var damage_taken := max_health - health
	sprite.frame = clampi(damage_taken * last_frame / (max_health - 1), 0, last_frame)
	
func _cactus_die() -> void:
	if dead:
		return
	dead = true
	hide()
	$CactusCollision.set_deferred("disabled", true)
	$Hurtbox/HurtboxShape.set_deferred("disabled", true)
	$CactusCollisionLow.set_deferred("disabled", true)
	$Hurtbox/HurtboxShapeLow.set_deferred("disabled", true)
	var snd: AudioStreamPlayer2D = $AudioStreamPlayer2D
	if snd.stream:
		await get_tree().create_timer(snd.stream.get_length()).timeout
	queue_free()
