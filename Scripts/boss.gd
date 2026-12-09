extends CharacterBody2D


@export var bullet_scene: PackedScene
@export var max_health: int = 3
@export var contact_damage: int = 2

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox
@onready var hurt_sound = $HurtSound

var facing := -1
var health: int
var can_jump := true
var dead := false
var _flash_tween: Tween

const SPEED = 160
const JUMP_VELOCITY = -600
const JUMP_COOLDOWN := 2.0

signal health_changed(new_health: int)
signal enemy_died
signal boss_died

func _ready() -> void:
	$SpawnTimer.start()
	_apply_skin()
	process_mode = Node.PROCESS_MODE_DISABLED
	$AnimatedSprite2D.play("walk")
	$Stomping.play()
	health = max_health
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	$JumpCooldown.timeout.connect(_on_jump_cooldown_timeout)
	$ShooterTimer.timeout.connect(_on_shoot_timer_timeout)
	$ShooterTimer.start()

func _apply_skin() -> void:
	var node := get_parent()
	while node:
		if "enemy_frames" in node and node.enemy_frames:
			$AnimatedSprite2D.sprite_frames = node.enemy_frames
			return
		node = node.get_parent()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = -1 * SPEED
	move_and_slide()
	
func _on_hitbox_body_entered(body: Node2D) -> void:
	_try_jump()

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()
	
func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health)
	flash_red()
	if hurt_sound:
		hurt_sound.play()
	if health == 0:
		enemy_die()
		
func flash_red() -> void:
	if _flash_tween:
		_flash_tween.kill()
	var sprite := $AnimatedSprite2D
	sprite.modulate = Color(1, 0.2, 0.2)
	_flash_tween = create_tween()
	_flash_tween.tween_interval(0.15)
	_flash_tween.tween_property(sprite, "modulate", Color.WHITE, 0.0)

func enemy_die() -> void:
	if dead:
		return
	dead = true
	enemy_died.emit()
	boss_died.emit()
	print("Enemy dead")
	hide()
	set_physics_process(false)
	$ShooterTimer.stop()
	$JumpCooldown.stop()
	$CollisionShape2D.set_deferred("disabled", true)
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	if hurt_sound and hurt_sound.playing:
		await hurt_sound.finished
	queue_free()

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if "damage" in area:
		take_damage(area.damage)
		return
	var other := area.get_parent()
	if other.has_signal("died"):
		other.take_damage(contact_damage)
		

func _try_jump() -> void:
	if can_jump and is_on_floor() and hitbox.has_overlapping_bodies():
		velocity.y = JUMP_VELOCITY
		can_jump = false
		$JumpCooldown.start()
		
func _on_jump_cooldown_timeout() -> void:
	can_jump = true
	_try_jump()

func _on_shoot_timer_timeout() -> void:
	if dead or bullet_scene == null:
		return
	var bullet_instance = bullet_scene.instantiate()
	bullet_instance.global_position = $Muzzle.global_position
	bullet_instance.direction = facing
	get_tree().root.add_child(bullet_instance)
	$AudioStreamPlayer2D.stop()
	$AudioStreamPlayer2D.play()
	var player = get_tree().get_first_node_in_group("player")
	if player:
		facing = sign(player.global_position.x - global_position.x)
		$Muzzle.position.x = abs($Muzzle.position.x) * facing

func _on_main_level_changed(level_name: String) -> void:
	enemy_die()


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		process_mode = Node.PROCESS_MODE_INHERIT


func _on_spawn_timer_timeout() -> void:
	$PlayerDetector.set_deferred("monitoring", true)
