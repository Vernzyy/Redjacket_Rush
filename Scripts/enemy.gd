extends CharacterBody2D

const SPEED = 100
const JUMP_VELOCITY = -400

const JUMP_COOLDOWN := 2.0
var can_jump := true

signal health_changed(new_health: int)
signal enemy_died

@export var max_health: int = 2
var health: int

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	$AnimatedSprite2D.play("walk")
	health = max_health
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	hitbox.body_entered.connect(_on_hitbox_body_entered)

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
	var other := area.get_parent()

	# Touched the player: hurt the player (the player has a "died" signal)
	if other.has_signal("died"):
		other.take_damage(contact_damage)
		return

	# Otherwise it's a bullet or something else: hurt this enemy
	var amount: int = area.get("damage") if area.get("damage") != null else 1
	take_damage(amount)
