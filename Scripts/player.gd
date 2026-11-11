extends CharacterBody2D

@export var bullet_scene: PackedScene = preload("res://Scenes/bullet.tscn")
@onready var muzzle: Marker2D = $Muzzle

var can_shoot: bool = true
@export var shoot_cooldown: float = 0.25

<<<<<<< HEAD
# Lisää nämä tähän väliin:
var muzzle_default_y: float

func _ready() -> void:
	muzzle_default_y = $Muzzle.position.y
	health = max_health
	standing_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	crouching_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
=======
@export var muzzle_crouch_offset: float = 10.0
var muzzle_standing_y: float
>>>>>>> main

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		shoot()

# --------------------------------------

const SPEED = 400
const JUMP_VELOCITY = -400.0

var jumping := false

var crouch_height = 10

signal health_changed(new_health: int)
signal died

@export var max_health: int = 3
@export var invincibility_time: float = 0.5

var health: int
var invincible := false

@onready var standing_hurtbox: Area2D = $HurtboxStanding
@onready var crouching_hurtbox: Area2D = $HurtboxCrouching

<<<<<<< HEAD

	
	
=======
func _ready() -> void:
	health = max_health
	standing_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	crouching_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	muzzle_standing_y = muzzle.position.y

>>>>>>> main
func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("crouch"):
		$Muzzle.position.y = 5  # Laita tähän lukuun sopiva arvo, jotta piippu siirtyy alas
	else:
		$Muzzle.position.y = -10  # Normaali korkeus (tai alkuperäinen arvo)
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("shoot"):
		shoot()
		


	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumping = true

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
		# Päivitetään katselusuunta VAIN silloin, kun oikeasti liikutaan
		if direction < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
<<<<<<< HEAD
=======
	
		
	if can_shoot and velocity.x != 0:
		$AnimatedSprite2D.flip_h = velocity.x < 0
>>>>>>> main
	
	if not is_on_floor():
		$AnimatedSprite2D.play("jump")
	if jumping != true:
		if Input.is_action_pressed("crouch"):
			$CollisionStanding.set_deferred("disabled", true)
			$CollisionCrouching.set_deferred("disabled", false)
			if velocity.x != 0:
				$AnimatedSprite2D.play("crouch")
			else:
				$AnimatedSprite2D.play("idle crouch")
		elif velocity.x != 0:
			$CollisionStanding.set_deferred("disabled", false)
			$CollisionCrouching.set_deferred("disabled", true)
			$AnimatedSprite2D.play("walk")
		else:
			$CollisionStanding.set_deferred("disabled", false)
			$CollisionCrouching.set_deferred("disabled", true)
			$AnimatedSprite2D.play("idle")
	var crouching := Input.is_action_pressed("crouch") and not jumping
	muzzle.position.y = muzzle_standing_y + (muzzle_crouch_offset if crouching else 0.0)
		
	move_and_slide()

	const MARGIN := 16.0
	
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var center := cam.get_screen_center_position()
	var half_width := get_viewport_rect().size.x / 2.0
	position.x = clampf(position.x, center.x - half_width + MARGIN, center.x + half_width - MARGIN)

func take_damage(amount: int) -> void:
	if invincible:
		return
	
	health = max(health - amount, 0)
	health_changed.emit(health)
	print(health)
	
	if health == 0:
		die()
	else:
		start_invincibility()

func start_invincibility() -> void:
	invincible = true
	var flashing:= create_tween().set_loops(int(invincibility_time * 5))
	flashing.tween_property($AnimatedSprite2D, "modulate:a", 0.6, 0.1)
	flashing.tween_property($AnimatedSprite2D, "modulate:a", 1.0, 0.1)
	
	await get_tree().create_timer(invincibility_time).timeout
	invincible = false
	$AnimatedSprite2D.modulate.a = 1.0
	
func die() -> void:
	died.emit()
	print("Dead")
	queue_free()

func _on_hurtbox_area_entered(area: Area2D) -> void:
	print("Hurtbox touched by: ", area.name)
	var amount: int = area.get("damage") if area.get("damage") != null else 1
	take_damage(amount)


func _on_animated_sprite_2d_animation_finished() -> void:
	jumping = false


func shoot() -> void:
	if not can_shoot or bullet_scene == null:
		return
	
	can_shoot = false
	$AnimatedSprite2D.flip_h = false
	
	# Soitetaan ampumisääni täällä
	$ShootSound.play()
	
	var bullet_instance = bullet_scene.instantiate()
	bullet_instance.global_position = muzzle.global_position
	
	if $AnimatedSprite2D.flip_h:
		bullet_instance.scale.x = -1
	else:
		bullet_instance.scale.x = 1
		
	get_tree().root.add_child(bullet_instance)
	
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true
