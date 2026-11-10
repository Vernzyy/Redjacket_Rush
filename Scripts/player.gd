extends CharacterBody2D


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

func _ready() -> void:
	health = max_health
	standing_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	crouching_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumping = true

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	if velocity.x < 0:
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	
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
