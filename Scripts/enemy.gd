extends CharacterBody2D

@export var bullet_scene: PackedScene
var facing := -1

const SPEED = 100
const JUMP_VELOCITY = -400

const JUMP_COOLDOWN := 2.0
var can_jump := true

signal health_changed(new_health: int)
signal enemy_died

@export var max_health: int = 3
var health: int

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	$AnimatedSprite2D.play("walk")
	health = max_health
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	$ShooterTimer.timeout.connect(_on_shoot_timer_timeout)
	$ShooterTimer.start()
	

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	velocity.x = -1 * SPEED

	move_and_slide()
	
func _on_hitbox_body_entered(body: Node2D) -> void:
	if can_jump and is_on_floor() and hitbox.has_overlapping_bodies():
		velocity.y = JUMP_VELOCITY
		can_jump = false
		get_tree().create_timer(JUMP_COOLDOWN).timeout.connect(func(): can_jump = true)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and global_position.x < cam.global_position.x - 300:
		queue_free()
	
func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health)
	
	if health == 0:
		enemy_die()
		
func enemy_die() -> void:
	enemy_died.emit()
	print("Enemy dead")
	queue_free()

@export var contact_damage: int = 2

func _on_hurtbox_area_entered(area: Area2D) -> void:

# Bullet (or anything that carries damage): hurt this enemy
	if "damage" in area:
		take_damage(area.damage)
		return

	# Otherwise check for the player's hurtbox
	var other := area.get_parent()
	if other.has_signal("died"):
		other.take_damage(contact_damage)
		
		
func _on_shoot_timer_timeout() -> void:
	if bullet_scene == null:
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
